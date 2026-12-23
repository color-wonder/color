package com.colorlab.color.channels

import android.app.Activity
import android.content.ContentResolver
import android.content.Intent
import android.database.Cursor
import android.net.Uri
import android.provider.OpenableColumns
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

/**
 * Handles .color backup files opened through Android ACTION_VIEW.
 *
 * share_handler already handles ACTION_SEND, but it does not surface
 * document-open intents from file managers.
 */
object BackupImportChannelHandler {
    private const val METHOD_CHANNEL = "com.colorlab.color/backup_import"
    private const val EVENT_CHANNEL = "com.colorlab.color/backup_import_events"
    private const val BACKUP_MIME_TYPE = "application/x-color-backup"

    @Volatile
    private var pendingBackupPath: String? = null
    private var eventSink: EventChannel.EventSink? = null

    fun register(flutterEngine: FlutterEngine, activity: Activity) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getInitialBackupPath" -> result.success(pendingBackupPath)
                    "clearInitialBackupPath" -> {
                        pendingBackupPath = null
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                    pendingBackupPath?.let { eventSink?.success(it) }
                }

                override fun onCancel(arguments: Any?) {
                    eventSink = null
                }
            })
    }

    fun handleIntent(activity: Activity, intent: Intent?) {
        if (intent?.action != Intent.ACTION_VIEW) return
        val uri = intent.data ?: return
        val resolver = activity.contentResolver
        val mimeType = intent.type ?: resolver.getType(uri)
        val displayName = getDisplayName(resolver, uri)
        if (!looksLikeColorBackup(uri, displayName, mimeType)) return

        Thread {
            val copiedPath = copyToCache(activity, resolver, uri, displayName)
            if (copiedPath != null) {
                pendingBackupPath = copiedPath
                activity.runOnUiThread {
                    eventSink?.success(copiedPath)
                }
            }
        }.start()
    }

    private fun looksLikeColorBackup(
        uri: Uri,
        displayName: String?,
        mimeType: String?
    ): Boolean {
        return mimeType == BACKUP_MIME_TYPE ||
            hasBackupExtension(displayName) ||
            hasBackupExtension(uri.lastPathSegment)
    }

    private fun copyToCache(
        activity: Activity,
        resolver: ContentResolver,
        uri: Uri,
        displayName: String?
    ): String? {
        return try {
            val importDir = File(activity.cacheDir, "backup_imports")
            if (!importDir.exists()) importDir.mkdirs()
            val fileName = sanitizeBackupFileName(displayName ?: uri.lastPathSegment)
            val destination = File(importDir, fileName)

            resolver.openInputStream(uri)?.use { input ->
                FileOutputStream(destination).use { output ->
                    val buffer = ByteArray(8 * 1024)
                    while (true) {
                        val read = input.read(buffer)
                        if (read == -1) break
                        output.write(buffer, 0, read)
                    }
                }
            } ?: return null

            destination.absolutePath
        } catch (_: Exception) {
            null
        }
    }

    private fun getDisplayName(resolver: ContentResolver, uri: Uri): String? {
        var cursor: Cursor? = null
        return try {
            cursor = resolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
            if (cursor != null && cursor.moveToFirst()) {
                val index = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                if (index >= 0) cursor.getString(index) else null
            } else {
                null
            }
        } catch (_: Exception) {
            null
        } finally {
            cursor?.close()
        }
    }

    private fun hasBackupExtension(name: String?): Boolean {
        return name != null && name.endsWith(".color", ignoreCase = true)
    }

    private fun sanitizeBackupFileName(rawName: String?): String {
        val fallback = "color_backup_${System.currentTimeMillis()}.color"
        val baseName = rawName
            ?.substringAfterLast('/')
            ?.replace(Regex("[^A-Za-z0-9._-]"), "_")
            ?.takeIf { it.isNotBlank() }
            ?: fallback
        return if (hasBackupExtension(baseName)) {
            baseName
        } else {
            "$baseName.color"
        }
    }
}

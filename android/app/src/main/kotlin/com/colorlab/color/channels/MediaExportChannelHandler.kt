package com.colorlab.color.channels

import android.app.Activity
import android.content.ContentValues
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Handles `com.colorlab.color/media_export` MethodChannel.
 * Saves card attachments to the public device media library (or an app-specific
 * Downloads folder on Android < 10), independent of the card itself.
 */
class MediaExportChannelHandler(private val activity: Activity) {

    companion object {
        private const val CHANNEL = "com.colorlab.color/media_export"

        fun register(flutterEngine: FlutterEngine, activity: Activity) {
            val handler = MediaExportChannelHandler(activity)
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
                .setMethodCallHandler { call, result ->
                    when (call.method) {
                        "saveToDevice" -> handler.saveToDevice(call.arguments, result)
                        else -> result.notImplemented()
                    }
                }
        }
    }

    private fun saveToDevice(arguments: Any?, result: MethodChannel.Result) {
        val args = arguments as? Map<*, *>
        val path = args?.get("path") as? String
        val fileName = args?.get("fileName") as? String
        val mimeType = args?.get("mimeType") as? String ?: "application/octet-stream"
        val mediaType = args?.get("mediaType") as? String ?: "image"
        if (path == null || fileName == null) {
            result.error("INVALID_ARGUMENTS", "path and fileName are required", null)
            return
        }
        val source = File(path)
        if (!source.isFile) {
            result.error("NOT_FOUND", "Attachment file does not exist", null)
            return
        }
        val safeName = fileName.replace(Regex("[\\\\/:*?\"<>|]"), "_")
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val saved = saveToMediaStore(source, safeName, mimeType, mediaType)
                result.success(saved)
            } else {
                val dir = File(
                    activity.getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS),
                    "C.O.L.O.R."
                )
                if (!dir.exists()) dir.mkdirs()
                val target = File(dir, safeName)
                source.inputStream().use { input ->
                    target.outputStream().use { output -> input.copyTo(output) }
                }
                result.success(target.absolutePath)
            }
        } catch (e: SecurityException) {
            result.error("PERMISSION_DENIED", "Storage permission denied", null)
        } catch (e: Exception) {
            result.error("SAVE_ERROR", e.message ?: "Failed to save attachment", null)
        }
    }

    private fun saveToMediaStore(
        source: File,
        fileName: String,
        mimeType: String,
        mediaType: String
    ): String {
        val resolver = activity.contentResolver
        val isAudio = mediaType == "audio"
        val isVideo = mediaType == "video"
        val collection = when {
            isAudio -> MediaStore.Audio.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
            isVideo -> MediaStore.Video.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
            else -> MediaStore.Images.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
        }
        val relativePath = when {
            isAudio -> "${Environment.DIRECTORY_MUSIC}/C.O.L.O.R."
            isVideo -> "${Environment.DIRECTORY_MOVIES}/C.O.L.O.R."
            else -> "${Environment.DIRECTORY_PICTURES}/C.O.L.O.R."
        }
        val values = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
            put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
            put(MediaStore.MediaColumns.RELATIVE_PATH, relativePath)
            put(MediaStore.MediaColumns.IS_PENDING, 1)
        }
        val uri = resolver.insert(collection, values)
            ?: throw IllegalStateException("Unable to create media entry")
        try {
            resolver.openOutputStream(uri)?.use { output ->
                source.inputStream().use { input -> input.copyTo(output) }
            } ?: throw IllegalStateException("Unable to open output stream")
            values.clear()
            values.put(MediaStore.MediaColumns.IS_PENDING, 0)
            resolver.update(uri, values, null, null)
            return "$relativePath/$fileName"
        } catch (e: Exception) {
            resolver.delete(uri, null, null)
            throw e
        }
    }
}

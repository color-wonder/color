package com.colorlab.color.channels

import android.app.Activity
import android.view.WindowManager
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Dart bridge for the app-lock privacy flag.
 *
 * Method channel `com.colorlab.color/secure_screen`:
 * - `setEnabled` {bool}: add or clear `FLAG_SECURE` on the activity window so
 *   the recents thumbnail and screenshots do not show locked journal content.
 */
object SecureScreenChannelHandler {
    private const val CHANNEL = "com.colorlab.color/secure_screen"

    fun register(flutterEngine: FlutterEngine, activity: Activity) {
        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "setEnabled" -> {
                    val enabled = call.arguments as? Boolean ?: false
                    activity.runOnUiThread {
                        if (enabled) {
                            activity.window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        } else {
                            activity.window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        }
                    }
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }
}

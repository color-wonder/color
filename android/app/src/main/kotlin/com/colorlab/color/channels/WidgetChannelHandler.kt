package com.colorlab.color.channels

import android.app.Activity
import android.content.Intent
import com.colorlab.color.widget.ColorCardWidgetProvider
import com.colorlab.color.widget.WidgetStore
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject

/**
 * Dart bridge for the home-screen card widget.
 *
 * Method channel `com.colorlab.color/widget`:
 * - `updateSnapshot` {json}: persist the Dart-built snapshot and refresh all
 *   widget instances.
 * - `getWidgetConfigs`: raw per-instance config JSON keyed by widget id.
 * - `setWidgetConfig` {widgetId, config}: persist one instance config and
 *   refresh that widget.
 * - `deleteWidgetConfig` {widgetId}: drop one instance config.
 * - `consumeInitialWidgetAction`: Dart is ready; returns (and clears) any
 *   widget tap that arrived before the engine was up.
 * - `refreshWidgets`: re-render all instances from the cached snapshot.
 *
 * Taps from RemoteViews open MainActivity with `widget_action` extras; they
 * are forwarded to Dart as `widgetAction` on the same channel once the engine
 * is ready, or held as the initial pending action until it is.
 */
object WidgetChannelHandler {
    private const val CHANNEL = "com.colorlab.color/widget"

    private var channel: MethodChannel? = null
    private var dartReady = false
    private var pendingAction: Map<String, Any?>? = null

    fun register(flutterEngine: FlutterEngine, activity: Activity) {
        dartReady = false
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        channel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "updateSnapshot" -> {
                    val json = (call.arguments as? Map<*, *>)?.get("json") as? String
                    if (json == null) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    val ok = WidgetStore.saveSnapshot(activity, json)
                    if (ok) WidgetStore.updateAllWidgets(activity)
                    result.success(ok)
                }
                "getWidgetConfigs" -> result.success(WidgetStore.rawConfigs(activity))
                "setWidgetConfig" -> {
                    val args = call.arguments as? Map<*, *>
                    val widgetId = parseWidgetId(args?.get("widgetId"))
                    val configJson = toConfigJson(args?.get("config"))
                    if (widgetId == null || configJson == null) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    val ok = WidgetStore.saveConfig(activity, widgetId, configJson)
                    if (ok) WidgetStore.updateWidget(activity, widgetId)
                    result.success(ok)
                }
                "deleteWidgetConfig" -> {
                    val args = call.arguments as? Map<*, *>
                    val widgetId = parseWidgetId(args?.get("widgetId"))
                    if (widgetId == null) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    WidgetStore.deleteConfig(activity, widgetId)
                    WidgetStore.updateWidget(activity, widgetId)
                    result.success(true)
                }
                "consumeInitialWidgetAction" -> {
                    dartReady = true
                    val pending = pendingAction
                    pendingAction = null
                    result.success(pending)
                }
                "refreshWidgets" -> {
                    WidgetStore.updateAllWidgets(activity)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    /** Reads widget tap extras from [intent] and forwards them to Dart. */
    fun handleIntent(activity: Activity, intent: Intent?) {
        val action = intent?.getStringExtra(ColorCardWidgetProvider.EXTRA_WIDGET_ACTION)
            ?: return
        val widgetId = intent.getIntExtra(ColorCardWidgetProvider.EXTRA_WIDGET_ID, -1)
            .takeIf { it >= 0 }
        val itemId = intent.getIntExtra(ColorCardWidgetProvider.EXTRA_ITEM_ID, -1)
            .takeIf { it >= 0 }
        // Consume the extras so a recreated activity does not replay the tap.
        intent.removeExtra(ColorCardWidgetProvider.EXTRA_WIDGET_ACTION)
        intent.removeExtra(ColorCardWidgetProvider.EXTRA_WIDGET_ID)
        intent.removeExtra(ColorCardWidgetProvider.EXTRA_ITEM_ID)

        val payload = mutableMapOf<String, Any?>(
            "action" to action,
            "widgetId" to widgetId,
            "itemId" to itemId,
        )
        activity.runOnUiThread {
            val activeChannel = channel
            if (dartReady && activeChannel != null) {
                activeChannel.invokeMethod("widgetAction", payload)
            } else {
                pendingAction = payload
            }
        }
    }

    private fun parseWidgetId(value: Any?): Int? {
        return when (value) {
            is Int -> value
            is Number -> value.toInt()
            is String -> value.toIntOrNull()
            else -> null
        }
    }

    private fun toConfigJson(value: Any?): String? {
        return when (value) {
            is String -> value
            is Map<*, *> -> JSONObject(value).toString()
            else -> null
        }
    }
}

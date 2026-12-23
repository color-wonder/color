package com.colorlab.color.widget

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.SharedPreferences
import org.json.JSONObject

/**
 * SharedPreferences-backed storage for the home-screen card widget.
 *
 * Two kinds of records live in one private prefs file:
 * - `color_widget_config_<widgetId>`: per-instance config written by the Dart
 *   editor panel through [com.colorlab.color.channels.WidgetChannelHandler].
 * - `color_widget_snapshot`: the JSON snapshot built by Dart's
 *   `WidgetSnapshotService`, overwritten on every data change.
 *
 * The native provider only reads these values; it never touches the app
 * database or card files.
 */
object WidgetStore {
    private const val PREFS_NAME = "color_widget_store"
    const val KEY_SNAPSHOT = "color_widget_snapshot"
    const val CONFIG_KEY_PREFIX = "color_widget_config_"

    fun prefs(context: Context): SharedPreferences =
        context.applicationContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    fun readSnapshot(context: Context): JSONObject? {
        val raw = prefs(context).getString(KEY_SNAPSHOT, null) ?: return null
        return try {
            JSONObject(raw)
        } catch (_: Exception) {
            null
        }
    }

    fun saveSnapshot(context: Context, json: String): Boolean {
        return try {
            JSONObject(json)
            prefs(context).edit().putString(KEY_SNAPSHOT, json).apply()
            true
        } catch (_: Exception) {
            false
        }
    }

    fun readConfig(context: Context, widgetId: Int): JSONObject? {
        val raw = prefs(context)
            .getString(CONFIG_KEY_PREFIX + widgetId, null) ?: return null
        return try {
            JSONObject(raw)
        } catch (_: Exception) {
            null
        }
    }

    fun saveConfig(context: Context, widgetId: Int, configJson: String): Boolean {
        return try {
            JSONObject(configJson)
            prefs(context)
                .edit()
                .putString(CONFIG_KEY_PREFIX + widgetId, configJson)
                .apply()
            true
        } catch (_: Exception) {
            false
        }
    }

    fun deleteConfig(context: Context, widgetId: Int) {
        prefs(context).edit().remove(CONFIG_KEY_PREFIX + widgetId).apply()
    }

    /** Raw config JSON strings keyed by widget id string, for the Dart channel. */
    fun rawConfigs(context: Context): Map<String, String> {
        val result = linkedMapOf<String, String>()
        for ((key, value) in prefs(context).all) {
            if (!key.startsWith(CONFIG_KEY_PREFIX)) continue
            val id = key.removePrefix(CONFIG_KEY_PREFIX).toIntOrNull() ?: continue
            val raw = value as? String ?: continue
            result[id.toString()] = raw
        }
        return result.toSortedMap().mapValues { it.value }
    }

    fun widgetIds(context: Context): IntArray {
        val manager = AppWidgetManager.getInstance(context)
        return manager.getAppWidgetIds(
            ComponentName(context, ColorCardWidgetProvider::class.java),
        )
    }

    fun updateWidget(context: Context, widgetId: Int) {
        ColorCardWidgetProvider.updateWidget(context, widgetId)
    }

    fun updateAllWidgets(context: Context) {
        for (id in widgetIds(context)) {
            ColorCardWidgetProvider.updateWidget(context, id)
        }
    }
}

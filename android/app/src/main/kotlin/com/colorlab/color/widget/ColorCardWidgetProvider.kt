package com.colorlab.color.widget

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import com.colorlab.color.MainActivity
import com.colorlab.color.R
import org.json.JSONArray
import org.json.JSONObject
import kotlin.math.roundToInt

/**
 * The single home-screen widget provider for C.O.L.O.R. cards.
 *
 * It renders one RemoteViews card per widget instance from two prefs records:
 * the per-instance config (`color_widget_config_<id>`) and the Dart-built
 * snapshot (`color_widget_snapshot`). No Flutter engine or database access
 * happens here — taps only open [MainActivity] with extras that Dart consumes
 * through `WidgetChannelHandler`.
 */
class ColorCardWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        val componentIds = appWidgetManager.getAppWidgetIds(
            ComponentName(context, ColorCardWidgetProvider::class.java),
        )
        val ids = if (componentIds.isNotEmpty()) componentIds else appWidgetIds
        for (id in ids) {
            appWidgetManager.updateAppWidget(id, buildViews(context, id, appWidgetManager))
        }
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        appWidgetManager.updateAppWidget(
            appWidgetId,
            buildViews(context, appWidgetId, appWidgetManager),
        )
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        super.onDeleted(context, appWidgetIds)
        // Removing a widget only drops its instance config; the bound timeline
        // card is never touched here.
        for (id in appWidgetIds) {
            WidgetStore.deleteConfig(context, id)
        }
    }

    override fun onEnabled(context: Context) {
        super.onEnabled(context)
        // Native cannot pull a fresh snapshot; re-render with the cached one.
        // Dart rebuilds it on the next app start / foreground resume.
        WidgetStore.updateAllWidgets(context)
    }

    companion object {
        const val EXTRA_WIDGET_ACTION = "widget_action"
        const val EXTRA_WIDGET_ID = "widget_id"
        const val EXTRA_ITEM_ID = "item_id"

        const val ACTION_EDIT = "edit"
        const val ACTION_OPEN_TODO = "open_todo"
        const val ACTION_OPEN_GOAL = "open_goal"
        const val ACTION_REFRESH = "refresh"

        private const val TIER_SMALL = 0
        private const val TIER_MEDIUM = 1
        private const val TIER_LARGE = 2

        private const val REQUEST_BASE_STRIDE = 100
        private const val REQUEST_ROOT = 0
        private const val REQUEST_ROW_BASE = 10
        private const val REQUEST_GOAL_TARGET = 30

        private const val BRAND_FALLBACK = "C.O.L.O.R."

        private val ROW_IDS = intArrayOf(
            R.id.widget_row_1,
            R.id.widget_row_2,
            R.id.widget_row_3,
            R.id.widget_row_4,
            R.id.widget_row_5,
        )

        fun updateWidget(context: Context, widgetId: Int) {
            val manager = AppWidgetManager.getInstance(context)
            manager.updateAppWidget(widgetId, buildViews(context, widgetId, manager))
        }

        private fun tierFor(widthDp: Int, heightDp: Int): Int {
            if (widthDp < 180 || heightDp < 180) return TIER_SMALL
            if (widthDp < 260) return TIER_MEDIUM
            return TIER_LARGE
        }

        private fun maxRowsFor(tier: Int): Int = when (tier) {
            TIER_SMALL -> 1
            TIER_MEDIUM -> 3
            else -> 5
        }

        private fun buildViews(
            context: Context,
            widgetId: Int,
            manager: AppWidgetManager,
        ): RemoteViews {
            val options = manager.getAppWidgetOptions(widgetId)
            val widthDp = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 110)
            val heightDp = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 110)
            val tier = tierFor(widthDp, heightDp)
            val layoutId = when (tier) {
                TIER_SMALL -> R.layout.widget_color_card_small
                TIER_MEDIUM -> R.layout.widget_color_card_medium
                else -> R.layout.widget_color_card_large
            }
            val views = RemoteViews(context.packageName, layoutId)
            val snapshot = WidgetStore.readSnapshot(context)
            val labels = snapshot?.optJSONObject("labels")
            val config = WidgetStore.readConfig(context, widgetId)
            val maxRows = maxRowsFor(tier)

            // Root tap always opens the edit panel in the app. When the
            // host re-applies a RemoteViews with the same layout id it only
            // replays our actions instead of re-inflating the XML defaults,
            // so every build must explicitly reset all optional slots (and
            // their click targets) before the type-specific bind runs.
            val editIntent = clickIntent(
                context,
                widgetId,
                REQUEST_ROOT,
                ACTION_EDIT,
                null,
            )
            views.setOnClickPendingIntent(R.id.widget_root, editIntent)
            views.setOnClickPendingIntent(R.id.widget_title, editIntent)
            views.setOnClickPendingIntent(R.id.widget_content, editIntent)
            views.setOnClickPendingIntent(R.id.widget_progress, editIntent)

            hide(views, R.id.widget_title)
            hide(views, R.id.widget_content)
            hide(views, R.id.widget_hint)
            hide(views, R.id.widget_progress)
            hideAllRows(views)

            when (config?.optNullableString("type")) {
                "todo" -> bindTodo(context, views, snapshot, labels, widgetId, maxRows)
                "goal" -> bindGoal(context, views, config, snapshot, labels, widgetId)
                else -> bindNote(context, views, config, snapshot, labels, tier, widgetId)
            }
            return views
        }

        private fun bindNote(
            context: Context,
            views: RemoteViews,
            config: JSONObject?,
            snapshot: JSONObject?,
            labels: JSONObject?,
            tier: Int,
            widgetId: Int,
        ) {
            val cardId = config?.optNullableString("cardId")
            val note = cardId?.let { snapshot?.optJSONObject("notes")?.optJSONObject(it) }
            val text = note?.optNullableString("text").orEmpty()
            val title = note?.optNullableString("title").orEmpty()
            if (text.isBlank()) {
                showHint(views, label(labels, "tapToEdit"))
                return
            }
            show(views, R.id.widget_content)
            views.setTextViewText(R.id.widget_content, text)
            if (tier == TIER_LARGE && title.isNotBlank()) {
                show(views, R.id.widget_title)
                views.setTextViewText(R.id.widget_title, title)
            }
        }

        private fun bindTodo(
            context: Context,
            views: RemoteViews,
            snapshot: JSONObject?,
            labels: JSONObject?,
            widgetId: Int,
            maxRows: Int,
        ) {
            val todos = snapshot?.optJSONArray("todos") ?: JSONArray()
            if (todos.length() == 0) {
                showHint(views, label(labels, "emptyTodo"))
                return
            }
            val count = minOf(todos.length(), maxRows)
            for (i in 0 until count) {
                val todo = todos.optJSONObject(i) ?: continue
                val rowId = ROW_IDS[i]
                show(views, rowId)
                views.setTextViewText(rowId, todo.optNullableString("title").orEmpty())
                val itemId = todo.optInt("id", -1)
                if (itemId >= 0) {
                    views.setOnClickPendingIntent(
                        rowId,
                        clickIntent(
                            context,
                            widgetId,
                            REQUEST_ROW_BASE + i,
                            ACTION_OPEN_TODO,
                            itemId,
                        ),
                    )
                }
            }
        }

        private fun bindGoal(
            context: Context,
            views: RemoteViews,
            config: JSONObject?,
            snapshot: JSONObject?,
            labels: JSONObject?,
            widgetId: Int,
        ) {
            val goalId = if (config != null && config.has("goalId") && !config.isNull("goalId")) {
                config.optInt("goalId", -1)
            } else {
                -1
            }
            val goal = findGoal(snapshot?.optJSONArray("goals"), goalId)
            if (goal == null) {
                showHint(views, label(labels, "emptyGoal"))
                return
            }
            show(views, R.id.widget_title)
            views.setTextViewText(
                R.id.widget_title,
                goal.optNullableString("title").orEmpty(),
            )
            val progressText = goal.optNullableString("progressText").orEmpty()
            if (progressText.isNotBlank()) {
                show(views, R.id.widget_content)
                views.setTextViewText(R.id.widget_content, progressText)
            }
            if (goal.has("progress") && !goal.isNull("progress")) {
                val fraction = goal.optDouble("progress", 0.0)
                val percent = (fraction.coerceIn(0.0, 1.0) * 100).roundToInt()
                show(views, R.id.widget_progress)
                views.setProgressBar(R.id.widget_progress, 100, percent, false)
            }
            // Tapping the goal body opens goal detail; the card padding still
            // opens the edit panel through the root click above.
            val openIntent = clickIntent(
                context,
                widgetId,
                REQUEST_GOAL_TARGET,
                ACTION_OPEN_GOAL,
                goalId,
            )
            views.setOnClickPendingIntent(R.id.widget_title, openIntent)
            views.setOnClickPendingIntent(R.id.widget_content, openIntent)
            views.setOnClickPendingIntent(R.id.widget_progress, openIntent)
        }

        private fun findGoal(goals: JSONArray?, goalId: Int): JSONObject? {
            if (goals == null || goalId < 0) return null
            for (i in 0 until goals.length()) {
                val goal = goals.optJSONObject(i) ?: continue
                if (goal.optInt("id", -1) == goalId) return goal
            }
            return null
        }

        private fun clickIntent(
            context: Context,
            widgetId: Int,
            slot: Int,
            action: String,
            itemId: Int?,
        ): PendingIntent {
            val intent = Intent(context, MainActivity::class.java).apply {
                putExtra(EXTRA_WIDGET_ACTION, action)
                putExtra(EXTRA_WIDGET_ID, widgetId)
                if (itemId != null) putExtra(EXTRA_ITEM_ID, itemId)
                addFlags(
                    Intent.FLAG_ACTIVITY_NEW_TASK or
                        Intent.FLAG_ACTIVITY_SINGLE_TOP or
                        Intent.FLAG_ACTIVITY_CLEAR_TOP,
                )
            }
            // Request codes are distinct per widget and per tap target so
            // FLAG_UPDATE_CURRENT never overwrites another slot's extras.
            val requestCode = widgetId * REQUEST_BASE_STRIDE + slot
            return PendingIntent.getActivity(
                context,
                requestCode,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
        }

        private fun label(labels: JSONObject?, key: String): String {
            val value = labels?.optNullableString(key)
            return if (value.isNullOrBlank()) BRAND_FALLBACK else value
        }

        private fun show(views: RemoteViews, viewId: Int) {
            views.setViewVisibility(viewId, View.VISIBLE)
        }

        private fun hide(views: RemoteViews, viewId: Int) {
            views.setViewVisibility(viewId, View.GONE)
        }

        private fun showHint(views: RemoteViews, text: String) {
            show(views, R.id.widget_hint)
            views.setTextViewText(R.id.widget_hint, text)
        }

        private fun hideAllRows(views: RemoteViews) {
            for (rowId in ROW_IDS) {
                hide(views, rowId)
            }
        }
    }
}

private fun JSONObject.optNullableString(key: String): String? {
    if (!has(key) || isNull(key)) return null
    return optString(key)
}

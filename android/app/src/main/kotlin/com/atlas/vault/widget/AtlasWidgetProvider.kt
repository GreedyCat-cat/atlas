package com.atlas.vault.widget

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews
import com.atlas.vault.MainActivity
import com.atlas.vault.R
import com.atlas.vault.autofill.AutofillCache
import com.atlas.vault.tile.QuickOverlayActivity

/**
 * 桌面液态玻璃小组件（2×2 / 4×2）。
 *
 * 安全约束：
 * - 只读取进程内的 [AutofillCache]，不落盘任何凭据；
 * - 默认脱敏展示账号；
 * - 点击任意一行 → [QuickOverlayActivity]（系统生物识别通过后才显示/复制）。
 */
abstract class AtlasWidgetProviderBase : AppWidgetProvider() {

    protected abstract val layoutId: Int
    protected abstract val maxRows: Int

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (appWidgetId in appWidgetIds) {
            appWidgetManager.updateAppWidget(appWidgetId, buildViews(context))
        }
    }

    private fun buildViews(context: Context): RemoteViews {
        val views = RemoteViews(context.packageName, layoutId)
        val unlocked = AutofillCache.isUnlocked
        val entries = if (unlocked) AutofillCache.snapshot(maxRows) else emptyList()

        views.removeAllViews(R.id.widget_rows)
        views.setTextViewText(R.id.widget_title, context.getString(R.string.widget_title))
        views.setTextViewText(
            R.id.widget_count,
            when {
                !unlocked -> context.getString(R.string.widget_locked)
                entries.isEmpty() -> context.getString(R.string.widget_empty)
                else -> context.getString(R.string.widget_count, entries.size)
            },
        )

        if (entries.isEmpty()) {
            views.setViewVisibility(R.id.widget_rows, View.GONE)
            views.setViewVisibility(R.id.widget_empty, View.VISIBLE)
        } else {
            views.setViewVisibility(R.id.widget_empty, View.GONE)
            views.setViewVisibility(R.id.widget_rows, View.VISIBLE)
            entries.forEachIndexed { index, entry ->
                views.addView(R.id.widget_rows, buildRow(context, entry, index))
            }
        }

        views.setOnClickPendingIntent(
            R.id.widget_root,
            activity(context, MainActivity::class.java, 90),
        )
        views.setOnClickPendingIntent(
            R.id.widget_hint,
            activity(context, MainActivity::class.java, 91),
        )
        return views
    }

    private fun buildRow(
        context: Context,
        entry: AutofillCache.Entry,
        index: Int,
    ): RemoteViews {
        val row = RemoteViews(context.packageName, R.layout.widget_atlas_row)
        row.setTextViewText(R.id.widget_row_title, entry.alias.ifBlank { "Atlas" })
        row.setTextViewText(R.id.widget_row_subtitle, mask(entry.username))
        row.setOnClickPendingIntent(
            R.id.widget_row_root,
            activity(context, QuickOverlayActivity::class.java, 200 + index),
        )
        return row
    }

    private fun activity(context: Context, target: Class<*>, requestCode: Int): PendingIntent {
        val intent = Intent(context, target).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        return PendingIntent.getActivity(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private fun mask(value: String?): String {
        if (value.isNullOrBlank()) return "••••••"
        val at = value.indexOf('@')
        if (at > 0) {
            val name = value.substring(0, at)
            val head = if (name.length <= 2) name.take(1) else name.take(2)
            return "$head••••${value.substring(at)}"
        }
        return if (value.length <= 4) "••••••" else "${value.take(2)}••••${value.takeLast(2)}"
    }
}

class AtlasWidgetProvider : AtlasWidgetProviderBase() {
    override val layoutId: Int = R.layout.widget_atlas_small
    override val maxRows: Int = 2
}

class AtlasWideWidgetProvider : AtlasWidgetProviderBase() {
    override val layoutId: Int = R.layout.widget_atlas_wide
    override val maxRows: Int = 3
}

/** 解锁/锁定后刷新所有已添加的 Atlas 小组件。 */
object AtlasWidgetRefresher {

    fun refresh(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        listOf(
            AtlasWidgetProvider::class.java,
            AtlasWideWidgetProvider::class.java,
        ).forEach { provider ->
            val ids = manager.getAppWidgetIds(ComponentName(context, provider))
            if (ids.isEmpty()) return@forEach
            val intent = Intent(context, provider).apply {
                action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
            }
            context.sendBroadcast(intent)
        }
    }
}

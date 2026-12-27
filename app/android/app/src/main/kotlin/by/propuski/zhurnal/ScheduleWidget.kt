package by.propuski.zhurnal

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews

/** Виджет «Расписание»: все дни от сегодняшнего до конца, списком с прокруткой. */
class ScheduleWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val open = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        // Строкам списка нужен изменяемый шаблон: Android дописывает в него нажатие.
        val openRow = PendingIntent.getActivity(
            context,
            1,
            Intent(context, MainActivity::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE,
        )
        val data = ScheduleData.read(context)
        val count = data.rows.size
        val word = if (count == 1) "пара" else if (count in 2..4) "пары" else "пар"
        for (id in ids) {
            val views = RemoteViews(context.packageName, R.layout.schedule_widget)
            val compact = isCompact(manager, id)
            val adapter = Intent(context, ScheduleWidgetService::class.java)
                .putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, id)
            adapter.data = Uri.parse(adapter.toUri(Intent.URI_INTENT_SCHEME))
            views.setTextViewText(R.id.widget_title, data.title)
            views.setTextViewText(R.id.widget_count, if (count == 0) "" else "$count $word")
            views.setViewVisibility(R.id.widget_count, if (compact) View.GONE else View.VISIBLE)
            views.setRemoteAdapter(R.id.widget_list, adapter)
            views.setEmptyView(R.id.widget_list, R.id.widget_empty)
            views.setOnClickPendingIntent(R.id.widget_title, open)
            views.setOnClickPendingIntent(R.id.widget_empty, open)
            views.setPendingIntentTemplate(R.id.widget_list, openRow)
            manager.updateAppWidget(id, views)
        }
        manager.notifyAppWidgetViewDataChanged(ids, R.id.widget_list)
        scheduleNext(context, data)
    }

    /** Размер виджета изменили: перерисовать под новую ширину. */
    override fun onAppWidgetOptionsChanged(
        context: Context, manager: AppWidgetManager, id: Int, options: Bundle,
    ) {
        onUpdate(context, manager, intArrayOf(id))
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == ACTION_TICK) refresh(context) else super.onReceive(context, intent)
    }

    /** Перерисовка на границе пары, чтобы подсветка переехала дальше. */
    private fun scheduleNext(context: Context, data: ScheduleData) {
        if (!data.isToday) return
        val now = ScheduleData.minute()
        val next = data.rows.flatMap { listOf(it.start, it.end) }
            .filter { it > now }.minOrNull() ?: return
        val tick = PendingIntent.getBroadcast(
            context, 2,
            Intent(context, ScheduleWidget::class.java).setAction(ACTION_TICK),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val alarms = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        alarms.set(AlarmManager.RTC, System.currentTimeMillis() + (next - now) * 60_000L, tick)
    }

    companion object {
        private const val ACTION_TICK = "by.propuski.zhurnal.WIDGET_TICK"

        /** Узкий виджет: меньше 220dp по ширине. */
        fun isCompact(manager: AppWidgetManager, id: Int): Boolean {
            val width = manager.getAppWidgetOptions(id)
                .getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
            return width in 1 until 220
        }

        fun refresh(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, ScheduleWidget::class.java))
            if (ids.isNotEmpty()) ScheduleWidget().onUpdate(context, manager, ids)
        }
    }
}

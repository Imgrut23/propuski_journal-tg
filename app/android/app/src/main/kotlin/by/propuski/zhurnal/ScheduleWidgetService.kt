package by.propuski.zhurnal

import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.widget.RemoteViews
import android.widget.RemoteViewsService
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale

/** Пара в списке. */
data class Row(
    val time: String, val start: Int, val end: Int,
    val subject: String, val info: String, val kind: String,
)

/** Ближайший день с занятиями. */
class ScheduleData(val title: String, val date: String, val rows: List<Row>) {
    val isToday get() = date == today()

    companion object {
        fun today(): String =
            SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Calendar.getInstance().time)

        fun minute(): Int = Calendar.getInstance().let {
            it.get(Calendar.HOUR_OF_DAY) * 60 + it.get(Calendar.MINUTE)
        }

        fun read(context: Context): ScheduleData {
            val empty = ScheduleData("Расписание", "", emptyList())
            // Так хранит значения плагин shared_preferences.
            val raw = context
                .getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                .getString("flutter.widget:data", null) ?: return empty
            return try {
                val days = JSONObject(raw).getJSONArray("days")
                val today = today()
                val now = minute()
                for (i in 0 until days.length()) {
                    val day = days.getJSONObject(i)
                    val date = day.getString("date")
                    if (date < today || (date == today && now >= day.getInt("end"))) continue
                    val lessons = day.getJSONArray("lessons")
                    val rows = (0 until lessons.length()).map {
                        val l = lessons.getJSONObject(it)
                        Row(
                            l.getString("time"), l.getInt("start"), l.getInt("end"),
                            l.getString("subject"), l.getString("info"), l.getString("kind"),
                        )
                    }
                    return ScheduleData(day.getString("title"), date, rows)
                }
                empty
            } catch (_: Exception) {
                empty
            }
        }
    }
}

class ScheduleWidgetService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory =
        ScheduleRows(applicationContext)
}

private class ScheduleRows(private val context: Context) :
    RemoteViewsService.RemoteViewsFactory {
    private var rows: List<Row> = emptyList()
    private var isToday = false

    override fun onCreate() {}

    override fun onDataSetChanged() {
        val data = ScheduleData.read(context)
        rows = data.rows
        isToday = data.isToday
    }

    override fun onDestroy() {
        rows = emptyList()
    }

    override fun getCount() = rows.size

    override fun getViewAt(position: Int): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.schedule_widget_lesson)
        val row = rows.getOrNull(position) ?: return views
        val now = ScheduleData.minute()
        val past = isToday && now >= row.end
        val current = isToday && now >= row.start && now < row.end
        views.setTextViewText(R.id.widget_time, row.time)
        views.setTextViewText(R.id.widget_subject, row.subject)
        views.setTextViewText(R.id.widget_info, row.info)
        val ink = Color.parseColor(if (past) "#9A9CAB" else "#161827")
        views.setTextColor(R.id.widget_time, ink)
        views.setTextColor(R.id.widget_subject, ink)
        views.setTextColor(R.id.widget_info, Color.parseColor(if (past) "#B4B6C2" else "#6C7086"))
        val kind = row.kind.lowercase()
        val color = Color.parseColor(
            when {
                kind.startsWith("практ") -> "#2F9E6E"
                kind.startsWith("семин") -> "#D98324"
                else -> "#5B5BF0"
            },
        )
        views.setInt(
            R.id.widget_bar, "setBackgroundColor",
            if (past) (color and 0x00FFFFFF) or 0x66000000 else color,
        )
        views.setInt(
            R.id.widget_row, "setBackgroundResource",
            if (current) R.drawable.widget_current else 0,
        )
        views.setOnClickFillInIntent(R.id.widget_row, Intent())
        return views
    }

    override fun getLoadingView(): RemoteViews? = null

    override fun getViewTypeCount() = 1

    override fun getItemId(position: Int) = position.toLong()

    override fun hasStableIds() = false
}

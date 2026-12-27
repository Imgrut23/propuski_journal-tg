package by.propuski.zhurnal

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.view.View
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
class ScheduleData(
    val title: String, val date: String, val rows: List<Row>,
    /** Все предметы расписания по алфавиту: номер задаёт цвет. */
    val subjects: List<String> = emptyList(),
) {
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
                val subjects = (0 until days.length()).flatMap { d ->
                    val list = days.getJSONObject(d).getJSONArray("lessons")
                    (0 until list.length()).map { list.getJSONObject(it).getString("subject") }
                }.distinct().sorted()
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
                    return ScheduleData(day.getString("title"), date, rows, subjects)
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
        ScheduleRows(
            applicationContext,
            intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, 0),
        )
}

private val PALETTE = listOf(
    "#5B5BF0", "#2F9E6E", "#D98324", "#D6456B", "#1C8FB8", "#8E4EC6",
    "#C4492F", "#5E8C1E", "#0E9488", "#B4418E", "#3567D6", "#9A6B12",
).map { Color.parseColor(it) }

/** Смешивает цвет с белым: amount = доля самого цвета. */
private fun tint(color: Int, amount: Float): Int {
    fun mix(c: Int) = (255 + (c - 255) * amount).toInt()
    return Color.rgb(mix(Color.red(color)), mix(Color.green(color)), mix(Color.blue(color)))
}

private class ScheduleRows(private val context: Context, private val widgetId: Int) :
    RemoteViewsService.RemoteViewsFactory {
    private var rows: List<Row> = emptyList()
    private var isToday = false
    private var subjects: List<String> = emptyList()
    private var compact = false

    override fun onCreate() {}

    override fun onDataSetChanged() {
        val data = ScheduleData.read(context)
        rows = data.rows
        isToday = data.isToday
        subjects = data.subjects
        compact = ScheduleWidget.isCompact(AppWidgetManager.getInstance(context), widgetId)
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
        views.setTextViewText(
            R.id.widget_info,
            if (compact) "${row.time} · ${row.info}" else row.info,
        )
        views.setViewVisibility(R.id.widget_time, if (compact) View.GONE else View.VISIBLE)
        val color = PALETTE[subjects.indexOf(row.subject).coerceAtLeast(0) % PALETTE.size]
        val ink = Color.parseColor(if (past) "#9A9CAB" else "#161827")
        views.setTextColor(R.id.widget_time, ink)
        views.setTextColor(R.id.widget_subject, ink)
        views.setTextColor(R.id.widget_info, Color.parseColor(if (past) "#9A9CAB" else "#55586E"))
        views.setInt(
            R.id.widget_bar, "setBackgroundColor",
            if (past) tint(color, 0.4f) else color,
        )
        // Фон строки цветом предмета; у идущей пары он заметно ярче.
        val strength = if (current) 0.30f else if (past) 0.06f else 0.13f
        views.setInt(R.id.widget_bg, "setColorFilter", tint(color, strength))
        views.setOnClickFillInIntent(R.id.widget_row, Intent())
        return views
    }

    override fun getLoadingView(): RemoteViews? = null

    override fun getViewTypeCount() = 1

    override fun getItemId(position: Int) = position.toLong()

    override fun hasStableIds() = false
}

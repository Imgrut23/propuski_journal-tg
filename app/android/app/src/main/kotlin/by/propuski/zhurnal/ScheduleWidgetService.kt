package by.propuski.zhurnal

import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import android.widget.RemoteViewsService
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale

/** Строка списка: заголовок дня или пара. */
data class Row(val text: String, val isDay: Boolean)

class ScheduleData(val group: String, val rows: List<Row>) {
    companion object {
        fun read(context: Context): ScheduleData {
            val empty = ScheduleData("", emptyList())
            // Так хранит значения плагин shared_preferences.
            val raw = context
                .getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                .getString("flutter.widget:data", null) ?: return empty
            return try {
                val data = JSONObject(raw)
                val now = Calendar.getInstance()
                val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(now.time)
                val minute = now.get(Calendar.HOUR_OF_DAY) * 60 + now.get(Calendar.MINUTE)
                val days = data.getJSONArray("days")
                val rows = mutableListOf<Row>()
                for (i in 0 until days.length()) {
                    val day = days.getJSONObject(i)
                    val date = day.getString("date")
                    // Прошедшие дни и уже закончившийся сегодняшний не показываем.
                    if (date < today || (date == today && minute >= day.getInt("end"))) continue
                    val title = day.getString("title")
                    rows.add(Row(if (date == today) "Сегодня · $title" else title, true))
                    val lines = day.getJSONArray("lines")
                    for (j in 0 until lines.length()) rows.add(Row(lines.getString(j), false))
                }
                ScheduleData(data.getString("group"), rows)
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

    override fun onCreate() {}

    override fun onDataSetChanged() {
        rows = ScheduleData.read(context).rows
    }

    override fun onDestroy() {
        rows = emptyList()
    }

    override fun getCount() = rows.size

    override fun getViewAt(position: Int): RemoteViews {
        val row = rows.getOrNull(position)
        val layout =
            if (row?.isDay == true) R.layout.schedule_widget_day else R.layout.schedule_widget_lesson
        val views = RemoteViews(context.packageName, layout)
        views.setTextViewText(R.id.widget_row, row?.text ?: "")
        views.setOnClickFillInIntent(R.id.widget_row, Intent())
        return views
    }

    override fun getLoadingView(): RemoteViews? = null

    override fun getViewTypeCount() = 2

    override fun getItemId(position: Int) = position.toLong()

    override fun hasStableIds() = false
}

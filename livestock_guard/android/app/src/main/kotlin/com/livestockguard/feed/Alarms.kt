package com.livestockguard.feed

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar

/**
 * Low feed and vaccination alerts that also come when the app is closed or offline.
 *
 * The app sends one alarm per feed:
 * {id, title, hour, from: first alert day, empty: day the feed finishes}
 * It rings every day at [hour] from that day on. When the farmer buys feed the
 * app sends a new list, so the old alarm goes away.
 */
object Alarms {
    const val PREFS = "livestockguard_alarms"
    const val EXTRA_ID = "alarm_id"
    const val ACTION_RING = "livestockguard.RING"
    const val TEST_ID = "test"
    private const val CHANNEL = "low_feed_v2"
    private const val DAY = 24 * 60 * 60 * 1000L
    private val VIBRATION = longArrayOf(0, 500, 250, 500)

    private fun prefs(c: Context) = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
    private fun alarmManager(c: Context) = c.getSystemService(Context.ALARM_SERVICE) as AlarmManager
    private fun notifications(c: Context) = c.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

    private fun saved(c: Context) = JSONObject(prefs(c).getString("data", null) ?: "{}")
    private fun list(data: JSONObject): List<JSONObject> {
        val a = data.optJSONArray("alarms") ?: JSONArray()
        return (0 until a.length()).map { a.getJSONObject(it) }
    }

    private fun label(c: Context, key: String, fallback: String) =
        saved(c).optJSONObject("labels")?.optString(key)?.takeIf { it.isNotEmpty() } ?: fallback

    /** Replaces all alarms with the list sent by the app. */
    @Synchronized
    fun sync(c: Context, json: String) {
        val next = list(JSONObject(json))
        val now = System.currentTimeMillis()
        // Feeds that are low today keep their notification; the rest lose it.
        val low = next.filter { it.getLong("from") <= now }.map { it.getString("id") }.toSet()
        for (old in list(saved(c))) {
            val id = old.getString("id")
            alarmManager(c).cancel(pending(c, id))
            if (id !in low) notifications(c).cancel(id, 1)
        }
        prefs(c).edit().putString("data", json).commit()
        channel(c)
        for (a in next) schedule(c, a, now)
    }

    /** After a restart Android has forgotten every alarm. */
    @Synchronized
    fun restore(c: Context) {
        val now = System.currentTimeMillis()
        for (a in list(saved(c))) schedule(c, a, now)
    }

    /** Next time this alarm rings after [now]. */
    fun nextTime(a: JSONObject, now: Long): Long {
        val t = Calendar.getInstance()
        t.timeInMillis = maxOf(now, a.getLong("from"))
        t.set(Calendar.HOUR_OF_DAY, a.getInt("hour"))
        t.set(Calendar.MINUTE, 0)
        t.set(Calendar.SECOND, 0)
        t.set(Calendar.MILLISECOND, 0)
        if (t.timeInMillis <= now) t.add(Calendar.DAY_OF_MONTH, 1)
        return t.timeInMillis
    }

    /** Whole days until the day [empty], counted from today. Never below 0. */
    fun daysLeft(a: JSONObject, now: Long): Int = maxOf(0, dayNumber(a, now))

    /** The same, but below 0 when that day has passed. */
    private fun dayNumber(a: JSONObject, now: Long): Int {
        val today = Calendar.getInstance()
        today.timeInMillis = now
        today.set(Calendar.HOUR_OF_DAY, 0)
        today.set(Calendar.MINUTE, 0)
        today.set(Calendar.SECOND, 0)
        today.set(Calendar.MILLISECOND, 0)
        // Half a day is added so that a clock change cannot lose a day.
        return Math.floorDiv(a.getLong("empty") - today.timeInMillis + DAY / 2, DAY).toInt()
    }

    private fun pending(c: Context, id: String): PendingIntent =
        PendingIntent.getBroadcast(
            c, 0,
            Intent(c, AlarmReceiver::class.java).setAction(ACTION_RING)
                .setData(Uri.parse("livestockguard://alarm/" + Uri.encode(id))) // one alarm per feed
                .putExtra(EXTRA_ID, id),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

    /** Opens whatever screen this app starts with, so no class name is needed. */
    private fun openApp(c: Context, id: String): PendingIntent =
        PendingIntent.getActivity(
            c, 0,
            (c.packageManager.getLaunchIntentForPackage(c.packageName) ?: Intent())
                .setAction("livestockguard.OPEN")
                .setData(Uri.parse("livestockguard://open/" + Uri.encode(id)))
                .putExtra(EXTRA_ID, id)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

    private fun setAlarm(c: Context, at: Long, id: String) {
        val manager = alarmManager(c)
        if (Build.VERSION.SDK_INT < 31 || manager.canScheduleExactAlarms()) {
            manager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pending(c, id))
        } else {
            manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pending(c, id))
        }
    }

    private fun schedule(c: Context, a: JSONObject, now: Long) = setAlarm(c, nextTime(a, now), a.getString("id"))

    fun test(c: Context, seconds: Int) {
        channel(c)
        setAlarm(c, System.currentTimeMillis() + seconds * 1000L, TEST_ID)
    }

    fun ring(c: Context, id: String) {
        if (id == TEST_ID) {
            show(c, id, "LivestockGuard", label(c, "test", "Alerts are working"))
            return
        }
        val a = list(saved(c)).firstOrNull { it.getString("id") == id } ?: return // removed meanwhile
        val now = System.currentTimeMillis()
        schedule(c, a, now) // again tomorrow, until the feed is bought or the dose is given
        val days = dayNumber(a, now)
        // A vaccination brings its own words, also for being late.
        val own = a.optJSONObject("labels")
        fun words(key: String, fallback: String) =
            own?.optString(key)?.takeIf { it.isNotEmpty() } ?: label(c, key, fallback)
        val late = own?.optString("late").orEmpty()
        val text = when {
            days < 0 && late.isNotEmpty() -> late.replace("{d}", (-days).toString())
            days <= 0 -> words("empty", "Finished. Buy now.")
            days == 1 -> words("last", "Will finish tomorrow.")
            else -> words("left", "Only {d} days left.").replace("{d}", days.toString())
        }
        show(c, id, a.getString("title"), text)
    }

    fun allowed(c: Context): Boolean {
        val m = notifications(c)
        if (!m.areNotificationsEnabled()) return false
        if (Build.VERSION.SDK_INT < 26) return true
        val channel = m.getNotificationChannel(CHANNEL) ?: return true
        return channel.importance != NotificationManager.IMPORTANCE_NONE
    }

    private fun channel(c: Context) {
        if (Build.VERSION.SDK_INT < 26) return
        val ch = NotificationChannel(CHANNEL, label(c, "channel", "Low feed"), NotificationManager.IMPORTANCE_HIGH)
        ch.enableVibration(true)
        ch.vibrationPattern = VIBRATION
        notifications(c).createNotificationChannels(listOf(ch))
    }

    @Suppress("DEPRECATION")
    private fun show(c: Context, id: String, title: String, text: String) {
        channel(c)
        val b = if (Build.VERSION.SDK_INT >= 26) {
            Notification.Builder(c, CHANNEL)
        } else {
            Notification.Builder(c).setPriority(Notification.PRIORITY_HIGH).setVibrate(VIBRATION)
                .setSound(RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION))
        }
        val icon = c.resources.getIdentifier("ic_stat_feed", "drawable", c.packageName)
        b.setSmallIcon(if (icon != 0) icon else android.R.drawable.ic_popup_reminder)
            .setColor(0xFF0B5F6B.toInt())
            .setContentTitle(title)
            .setContentText(text)
            .setStyle(Notification.BigTextStyle().bigText(text))
            .setContentIntent(openApp(c, id))
            .setAutoCancel(true)
        notifications(c).notify(id, 1, b.build())
    }
}

class AlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        Alarms.ring(context, intent.getStringExtra(Alarms.EXTRA_ID) ?: return)
    }
}

class RestoreReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) = Alarms.restore(context)
}

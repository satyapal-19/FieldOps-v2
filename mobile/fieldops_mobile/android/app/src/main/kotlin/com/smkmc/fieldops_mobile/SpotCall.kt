package com.smkmc.fieldops_mobile

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.RingtoneManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import androidx.core.app.NotificationCompat
import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage

/**
 * A spot check rings like an incoming call: the phone's own ringtone, over the lock screen,
 * until the worker answers, snoozes or the time is up. Plain Android, no Flutter needed, so it
 * works at once when the app is closed. Nothing here decides anything: the app asks the server.
 */
object SpotCall {
    const val EXTRA_ID = "spot_check_id"
    const val EXTRA_ACTION = "spot_check_action"

    private const val CHANNEL = "spot_check_call_v1"
    private const val NOTIFICATION = 7301
    private const val PREFS = "spot_call"

    /** Time to answer, as on the server (SPOT_WINDOW_MINUTES). */
    const val WINDOW_MS = 10 * 60_000L

    /** Too little time left to be worth ringing. */
    private const val MIN_RING_MS = 15_000L

    /** Set while the app is on screen, so its own alert opens at once. */
    var onRing: ((String) -> Unit)? = null

    /** The app saves the texts in the worker's language; they are shown without Flutter. */
    fun saveTexts(context: Context, texts: Map<String, String>) {
        val edit = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
        texts.forEach { (key, value) -> edit.putString(key, value) }
        edit.apply()
    }

    fun ring(context: Context, id: String, forMs: Long) {
        if (forMs < MIN_RING_MS) return
        val texts = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        fun text(key: String, fallback: String) = texts.getString(key, null) ?: fallback
        val manager = context.getSystemService(NotificationManager::class.java)
        val ringtone = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE)
        val vibration = longArrayOf(0, 800, 600, 800, 600)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL, text("channel", "Spot checks"), NotificationManager.IMPORTANCE_HIGH
            )
            channel.setSound(
                ringtone,
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_NOTIFICATION_RINGTONE)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build()
            )
            channel.enableVibration(true)
            channel.vibrationPattern = vibration
            channel.lockscreenVisibility = Notification.VISIBILITY_PUBLIC
            manager.createNotificationChannel(channel)
        }
        val open = opens(context, id, "ring")
        val notification = NotificationCompat.Builder(context, CHANNEL)
            .setSmallIcon(R.drawable.ic_spot_check)
            .setContentTitle(text("title", "Spot check"))
            .setContentText(text("body", "Confirm you are on duty"))
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setCategory(NotificationCompat.CATEGORY_CALL)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setSound(ringtone)
            .setVibrate(vibration)
            .setOngoing(true)
            .setAutoCancel(false)
            .setTimeoutAfter(forMs)
            .setContentIntent(open)
            .setFullScreenIntent(open, true)
            .addAction(0, text("answer", "Answer now"), opens(context, id, "answer"))
            .build()
        // Rings again and again until it is cancelled or times out.
        notification.flags = notification.flags or Notification.FLAG_INSISTENT
        manager.notify(NOTIFICATION, notification)
        Handler(Looper.getMainLooper()).post { onRing?.invoke(id) }
    }

    fun silence(context: Context) =
        context.getSystemService(NotificationManager::class.java).cancel(NOTIFICATION)

    /** After a snooze: ring again at [atMs], for [forMs]. */
    fun ringAt(context: Context, id: String, atMs: Long, forMs: Long) {
        val alarms = context.getSystemService(AlarmManager::class.java)
        val again = snoozeIntent(context, Intent(context, SpotCallAlarm::class.java)
            .putExtra(EXTRA_ID, id)
            .putExtra("for_ms", forMs))
        val exact = Build.VERSION.SDK_INT < Build.VERSION_CODES.S || alarms.canScheduleExactAlarms()
        if (exact) alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, atMs, again)
        else alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, atMs, again)
    }

    fun cancelSnooze(context: Context) = context.getSystemService(AlarmManager::class.java)
        .cancel(snoozeIntent(context, Intent(context, SpotCallAlarm::class.java)))

    /** Android 14 lets people switch full-screen alerts off per app. */
    fun fullScreenAllowed(context: Context): Boolean =
        Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE ||
            context.getSystemService(NotificationManager::class.java).canUseFullScreenIntent()

    private fun opens(context: Context, id: String, action: String): PendingIntent =
        PendingIntent.getActivity(
            context,
            action.hashCode(),
            Intent(context, MainActivity::class.java)
                .setAction("com.smkmc.fieldops.SPOT_CHECK")
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
                .putExtra(EXTRA_ID, id)
                .putExtra(EXTRA_ACTION, action),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

    private fun snoozeIntent(context: Context, intent: Intent): PendingIntent =
        PendingIntent.getBroadcast(
            context, NOTIFICATION, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
}

class SpotCallAlarm : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getStringExtra(SpotCall.EXTRA_ID) ?: return
        SpotCall.ring(context, id, intent.getLongExtra("for_ms", 0))
    }
}

/**
 * An ordinary notification for an alert (the person left their ward or office, or someone below
 * them did) or a shift notice (time to check in or out, or a senior changed the shift). It names nobody (the push carries ids only); the app's inbox has the details.
 */
object StaffNotice {
    private const val CHANNEL = "staff_notice_v1"

    fun show(context: Context, data: Map<String, String>) {
        val texts = context.getSharedPreferences("spot_call", Context.MODE_PRIVATE)
        fun text(key: String, fallback: String) = texts.getString(key, null) ?: fallback
        val manager = context.getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL, text("notice_channel", "Messages"), NotificationManager.IMPORTANCE_HIGH)
            )
        }
        // "OUT_OF_ZONE" is for the person who left; their seniors get "ALERT". Shift notices
        // (kind SYSTEM) remind about check-in / check-out or say a senior changed the shift.
        val (title, body) = when (data["refType"]) {
            "OUT_OF_ZONE" -> text("left_title", "You are outside your work area") to
                text("left_body", "Please go back. Open FieldOps for details.")
            "SHIFT_IN" -> text("shift_in_title", "Your shift is starting") to
                text("shift_in_body", "Mark your attendance in FieldOps when you reach your work area.")
            "SHIFT_OUT" -> text("shift_out_title", "Your shift is ending") to
                text("shift_out_body", "Check out in FieldOps before you leave your work area.")
            "SHIFT_CHANGE" -> text("shift_change_title", "Your shift was changed") to
                text("shift_change_body", "Open FieldOps to see the new timings.")
            else -> text("alert_title", "Staff alert") to text("alert_body", "Open FieldOps to see who and where.")
        }
        val id = (data["notificationId"] ?: title).hashCode()
        val open = PendingIntent.getActivity(
            context,
            id,
            Intent(context, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        manager.notify(
            id,
            NotificationCompat.Builder(context, CHANNEL)
                .setSmallIcon(R.drawable.ic_spot_check)
                .setContentTitle(title)
                .setContentText(body)
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setAutoCancel(true)
                .setContentIntent(open)
                .build()
        )
    }
}

/** Firebase wakes the phone with ids only (no names, places or photos). */
class SpotCallService : FirebaseMessagingService() {
    override fun onMessageReceived(message: RemoteMessage) {
        if (message.data["kind"] == "ALERT") return StaffNotice.show(this, message.data)
        if (message.data["kind"] == "SYSTEM" && message.data["refType"]?.startsWith("SHIFT_") == true) {
            return StaffNotice.show(this, message.data)
        }
        if (message.data["kind"] != "SPOT_CHECK") return // everything else waits in the inbox
        val id = message.data["refId"] ?: return
        val late = if (message.sentTime > 0) System.currentTimeMillis() - message.sentTime else 0
        SpotCall.ring(this, id, SpotCall.WINDOW_MS - late.coerceAtLeast(0))
    }
}

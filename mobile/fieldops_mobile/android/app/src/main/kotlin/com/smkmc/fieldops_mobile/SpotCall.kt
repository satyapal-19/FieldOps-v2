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

/** Firebase wakes the phone with ids only (no names, places or photos). */
class SpotCallService : FirebaseMessagingService() {
    override fun onMessageReceived(message: RemoteMessage) {
        if (message.data["kind"] != "SPOT_CHECK") return // everything else waits in the inbox
        val id = message.data["refId"] ?: return
        val late = if (message.sentTime > 0) System.currentTimeMillis() - message.sentTime else 0
        SpotCall.ring(this, id, SpotCall.WINDOW_MS - late.coerceAtLeast(0))
    }
}

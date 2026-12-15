package com.smkmc.fieldops_mobile

import android.content.ComponentName
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import com.google.firebase.FirebaseApp
import com.google.firebase.messaging.FirebaseMessaging

class MainActivity : FlutterFragmentActivity() {

    private var spotCall: MethodChannel? = null

    /** The ringing spot check that opened the app, until Flutter asks for it. */
    private var pending: Map<String, String>? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // Not again when Android rebuilds the screen from an old intent.
        if (savedInstanceState == null) takeCall(intent)
        super.onCreate(savedInstanceState)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (takeCall(intent)) {
            spotCall?.invokeMethod("opened", pending)
            pending = null
        }
    }

    override fun onResume() {
        super.onResume()
        SpotCall.onRing = { id -> spotCall?.invokeMethod("opened", mapOf("id" to id, "action" to "ring")) }
    }

    override fun onPause() {
        SpotCall.onRing = null
        super.onPause()
    }

    private fun takeCall(intent: Intent?): Boolean {
        val id = intent?.getStringExtra(SpotCall.EXTRA_ID) ?: return false
        // Opened from the recent apps list, Android replays the old intent.
        if (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return false
        pending = mapOf("id" to id, "action" to (intent.getStringExtra(SpotCall.EXTRA_ACTION) ?: "ring"))
        overLockScreen(true)
        return true
    }

    /** Only while a spot check is open; the rest of the app stays behind the lock screen. */
    private fun overLockScreen(on: Boolean) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(on)
            setTurnScreenOn(on)
        } else {
            @Suppress("DEPRECATION")
            val flags = WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON
            if (on) window.addFlags(flags) else window.clearFlags(flags)
        }
    }

    private fun onSpotCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "register" -> {
                @Suppress("UNCHECKED_CAST")
                SpotCall.saveTexts(this, call.arguments as Map<String, String>)
                // A build without Firebase settings still works, only without ringing.
                if (FirebaseApp.getApps(this).isEmpty()) return result.success(null)
                FirebaseMessaging.getInstance().token.addOnCompleteListener {
                    result.success(if (it.isSuccessful) it.result else null)
                }
            }
            "unregister" -> {
                SpotCall.cancelSnooze(this)
                if (FirebaseApp.getApps(this).isEmpty()) return result.success(null)
                FirebaseMessaging.getInstance().deleteToken().addOnCompleteListener { result.success(null) }
            }
            "pending" -> {
                result.success(pending)
                pending = null
            }
            "silence" -> {
                SpotCall.silence(this)
                result.success(null)
            }
            "done" -> {
                overLockScreen(false)
                result.success(null)
            }
            "ringAt" -> {
                SpotCall.ringAt(
                    this, call.argument<String>("id")!!,
                    call.argument<Number>("at")!!.toLong(), call.argument<Number>("forMs")!!.toLong()
                )
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.smkmc.fieldops/phone_setup")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "maker" -> result.success(Build.MANUFACTURER)
                    "openMakerSettings" -> {
                        openMakerSettings()
                        result.success(null)
                    }
                    "fullScreenAllowed" -> result.success(SpotCall.fullScreenAllowed(this))
                    "openFullScreenSettings" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                            startActivity(Intent(
                                Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT,
                                Uri.fromParts("package", packageName, null)
                            ))
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        spotCall = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.smkmc.fieldops/spot_call")
            .also { it.setMethodCallHandler(::onSpotCall) }
    }

    /**
     * Opens the maker's own background-work page. These pages are undocumented and move between
     * versions, so each is tried in turn and the app's Android settings page is the last resort.
     */
    private fun openMakerSettings() {
        for ((pkg, page) in MAKER_PAGES) {
            try {
                startActivity(Intent().setComponent(ComponentName(pkg, page)))
                return
            } catch (_: Exception) {
                // Not on this phone, or not open to other apps: try the next one.
            }
        }
        startActivity(
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", packageName, null))
        )
    }

    private companion object {
        val MAKER_PAGES = listOf(
            // Xiaomi, Redmi, POCO
            "com.miui.securitycenter" to "com.miui.permcenter.autostart.AutoStartManagementActivity",
            // Vivo, iQOO
            "com.vivo.permissionmanager" to "com.vivo.permissionmanager.activity.BgStartUpManagerActivity",
            "com.iqoo.secure" to "com.iqoo.secure.ui.phoneoptimize.BgStartUpManager",
            // Oppo, Realme, OnePlus (ColorOS)
            "com.coloros.safecenter" to "com.coloros.safecenter.startupapp.StartupAppListActivity",
            "com.coloros.safecenter" to "com.coloros.safecenter.permission.startup.StartupAppListActivity",
            "com.oppo.safe" to "com.oppo.safe.permission.startup.StartupAppListActivity",
            // Samsung
            "com.samsung.android.lool" to "com.samsung.android.sm.battery.ui.BatteryActivity",
            "com.samsung.android.lool" to "com.samsung.android.sm.ui.battery.BatteryActivity",
        )
    }
}

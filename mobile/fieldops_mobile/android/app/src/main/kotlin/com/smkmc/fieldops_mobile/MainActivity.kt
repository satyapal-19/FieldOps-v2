package com.smkmc.fieldops_mobile

import android.content.ComponentName
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {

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
                    else -> result.notImplemented()
                }
            }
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

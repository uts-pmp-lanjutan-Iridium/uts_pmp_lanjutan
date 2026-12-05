package com.iridium.inventaris_warung

import android.content.Context
import android.content.ContextWrapper
import android.content.Intent
import android.content.IntentFilter
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.os.BatteryManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    // Nama channel harus identik persis dengan sisi Flutter (PlatformService)
    private val channelName = "com.iridium.inventaris_warung/connection"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "checkConnection" -> result.success(getDeviceStatus())
                    else -> result.notImplemented()
                }
            }
    }

    private fun getDeviceStatus(): Map<String, Any> {
        val connectivityManager =
            getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager

        val connected: Boolean
        val type: String

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val network = connectivityManager.activeNetwork
            val capabilities = connectivityManager.getNetworkCapabilities(network)
            connected =
                capabilities?.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET) == true

            type = if (!connected || capabilities == null) {
                "Offline"
            } else if (capabilities.hasTransport(NetworkCapabilities.TRANSPORT_WIFI)) {
                "Wi-Fi"
            } else if (capabilities.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR)) {
                "Seluler"
            } else if (capabilities.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET)) {
                "Ethernet"
            } else {
                "Lainnya"
            }
        } else {
            @Suppress("DEPRECATION")
            val activeInfo = connectivityManager.activeNetworkInfo
            @Suppress("DEPRECATION")
            connected = activeInfo?.isConnected == true
            @Suppress("DEPRECATION")
            type = if (!connected || activeInfo == null) {
                "Offline"
            } else if (activeInfo.type == ConnectivityManager.TYPE_WIFI) {
                "Wi-Fi"
            } else if (activeInfo.type == ConnectivityManager.TYPE_MOBILE) {
                "Seluler"
            } else if (activeInfo.type == ConnectivityManager.TYPE_ETHERNET) {
                "Ethernet"
            } else {
                "Lainnya"
            }
        }

        val deviceName = "${Build.MANUFACTURER} ${Build.MODEL}".trim()
        val androidVersion = "Android ${Build.VERSION.RELEASE}"

        return mapOf(
            "connected" to connected,
            "type" to type,
            "batteryLevel" to getBatteryLevel(),
            "deviceName" to deviceName,
            "androidVersion" to androidVersion
        )
    }

    private fun getBatteryLevel(): Int {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
            val batteryManager = getSystemService(Context.BATTERY_SERVICE) as BatteryManager
            batteryManager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
        } else {
            val intent = ContextWrapper(applicationContext).registerReceiver(
                null,
                IntentFilter(Intent.ACTION_BATTERY_CHANGED)
            )
            val level = intent?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
            val scale = intent?.getIntExtra(BatteryManager.EXTRA_SCALE, -1) ?: -1
            if (level >= 0 && scale > 0) level * 100 / scale else -1
        }
    }
}

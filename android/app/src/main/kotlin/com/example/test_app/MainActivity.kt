package com.example.test_app

import android.app.ActivityManager
import android.content.Intent
import android.content.IntentFilter
import android.net.TrafficStats
import android.os.BatteryManager
import android.os.Process
import android.os.SystemClock
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

/** Gives the Dart code the phone's current figures (performance page). */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "test_app/performance")
            .setMethodCallHandler { call, result ->
                if (call.method == "read") {
                    result.success(readStats())
                } else {
                    result.notImplemented()
                }
            }
    }

    /** Raw values; percentages and rates are computed in Dart. */
    private fun readStats(): Map<String, Any?> {
        val memory = ActivityManager.MemoryInfo()
        (getSystemService(ACTIVITY_SERVICE) as ActivityManager).getMemoryInfo(memory)

        // A null receiver only reads the last battery broadcast.
        val battery = registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
        val level = battery?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
        val scale = battery?.getIntExtra(BatteryManager.EXTRA_SCALE, -1) ?: -1
        val status = battery?.getIntExtra(BatteryManager.EXTRA_STATUS, -1) ?: -1
        // Tenths of a degree Celsius.
        val temperature = battery?.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, Int.MIN_VALUE)
            ?: Int.MIN_VALUE

        return mapOf(
            "timeMs" to SystemClock.elapsedRealtime(),
            "appCpuMs" to Process.getElapsedCpuTime(),
            "cores" to Runtime.getRuntime().availableProcessors(),
            "cpuSpeed" to cpuSpeed(),
            "ramTotal" to memory.totalMem,
            "ramAvailable" to memory.availMem,
            "rxBytes" to TrafficStats.getTotalRxBytes(),
            "txBytes" to TrafficStats.getTotalTxBytes(),
            "battery" to if (level >= 0 && scale > 0) level * 100 / scale else null,
            "charging" to (status == BatteryManager.BATTERY_STATUS_CHARGING ||
                status == BatteryManager.BATTERY_STATUS_FULL),
            "temperature" to if (temperature != Int.MIN_VALUE) temperature / 10.0 else null,
        )
    }

    /**
     * Current clock speed of the cores as a share of their maximum (0 to 1),
     * or null when the phone does not let apps read it.
     */
    private fun cpuSpeed(): Double? {
        var current = 0L
        var maximum = 0L
        for (core in 0 until Runtime.getRuntime().availableProcessors()) {
            val folder = "/sys/devices/system/cpu/cpu$core/cpufreq"
            val now = readNumber("$folder/scaling_cur_freq") ?: continue
            val max = readNumber("$folder/cpuinfo_max_freq") ?: continue
            current += now
            maximum += max
        }
        return if (maximum > 0) current.toDouble() / maximum else null
    }

    private fun readNumber(path: String): Long? =
        try {
            File(path).readText().trim().toLongOrNull()
        } catch (e: Exception) {
            null
        }
}
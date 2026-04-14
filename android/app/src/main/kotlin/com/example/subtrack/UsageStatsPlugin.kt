package com.example.subtrack // ⚠️ عدل السطر ده لو الباكدج بتاعتك مختلفة

import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.provider.Settings
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Calendar

class UsageStatsPlugin(private val context: Context) {

    companion object {
        const val CHANNEL = "com.subtrack/usage_stats"
    }

    fun register(flutterEngine: FlutterEngine) {
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "hasPermission" -> result.success(hasUsagePermission())
                "requestPermission" -> requestPermission()
                "getUsageStats" -> result.success(getUsageStats())
                else -> result.notImplemented()
            }
        }
    }

    private fun hasUsagePermission(): Boolean {
        val usm = context.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val cal = Calendar.getInstance()
        cal.add(Calendar.DAY_OF_YEAR, -1)
        val stats = usm.queryUsageStats(
            UsageStatsManager.INTERVAL_DAILY,
            cal.timeInMillis,
            System.currentTimeMillis()
        )
        return !stats.isNullOrEmpty()
    }

    private fun requestPermission() {
        val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
        intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK
        context.startActivity(intent)
    }

    private fun getUsageStats(): List<Map<String, Any>> {
        val usm = context.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val endTime   = System.currentTimeMillis()
        val startTime = endTime - (90L * 24 * 60 * 60 * 1000) // 90 days

        val stats = usm.queryUsageStats(
            UsageStatsManager.INTERVAL_BEST,
            startTime, endTime
        )

        return stats
            .filter { it.totalTimeInForeground > 0 }
            .map { stat ->
                mapOf(
                    "packageName"   to stat.packageName,
                    "lastTimeUsed"  to stat.lastTimeUsed,
                    "totalTime"     to stat.totalTimeInForeground,
                    "launchCount"   to 0
                )
            }
    }
}
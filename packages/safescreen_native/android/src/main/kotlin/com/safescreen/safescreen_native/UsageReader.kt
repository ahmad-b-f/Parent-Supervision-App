package com.safescreen.safescreen_native

import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.os.Build
import java.util.Calendar

object UsageReader {
    private const val EVENT_ACTIVITY_STOPPED = 23

    fun getUsageEvents(context: Context, startMs: Long, endMs: Long): List<Map<String, Any>> {
        if (endMs <= startMs) return emptyList()
        val usm = context.getSystemService(Context.USAGE_STATS_SERVICE) as? UsageStatsManager
            ?: return emptyList()

        val events = usm.queryEvents(startMs, endMs) ?: return emptyList()
        val event = UsageEvents.Event()
        val list = ArrayList<Map<String, Any>>()

        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            val typeName = mapEventType(event.eventType) ?: continue
            list.add(
                mapOf(
                    "package" to (event.packageName ?: ""),
                    "type" to typeName,
                    "timestampMs" to event.timeStamp,
                ),
            )
        }
        return list
    }

    fun getForegroundApp(context: Context): String? {
        val now = System.currentTimeMillis()
        val recentStart = now - 2 * 60 * 1000L
        val recent = scanForeground(context, recentStart, now)
        if (recent.seenRelevantEvent) {
            return recent.foregroundPackage
        }

        val cal = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        return scanForeground(context, cal.timeInMillis, now).foregroundPackage
    }

    private data class ScanResult(
        val foregroundPackage: String?,
        val seenRelevantEvent: Boolean,
    )

    private fun scanForeground(context: Context, startMs: Long, endMs: Long): ScanResult {
        val usm = context.getSystemService(Context.USAGE_STATS_SERVICE) as? UsageStatsManager
            ?: return ScanResult(null, false)
        val events = usm.queryEvents(startMs, endMs) ?: return ScanResult(null, false)
        val event = UsageEvents.Event()
        var current: String? = null
        var seen = false

        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            val pkg = event.packageName
            when (mapEventType(event.eventType)) {
                "resumed" -> {
                    if (!pkg.isNullOrEmpty()) {
                        current = pkg
                        seen = true
                    }
                }
                "paused", "stopped" -> {
                    if (current == pkg) {
                        current = null
                    }
                    seen = true
                }
                "screen_off", "shutdown" -> {
                    current = null
                    seen = true
                }
            }
        }
        return ScanResult(current, seen)
    }

    private fun mapEventType(eventType: Int): String? {
        return when (eventType) {
            UsageEvents.Event.ACTIVITY_RESUMED -> "resumed"
            UsageEvents.Event.ACTIVITY_PAUSED -> "paused"
            EVENT_ACTIVITY_STOPPED -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) "stopped" else null
            UsageEvents.Event.SCREEN_NON_INTERACTIVE -> "screen_off"
            UsageEvents.Event.KEYGUARD_HIDDEN -> "keyguard_hidden"
            UsageEvents.Event.DEVICE_SHUTDOWN -> "shutdown"
            else -> null
        }
    }
}

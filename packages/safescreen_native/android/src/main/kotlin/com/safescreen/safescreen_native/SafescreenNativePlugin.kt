package com.safescreen.safescreen_native

import android.content.Context
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

class SafescreenNativePlugin : FlutterPlugin, MethodCallHandler {
    private var channel: MethodChannel? = null
    private var applicationContext: Context? = null
    private var executor: ExecutorService? = null
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        applicationContext = flutterPluginBinding.applicationContext
        executor = Executors.newSingleThreadExecutor()
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "safescreen/native")
        channel?.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        val context = applicationContext
        if (context == null) {
            result.error("NO_CONTEXT", "Plugin is not attached to an Android context", null)
            return
        }

        when (call.method) {
            "getInstalledApps" -> runAsync("APPS_ERROR", result) {
                AppsReader.getInstalledApps(context)
            }
            "getDefaultLauncher" -> runSync("APPS_ERROR", result) {
                AppsReader.getDefaultLauncher(context)
            }
            "getSystemPackages" -> runSync("APPS_ERROR", result) {
                AppsReader.getSystemPackages(context)
            }
            "getUsageEvents" -> {
                val startMs = (call.argument<Number>("startMs"))?.toLong()
                val endMs = (call.argument<Number>("endMs"))?.toLong()
                if (startMs == null || endMs == null) {
                    result.error("INVALID_ARGS", "startMs and endMs are required", null)
                    return
                }
                runAsync("USAGE_ERROR", result) {
                    UsageReader.getUsageEvents(context, startMs, endMs)
                }
            }
            "getForegroundApp" -> runAsync("USAGE_ERROR", result) {
                UsageReader.getForegroundApp(context)
            }
            "hasUsageAccess" -> runSync("PERMISSION_ERROR", result) {
                PermissionHelper.hasUsageAccess(context)
            }
            "hasOverlayPermission" -> runSync("PERMISSION_ERROR", result) {
                PermissionHelper.hasOverlayPermission(context)
            }
            "showLock" -> {
                val pkg = call.argument<String>("package") ?: ""
                val title = call.argument<String>("title") ?: ""
                val message = call.argument<String>("message") ?: ""
                val okLabel = call.argument<String>("okLabel") ?: ""
                val askLabel = call.argument<String>("askLabel") ?: ""
                runSync("LOCK_ERROR", result) {
                    LockOverlay.showLock(context, pkg, title, message, okLabel, askLabel)
                }
            }
            "hideLock" -> runSync("LOCK_ERROR", result) {
                LockOverlay.hideLock(context)
                true
            }
            "isLockShowing" -> runSync("LOCK_ERROR", result) {
                LockOverlay.isLockShowing()
            }
            "showAlertNotification" -> {
                val channelId = call.argument<String>("channelId") ?: ""
                val channelName = call.argument<String>("channelName") ?: ""
                val channelDesc = call.argument<String>("channelDesc") ?: ""
                val notificationId = call.argument<Number>("notificationId")?.toInt() ?: 889
                val title = call.argument<String>("title") ?: ""
                val body = call.argument<String>("body") ?: ""
                if (channelId.isEmpty() || channelName.isEmpty()) {
                    result.error("INVALID_ARGS", "channelId and channelName are required", null)
                    return
                }
                runSync("NOTIF_ERROR", result) {
                    PermissionHelper.showAlertNotification(
                        context,
                        channelId,
                        channelName,
                        channelDesc,
                        notificationId,
                        title,
                        body,
                    )
                    true
                }
            }
            "openUsageAccessSettings" -> runSync("PERMISSION_ERROR", result) {
                PermissionHelper.openUsageAccessSettings(context)
                true
            }
            "getBatteryLevel" -> runSync("DEVICE_ERROR", result) {
                PermissionHelper.getBatteryLevel(context)
            }
            "getDeviceInfo" -> runSync("DEVICE_ERROR", result) {
                PermissionHelper.getDeviceInfo()
            }
            "ensureServiceChannel" -> {
                val id = call.argument<String>("id")
                val name = call.argument<String>("name")
                val description = call.argument<String>("description") ?: ""
                if (id.isNullOrEmpty() || name.isNullOrEmpty()) {
                    result.error("INVALID_ARGS", "id and name are required", null)
                    return
                }
                runSync("CHANNEL_ERROR", result) {
                    PermissionHelper.ensureServiceChannel(context, id, name, description)
                    true
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun runSync(code: String, result: Result, block: () -> Any?) {
        try {
            result.success(block())
        } catch (e: Exception) {
            result.error(code, e.message ?: code, null)
        }
    }

    private fun runAsync(code: String, result: Result, block: () -> Any?) {
        val exec = executor
        if (exec == null || exec.isShutdown) {
            result.error("SHUTDOWN", "Plugin executor is unavailable", null)
            return
        }
        exec.execute {
            try {
                val value = block()
                mainHandler.post { result.success(value) }
            } catch (e: Exception) {
                mainHandler.post { result.error(code, e.message ?: code, null) }
            }
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
        executor?.shutdown()
        executor = null
        applicationContext = null
    }
}

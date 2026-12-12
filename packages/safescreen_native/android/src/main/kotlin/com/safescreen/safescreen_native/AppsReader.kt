package com.safescreen.safescreen_native

import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.content.pm.ResolveInfo
import android.os.Build
import android.telecom.TelecomManager

object AppsReader {
    fun getInstalledApps(context: Context): List<Map<String, Any>> {
        val pm = context.packageManager
        val intent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        val activities: List<ResolveInfo> = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.queryIntentActivities(intent, PackageManager.ResolveInfoFlags.of(0))
        } else {
            @Suppress("DEPRECATION")
            pm.queryIntentActivities(intent, 0)
        }

        val seen = HashSet<String>()
        val result = ArrayList<Map<String, Any>>()
        val selfPkg = context.packageName

        for (info in activities) {
            val activityInfo = info.activityInfo ?: continue
            val pkg = activityInfo.packageName ?: continue
            if (pkg == selfPkg || !seen.add(pkg)) continue

            val rawLabel = info.loadLabel(pm)?.toString()?.trim() ?: ""
            val appName = rawLabel.ifEmpty { pkg }
            val appInfo = activityInfo.applicationInfo
            val isSystem = appInfo != null && (appInfo.flags and ApplicationInfo.FLAG_SYSTEM) != 0

            result.add(
                mapOf(
                    "package" to pkg,
                    "appName" to appName,
                    "isSystem" to isSystem,
                ),
            )
        }

        return result
    }

    fun getDefaultLauncher(context: Context): String? {
        val pm = context.packageManager
        val intent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME)
        val resolved = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.resolveActivity(
                intent,
                PackageManager.ResolveInfoFlags.of(PackageManager.MATCH_DEFAULT_ONLY.toLong()),
            )
        } else {
            @Suppress("DEPRECATION")
            pm.resolveActivity(intent, PackageManager.MATCH_DEFAULT_ONLY)
        }
        return resolved?.activityInfo?.packageName
    }

    fun getDefaultDialer(context: Context): String? {
        try {
            val telecom = context.getSystemService(Context.TELECOM_SERVICE) as? TelecomManager
            val pkg = telecom?.defaultDialerPackage
            if (!pkg.isNullOrEmpty()) return pkg
        } catch (_: Exception) {
        }

        val pm = context.packageManager
        val intent = Intent(Intent.ACTION_DIAL)
        val resolved = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.resolveActivity(
                intent,
                PackageManager.ResolveInfoFlags.of(PackageManager.MATCH_DEFAULT_ONLY.toLong()),
            )
        } else {
            @Suppress("DEPRECATION")
            pm.resolveActivity(intent, PackageManager.MATCH_DEFAULT_ONLY)
        }
        return resolved?.activityInfo?.packageName
    }

    fun getSystemPackages(context: Context): Map<String, String?> = mapOf(
        "self" to context.packageName,
        "launcher" to getDefaultLauncher(context),
        "dialer" to getDefaultDialer(context),
    )
}

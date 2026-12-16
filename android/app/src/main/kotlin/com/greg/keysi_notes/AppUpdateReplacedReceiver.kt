package com.greg.keysi_notes

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import java.io.File

class AppUpdateReplacedReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_MY_PACKAGE_REPLACED) {
            return
        }

        val updatesDir = File(context.cacheDir, AppUpdateHandler.UPDATES_CACHE_DIR)
        val markerFile = File(updatesDir, AppUpdateHandler.PENDING_UPDATE_MARKER_FILE)
        val wasInAppUpdate = markerFile.exists()
        val markerVersion = if (wasInAppUpdate) {
            runCatching { markerFile.readText().trim() }.getOrDefault("")
        } else {
            ""
        }

        cleanupUpdatesDirectory(updatesDir)

        if (!wasInAppUpdate) {
            return
        }

        val installedVersion = resolveInstalledVersion(context).ifEmpty { markerVersion }
        showUpdatedNotification(context, installedVersion)
    }

    private fun cleanupUpdatesDirectory(updatesDir: File) {
        if (!updatesDir.exists()) {
            return
        }
        runCatching {
            updatesDir.listFiles()?.forEach { child ->
                child.deleteRecursively()
            }
        }
    }

    private fun resolveInstalledVersion(context: Context): String {
        return runCatching {
            val packageInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                context.packageManager.getPackageInfo(
                    context.packageName,
                    PackageManager.PackageInfoFlags.of(0),
                )
            } else {
                @Suppress("DEPRECATION")
                context.packageManager.getPackageInfo(context.packageName, 0)
            }
            packageInfo.versionName?.trim().orEmpty()
        }.getOrDefault("")
    }

    private fun showUpdatedNotification(context: Context, version: String) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val hasPermission = ContextCompat.checkSelfPermission(
                context,
                Manifest.permission.POST_NOTIFICATIONS,
            ) == PackageManager.PERMISSION_GRANTED
            if (!hasPermission) {
                return
            }
        }

        val launchIntent = context.packageManager.getLaunchIntentForPackage(context.packageName)
            ?.apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
            } ?: return

        val pendingIntentFlags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }

        val pendingIntent = PendingIntent.getActivity(
            context,
            NOTIFICATION_ID,
            launchIntent,
            pendingIntentFlags,
        )

        ensureNotificationChannel(context)

        val bodyText = if (version.isNotEmpty()) {
            "Updated to version $version. Tap to open Keysi Notes."
        } else {
            "Update complete. Tap to open Keysi Notes."
        }

        val notification = NotificationCompat.Builder(context, UPDATE_CHANNEL_ID)
            .setSmallIcon(R.mipmap.launcher_icon)
            .setContentTitle("Keysi Notes updated")
            .setContentText(bodyText)
            .setAutoCancel(true)
            .setPriority(NotificationCompat.PRIORITY_DEFAULT)
            .setContentIntent(pendingIntent)
            .build()

        runCatching {
            NotificationManagerCompat.from(context).notify(NOTIFICATION_ID, notification)
        }
    }

    private fun ensureNotificationChannel(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            return
        }
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
            ?: return
        val channel = NotificationChannel(
            UPDATE_CHANNEL_ID,
            UPDATE_CHANNEL_NAME,
            NotificationManager.IMPORTANCE_DEFAULT,
        ).apply {
            description = UPDATE_CHANNEL_DESCRIPTION
        }
        manager.createNotificationChannel(channel)
    }

    companion object {
        private const val UPDATE_CHANNEL_ID = "keysi_app_updates"
        private const val UPDATE_CHANNEL_NAME = "App Updates"
        private const val UPDATE_CHANNEL_DESCRIPTION =
            "Notifications when Keysi Notes finishes installing an in-app update."
        private const val NOTIFICATION_ID = 90421
    }
}

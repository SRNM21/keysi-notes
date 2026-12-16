package com.greg.keysi_notes

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File

class AppUpdateHandler(private val context: Context) : MethodChannel.MethodCallHandler {
    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, CHANNEL_NAME).setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            METHOD_GET_SUPPORTED_ABIS -> {
                result.success(Build.SUPPORTED_ABIS.toList())
            }
            METHOD_CAN_REQUEST_PACKAGE_INSTALLS -> {
                result.success(canRequestPackageInstalls())
            }
            METHOD_INSTALL_APK -> {
                val filePath = call.argument<String>(ARG_FILE_PATH)
                val targetVersion = call.argument<String>(ARG_TARGET_VERSION)
                if (filePath.isNullOrBlank()) {
                    result.error(ERROR_INVALID_ARGS, "Missing APK file path.", null)
                    return
                }
                handleInstallApk(filePath, targetVersion, result)
            }
            else -> result.notImplemented()
        }
    }

    private fun canRequestPackageInstalls(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            context.packageManager.canRequestPackageInstalls()
        } else {
            true
        }
    }

    private fun openInstallPermissionSettings(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            return true
        }
        return try {
            val intent = Intent(
                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                Uri.parse("package:${context.packageName}"),
            ).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            context.startActivity(intent)
            true
        } catch (_: Throwable) {
            false
        }
    }

    private fun handleInstallApk(
        filePath: String,
        targetVersion: String?,
        result: MethodChannel.Result,
    ) {
        val updatesDir = File(context.cacheDir, UPDATES_CACHE_DIR).canonicalFile
        val apkFile = File(filePath).canonicalFile

        val updatesDirPath = updatesDir.path + File.separator
        if (!apkFile.path.startsWith(updatesDirPath) || !apkFile.exists() || !apkFile.isFile) {
            result.error(ERROR_INVALID_APK, "Downloaded update file could not be verified.", null)
            return
        }

        if (!canRequestPackageInstalls()) {
            openInstallPermissionSettings()
            result.success(OUTCOME_PERMISSION_REQUIRED)
            return
        }

        try {
            writePendingUpdateMarker(updatesDir, targetVersion)
            val authority = "${context.packageName}$FILE_PROVIDER_AUTHORITY_SUFFIX"
            val apkUri = FileProvider.getUriForFile(context, authority, apkFile)
            val installIntent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(apkUri, APK_MIME_TYPE)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            context.startActivity(installIntent)
            result.success(OUTCOME_INSTALLER_LAUNCHED)
        } catch (e: Throwable) {
            deletePendingUpdateMarker(updatesDir)
            result.error(ERROR_INSTALL_FAILED, e.message ?: "Unable to launch package installer.", null)
        }
    }

    private fun writePendingUpdateMarker(updatesDir: File, targetVersion: String?) {
        if (!updatesDir.exists()) {
            updatesDir.mkdirs()
        }
        val markerFile = File(updatesDir, PENDING_UPDATE_MARKER_FILE)
        markerFile.writeText(targetVersion?.trim().orEmpty())
    }

    private fun deletePendingUpdateMarker(updatesDir: File) {
        val markerFile = File(updatesDir, PENDING_UPDATE_MARKER_FILE)
        if (markerFile.exists()) {
            markerFile.delete()
        }
    }

    companion object {
        const val CHANNEL_NAME = "com.greg.keysi_notes/app_updater"
        const val UPDATES_CACHE_DIR = "app_updates"
        const val PENDING_UPDATE_MARKER_FILE = "pending_update.version"

        private const val METHOD_GET_SUPPORTED_ABIS = "getSupportedAbis"
        private const val METHOD_CAN_REQUEST_PACKAGE_INSTALLS = "canRequestPackageInstalls"
        private const val METHOD_INSTALL_APK = "installApk"

        private const val ARG_FILE_PATH = "filePath"
        private const val ARG_TARGET_VERSION = "targetVersion"

        private const val OUTCOME_INSTALLER_LAUNCHED = "installer_launched"
        private const val OUTCOME_PERMISSION_REQUIRED = "permission_required"

        private const val ERROR_INVALID_ARGS = "INVALID_ARGS"
        private const val ERROR_INVALID_APK = "INVALID_APK"
        private const val ERROR_INSTALL_FAILED = "INSTALL_FAILED"

        private const val FILE_PROVIDER_AUTHORITY_SUFFIX = ".app_update.fileprovider"
        private const val APK_MIME_TYPE = "application/vnd.android.package-archive"
    }
}

package com.daniel.himnario_mr

import android.Manifest
import android.app.DownloadManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.core.content.FileProvider
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.BufferedInputStream
import java.io.File
import java.io.FileOutputStream
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.Executors

class MainActivity : AudioServiceActivity() {
    companion object {
        private const val CHANNEL_NAME = "com.daniel.himnario_mr/native"
        private const val UPDATE_EVENT_CHANNEL = "com.daniel.himnario_mr/update_events"
        private const val REQ_POST_NOTIFICATIONS = 9021
        private const val REQ_INSTALL_PACKAGES = 9022
    }

    private var eventSink: EventChannel.EventSink? = null
    private val mainHandler = Handler(Looper.getMainLooper())
    private val executor = Executors.newSingleThreadExecutor()
    private var pendingApkFile: File? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        requestNotificationPermissionIfNeeded()

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, UPDATE_EVENT_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                }

                override fun onCancel(arguments: Any?) {
                    eventSink = null
                }
            })

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL_NAME)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "requestNotificationPermission" -> {
                        requestNotificationPermissionIfNeeded()
                        result.success(true)
                    }
                    "downloadAudioFile" -> {
                        val url = call.argument<String>("url") ?: ""
                        val filename = call.argument<String>("filename") ?: "alabanza.mp3"
                        val title = call.argument<String>("title") ?: filename
                        if (url.isBlank()) {
                            result.error("INVALID_URL", "URL vacía", null)
                        } else {
                            downloadWithManager(url, filename, title, result)
                        }
                    }
                    "downloadAndInstallApk" -> {
                        val url = call.argument<String>("url") ?: ""
                        if (url.isBlank()) {
                            result.error("INVALID_URL", "URL de actualización vacía", null)
                        } else {
                            result.success(true)
                            downloadAndInstallApk(url)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun sendUpdateEvent(
        status: String,
        percent: Int = -1,
        downloadedBytes: Long = 0,
        totalBytes: Long = -1,
        message: String? = null
    ) {
        mainHandler.post {
            val payload = hashMapOf<String, Any>(
                "status" to status,
                "percent" to percent,
                "downloadedBytes" to downloadedBytes,
                "totalBytes" to totalBytes
            )
            if (message != null) {
                payload["message"] = message
            }
            eventSink?.success(payload)
        }
    }

    private fun downloadAndInstallApk(apkUrl: String) {
        executor.execute {
            var conn: HttpURLConnection? = null
            try {
                val updatesDir = File(cacheDir, "apk_updates").apply { mkdirs() }
                val tempFile = File(updatesDir, "HimnarioMR_update.apk.part")
                val targetFile = File(updatesDir, "HimnarioMR_update.apk")
                if (tempFile.exists()) tempFile.delete()

                var currentUrl = apkUrl
                var redirects = 0
                while (redirects < 5) {
                    val urlObj = URL(currentUrl)
                    conn = (urlObj.openConnection() as HttpURLConnection).apply {
                        instanceFollowRedirects = false
                        connectTimeout = 20000
                        readTimeout = 45000
                        setRequestProperty("User-Agent", "HimnarioMR-Flutter-Updater")
                    }
                    val code = conn.responseCode
                    if (code in 300..399) {
                        val loc = conn.getHeaderField("Location")
                        conn.disconnect()
                        if (loc.isNullOrBlank()) break
                        currentUrl = URL(urlObj, loc).toString()
                        redirects++
                        continue
                    }
                    break
                }

                val responseCode = conn?.responseCode ?: 0
                if (conn == null || responseCode !in 200..299) {
                    sendUpdateEvent(
                        status = "error",
                        message = "Error HTTP al descargar el APK ($responseCode)"
                    )
                    return@execute
                }

                val totalLength = conn.contentLengthLong
                BufferedInputStream(conn.inputStream).use { input ->
                    FileOutputStream(tempFile).use { output ->
                        val buf = ByteArray(16384)
                        var downloaded = 0L
                        var lastPercent = -1
                        while (true) {
                            val read = input.read(buf)
                            if (read == -1) break
                            output.write(buf, 0, read)
                            downloaded += read
                            if (totalLength > 0) {
                                val pct = ((downloaded * 100L) / totalLength).toInt().coerceIn(0, 100)
                                if (pct != lastPercent) {
                                    lastPercent = pct
                                    sendUpdateEvent("downloading", pct, downloaded, totalLength)
                                }
                            } else if (downloaded % 262144 < 16384) {
                                sendUpdateEvent("downloading", -1, downloaded, -1)
                            }
                        }
                        output.flush()
                    }
                }

                if (tempFile.length() < 1_000_000L) {
                    tempFile.delete()
                    sendUpdateEvent("error", message = "El archivo descargado está incompleto.")
                    return@execute
                }

                if (targetFile.exists()) targetFile.delete()
                if (!tempFile.renameTo(targetFile)) {
                    sendUpdateEvent("error", message = "No se pudo preparar el archivo instalador.")
                    return@execute
                }

                mainHandler.post { triggerApkInstaller(targetFile) }
            } catch (e: Exception) {
                sendUpdateEvent("error", message = "Error al descargar actualización: ${e.message}")
            } finally {
                conn?.disconnect()
            }
        }
    }

    private fun triggerApkInstaller(apkFile: File) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && !packageManager.canRequestPackageInstalls()) {
                pendingApkFile = apkFile
                sendUpdateEvent("needs_permission", 100, apkFile.length(), apkFile.length())
                val permIntent = Intent(
                    Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                    Uri.parse("package:$packageName")
                )
                @Suppress("DEPRECATION")
                startActivityForResult(permIntent, REQ_INSTALL_PACKAGES)
                return
            }
            launchInstallerIntent(apkFile)
        } catch (e: Exception) {
            sendUpdateEvent("error", message = "Error al iniciar instalador: ${e.message}")
        }
    }

    private fun launchInstallerIntent(apkFile: File) {
        try {
            val apkUri = FileProvider.getUriForFile(
                applicationContext,
                "$packageName.update.fileprovider",
                apkFile
            )
            val installIntent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(apkUri, "application/vnd.android.package-archive")
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(installIntent)
            sendUpdateEvent("installer_opened", 100, apkFile.length(), apkFile.length())
        } catch (e: Exception) {
            sendUpdateEvent("error", message = "No se pudo abrir el instalador: ${e.message}")
        }
    }

    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == REQ_INSTALL_PACKAGES) {
            val apk = pendingApkFile
            pendingApkFile = null
            if (apk != null && apk.exists()) {
                if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O || packageManager.canRequestPackageInstalls()) {
                    launchInstallerIntent(apk)
                } else {
                    sendUpdateEvent("error", message = "Permiso para instalar actualizaciones no concedido.")
                }
            }
        }
    }

    private fun requestNotificationPermissionIfNeeded() {
        if (Build.VERSION.SDK_INT >= 33) {
            if (ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS)
                != PackageManager.PERMISSION_GRANTED
            ) {
                ActivityCompat.requestPermissions(
                    this,
                    arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                    REQ_POST_NOTIFICATIONS
                )
            }
        }
    }

    private fun downloadWithManager(
        url: String,
        filename: String,
        title: String,
        result: MethodChannel.Result
    ) {
        try {
            var safeName = filename.replace(Regex("[\\\\/?%*:|\"<>]"), "_").trim()
            if (!safeName.lowercase().endsWith(".mp3")) {
                safeName += ".mp3"
            }
            val dm = applicationContext.getSystemService(Context.DOWNLOAD_SERVICE) as? DownloadManager
            if (dm == null) {
                result.error("NO_DOWNLOAD_MANAGER", "DownloadManager no disponible", null)
                return
            }
            val req = DownloadManager.Request(Uri.parse(url)).apply {
                setTitle(title)
                setDescription("Descargando audio - HimnarioMR")
                setNotificationVisibility(DownloadManager.Request.VISIBILITY_VISIBLE_NOTIFY_COMPLETED)
                setDestinationInExternalPublicDir(Environment.DIRECTORY_DOWNLOADS, safeName)
                @Suppress("DEPRECATION")
                allowScanningByMediaScanner()
            }
            val id = dm.enqueue(req)
            result.success(hashMapOf("downloadId" to id, "filename" to safeName))
        } catch (e: Exception) {
            result.error("DOWNLOAD_ERROR", "Error al descargar: ${e.message}", null)
        }
    }
}

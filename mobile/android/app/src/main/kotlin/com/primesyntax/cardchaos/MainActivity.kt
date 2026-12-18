package com.primesyntax.cardchaos

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Intent
import android.content.pm.PackageInfo
import android.content.pm.PackageManager
import android.net.Uri
import android.net.wifi.WifiManager
import android.os.Build
import android.provider.Settings
import androidx.core.app.NotificationCompat
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

/** Pont natif : liens, mises à jour, Wi-Fi local, fréquence d'écran, notifications. */
class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var lock: WifiManager.MulticastLock? = null
    private var asking: MethodChannel.Result? = null

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        channel = MethodChannel(engine.dartExecutor.binaryMessenger, "cardchaos/native").apply {
            setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "initialLink" -> result.success(intent?.dataString)
                        "refreshRate" -> { refreshRate(call.arguments as Int); result.success(null) }
                        "multicast" -> { multicast(call.arguments as Boolean); result.success(null) }
                        "abi" -> result.success(Build.SUPPORTED_ABIS.firstOrNull { it in listOf("arm64-v8a", "armeabi-v7a", "x86_64") })
                        "updateDir" -> result.success(updateDir().path)
                        "sameSignature" -> result.success(sameSignature(call.arguments as String))
                        "install" -> result.success(install(call.arguments as String))
                        "openUrl" -> {
                            val uri = Uri.parse(call.arguments as String)
                            if (uri.scheme == "https") startActivity(Intent(Intent.ACTION_VIEW, uri))
                            result.success(null)
                        }
                        "askNotifications" -> askNotifications(result)
                        "pushToken" -> pushToken(result)
                        "notify" -> {
                            notify(call.argument<Int>("id")!!, call.argument<String>("title")!!, call.argument<String>("body")!!)
                            result.success(null)
                        }
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.error("native", e.message, null)
                }
            }
        }
    }

    override fun onResume() {
        super.onResume()
        PushService.foreground = true
    }

    override fun onPause() {
        PushService.foreground = false
        super.onPause()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        intent.dataString?.let { channel?.invokeMethod("link", it) }
    }

    override fun onDestroy() {
        multicast(false)
        super.onDestroy()
    }

    /** 0 = fréquence maximale de l'écran. */
    private fun refreshRate(fps: Int) {
        val modes = screen.supportedModes
        val now = screen.mode
        val same = modes.filter { it.physicalWidth == now.physicalWidth && it.physicalHeight == now.physicalHeight }
        val best = if (fps == 0) same.maxByOrNull { it.refreshRate } else same.filter { it.refreshRate <= fps + 1 }.maxByOrNull { it.refreshRate }
        window.attributes = window.attributes.apply { preferredDisplayModeId = best?.modeId ?: 0 }
    }

    @Suppress("DEPRECATION")
    private val screen get() = windowManager.defaultDisplay

    private fun multicast(on: Boolean) {
        if (on && lock == null) {
            lock = (applicationContext.getSystemService(WIFI_SERVICE) as WifiManager).createMulticastLock("cardchaos").apply { setReferenceCounted(false); acquire() }
        } else if (!on) {
            lock?.release()
            lock = null
        }
    }

    private fun updateDir() = File(cacheDir, "updates").apply { mkdirs() }

    private fun certificates(info: PackageInfo?): Set<String> {
        val s = if (Build.VERSION.SDK_INT >= 28) {
            info?.signingInfo?.apkContentsSigners
        } else {
            @Suppress("DEPRECATION") info?.signatures
        }
        return s?.map { it.toCharsString() }?.toSet() ?: emptySet()
    }

    /** Même paquet, même certificat et version non inférieure, sinon l'APK est refusé. */
    private fun sameSignature(path: String): Boolean {
        val flag = if (Build.VERSION.SDK_INT >= 28) PackageManager.GET_SIGNING_CERTIFICATES else @Suppress("DEPRECATION") PackageManager.GET_SIGNATURES
        val apk = packageManager.getPackageArchiveInfo(path, flag) ?: return false
        val mine = packageManager.getPackageInfo(packageName, flag)
        val a = certificates(apk)
        return apk.packageName == packageName && a.isNotEmpty() && a == certificates(mine)
    }

    private fun install(path: String): String {
        val file = File(path)
        if (!file.exists() || file.canonicalFile.parentFile != updateDir().canonicalFile) return "error"
        if (!packageManager.canRequestPackageInstalls()) {
            startActivity(Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, Uri.parse("package:$packageName")))
            return "permission"
        }
        val uri = FileProvider.getUriForFile(this, "$packageName.files", file)
        startActivity(Intent(Intent.ACTION_VIEW).setDataAndType(uri, "application/vnd.android.package-archive").addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK))
        return "ok"
    }

    /** Jeton Firebase Cloud Messaging de cet appareil, ou null tant que Firebase n'est pas configuré. */
    private fun pushToken(result: MethodChannel.Result) {
        if (!App.ready) return result.success(null)
        com.google.firebase.messaging.FirebaseMessaging.getInstance().token
            .addOnSuccessListener { result.success(it) }
            .addOnFailureListener { result.success(null) }
    }

    private fun askNotifications(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < 33 || checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED) {
            result.success(true)
            return
        }
        asking?.success(false)
        asking = result
        requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 41)
    }

    override fun onRequestPermissionsResult(code: Int, permissions: Array<out String>, results: IntArray) {
        super.onRequestPermissionsResult(code, permissions, results)
        if (code != 41) return
        asking?.success(results.firstOrNull() == PackageManager.PERMISSION_GRANTED)
        asking = null
    }

    private fun notify(id: Int, title: String, body: String) {
        val m = getSystemService(NotificationManager::class.java)
        m.createNotificationChannel(NotificationChannel("social", "Invitations", NotificationManager.IMPORTANCE_HIGH))
        val open = PendingIntent.getActivity(this, 0, Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP), PendingIntent.FLAG_IMMUTABLE)
        m.notify(
            id,
            NotificationCompat.Builder(this, "social").setSmallIcon(R.drawable.ic_notify).setColor(0xFF8B5CFF.toInt())
                .setContentTitle(title).setContentText(body).setContentIntent(open).setAutoCancel(true).build(),
        )
    }
}

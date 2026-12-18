package com.primesyntax.cardchaos

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Intent
import android.net.Uri
import androidx.core.app.NotificationCompat
import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage

/** Notifications envoyées par le serveur : tour de jeu, invitation, partie publique, demande d'ami. */
class PushService : FirebaseMessagingService() {
    override fun onMessageReceived(message: RemoteMessage) {
        // Application à l'écran : elle affiche déjà ses propres alertes.
        if (foreground) return
        val d = message.data
        val title = d["ti"] ?: return
        val body = d["b"] ?: ""
        val code = d["c"] ?: ""
        val kind = d["k"] ?: "invite"
        val m = getSystemService(NotificationManager::class.java)
        val turn = kind == "turn"
        val channel = if (turn) "turn" else "social"
        m.createNotificationChannel(NotificationChannel(channel, if (turn) "Tour de jeu" else "Invitations", NotificationManager.IMPORTANCE_HIGH))
        val open = Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_NEW_TASK)
        if (code.matches(Regex("^[A-Z0-9]{6}$"))) open.setAction(Intent.ACTION_VIEW).setData(Uri.parse("cardchaos://join/$code"))
        val pending = PendingIntent.getActivity(this, (kind + code).hashCode(), open, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        m.notify(
            (kind + code).hashCode(),
            NotificationCompat.Builder(this, channel).setSmallIcon(R.drawable.ic_notify).setColor(0xFF8B5CFF.toInt())
                .setContentTitle(title).setContentText(body).setContentIntent(pending).setAutoCancel(true)
                .setCategory(if (turn) NotificationCompat.CATEGORY_REMINDER else NotificationCompat.CATEGORY_SOCIAL)
                .setTimeoutAfter(if (turn) 120_000L else 600_000L).build(),
        )
    }

    override fun onNewToken(token: String) {}

    companion object {
        @Volatile var foreground = false
    }
}

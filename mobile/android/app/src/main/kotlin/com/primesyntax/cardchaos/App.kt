package com.primesyntax.cardchaos

import android.app.Application
import com.google.firebase.FirebaseApp
import com.google.firebase.FirebaseOptions

/** Démarre Firebase Cloud Messaging, même quand une notification réveille l'application fermée. */
class App : Application() {
    override fun onCreate() {
        super.onCreate()
        if (!ready) return
        try {
            if (FirebaseApp.getApps(this).isEmpty()) {
                FirebaseApp.initializeApp(
                    this,
                    FirebaseOptions.Builder()
                        .setApplicationId(APP_ID)
                        .setApiKey("AIzaSyD39GIbGoaZepVfNB1Qj33VLus_x-hR5Jg")
                        .setProjectId("budget-master-pro-27c23")
                        .setGcmSenderId("625395489880")
                        .build(),
                )
            }
        } catch (_: Exception) {
        }
    }

    companion object {
        /** Identifiant de l'application Android dans la console Firebase (Paramètres du projet). */
        const val APP_ID = "1:625395489880:android:90d19fa73910cd63dafe2d"
        val ready get() = APP_ID.isNotEmpty()
    }
}

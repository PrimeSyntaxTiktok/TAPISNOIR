import java.util.Properties

plugins {
    id("com.android.application")
    // Le plugin Flutter s'applique après celui d'Android.
    id("dev.flutter.flutter-gradle-plugin")
}

// Clé de signature hors du dépôt : signing/key.properties (voir documentation/DEPLOIEMENT.md).
val signing = Properties().apply {
    val f = rootProject.file("../../signing/key.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}

android {
    namespace = "com.primesyntax.cardchaos"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.primesyntax.cardchaos"
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (signing.isNotEmpty()) {
            create("release") {
                storeFile = rootProject.file("../../signing/${signing["storeFile"]}")
                storePassword = signing["storePassword"] as String
                keyAlias = signing["keyAlias"] as String
                keyPassword = signing["keyPassword"] as String
            }
        }
    }

    buildTypes {
        debug {
            applicationIdSuffix = ".debug"
        }
        release {
            // Sans la clé, la compilation reste possible mais l'APK n'est pas signé.
            signingConfig = signingConfigs.findByName("release")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    implementation("androidx.core:core-ktx:1.16.0")
    // Notifications quand l'application est fermée.
    implementation("com.google.firebase:firebase-messaging:24.1.0")
}

flutter {
    source = "../.."
}

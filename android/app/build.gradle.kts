import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Own signing key for the store: android/key.properties with storeFile, storePassword, keyAlias, keyPassword.
val key = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

// The processors this build is for (flutter build apk --target-platform ...).
val processors = (project.findProperty("target-platform") as String?).orEmpty().split(",")
    .mapNotNull { mapOf("android-arm" to "armeabi-v7a", "android-arm64" to "arm64-v8a", "android-x64" to "x86_64")[it] }

android {
    namespace = "app.kashif.kashif_aatal"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Choose your own before the first upload to Google Play; it can never change afterwards.
        applicationId = "app.kashif.kashif_aatal"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // Some libraries bring files for every processor. A phone that finds its own folder without
        // Flutter's files in it cannot start the app, so only complete folders are kept.
        if (processors.isNotEmpty() && project.findProperty("split-per-abi") != "true") {
            ndk {
                abiFilters.clear()
                abiFilters += processors
            }
        }
    }

    signingConfigs {
        if (key.isNotEmpty()) {
            create("store") {
                storeFile = file(key.getProperty("storeFile"))
                storePassword = key.getProperty("storePassword")
                keyAlias = key.getProperty("keyAlias")
                keyPassword = key.getProperty("keyPassword")
            }
        }
    }

    // packed inside the file: it is less than half the size to download, and the phone unpacks only what it needs
    packaging {
        jniLibs.useLegacyPackaging = true
    }

    buildTypes {
        release {
            // Without key.properties the test key is used: fine for installing by hand, refused by Google Play.
            signingConfig = signingConfigs.getByName(if (key.isNotEmpty()) "store" else "debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

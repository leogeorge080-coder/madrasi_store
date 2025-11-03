// android/settings.gradle.kts

pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }

    // Read flutter.sdk from local.properties
    val props = java.util.Properties()
    val lp = file("local.properties")
    if (lp.exists()) lp.inputStream().use { props.load(it) }
    val flutterSdkPath = props.getProperty("flutter.sdk")
        ?: System.getenv("FLUTTER_SDK")
        ?: error("flutter.sdk not set in local.properties; run `flutter doctor`")
    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"

    // Keep AGP modern to work with Kotlin 2.1.x
    id("com.android.application") version "8.7.2" apply false

    // ✅ Upgrade Kotlin to 2.1.x
    id("org.jetbrains.kotlin.android") version "2.1.0" apply false
}

include(":app")

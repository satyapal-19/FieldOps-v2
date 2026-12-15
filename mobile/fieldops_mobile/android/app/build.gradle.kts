import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing: android/key.properties (git-ignored) points at the SMKC keystore.
//   storeFile=C:/fieldops-signing/fieldops-release.jks
//   storePassword=...   keyAlias=fieldops   keyPassword=...
// Without it, release builds fall back to the debug key: fine on a test phone, never for
// staff phones (a debug-signed app cannot be updated by a properly signed one).
val keyProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}
val hasReleaseKey = keyProperties.getProperty("storeFile") != null

// Google's satellite map (optional): flutter build --dart-define=GOOGLE_MAPS_KEY=... Flutter hands
// the defines over as base64, so the app and its manifest get the key from one place.
val dartDefines = (project.findProperty("dart-defines") as String?).orEmpty()
    .split(",")
    .filter { it.isNotBlank() }
    .map { String(Base64.getDecoder().decode(it)) }
    .associate { it.substringBefore("=") to it.substringAfter("=") }
val googleMapsKey = dartDefines["GOOGLE_MAPS_KEY"].orEmpty()

// Firebase push (optional, rings spot checks): deploy/build-apk.ps1 reads these from
// google-services.json. Firebase starts itself from the resources; without them it stays off.
val firebaseResources = mapOf(
    "google_app_id" to dartDefines["FCM_APP_ID"],
    "google_api_key" to dartDefines["FCM_API_KEY"],
    "gcm_defaultSenderId" to dartDefines["FCM_SENDER_ID"],
    "project_id" to dartDefines["FCM_PROJECT_ID"],
).filterValues { !it.isNullOrBlank() }

android {
    namespace = "com.smkmc.fieldops_mobile"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.smkmc.fieldops_mobile"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["googleMapsKey"] = googleMapsKey
        firebaseResources.forEach { (name, value) -> resValue("string", name, value!!) }
    }

    buildFeatures {
        resValues = true
    }

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                storeFile = file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (hasReleaseKey) "release" else "debug")
        }
    }
}

dependencies {
    implementation("com.google.firebase:firebase-messaging:25.1.3")
}

flutter {
    source = "../.."
}

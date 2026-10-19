import java.util.Properties

// Release signing credentials. Kept out of the repo (android/.gitignore covers
// key.properties, *.jks and *.keystore) because whoever holds this key can ship
// an update that Google Play will accept as genuinely yours.
// Create it from key.properties.example — see PUSH_SETUP.md / RELEASE_SIGNING.md.
val keystoreProperties = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}
val hasReleaseKeystore = keystoreProperties.getProperty("storeFile") != null

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    // Must come after the Android plugin. Processes google-services.json.
    id("com.google.gms.google-services")
}

android {
    namespace = "com.carnetmmm.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // Required by flutter_local_notifications (it uses java.time on API < 26).
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // Application id — permanent once published to Google Play. Must match the
        // package name registered for the Firebase Android app (google-services.json).
        applicationId = "com.carnetmmm.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                storeFile = rootProject.file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Keep rules for reflection-based SDKs (Razorpay). R8 shrinking is
            // on by default for Flutter release builds; listing the file here
            // makes the dependency explicit rather than relying on the plugin.
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
            // Falls back to the debug key when key.properties is absent, so local
            // `flutter run --release` still works. That fallback is LOUD on purpose:
            // a debug-signed APK installs fine and looks completely normal, but Play
            // rejects it, and an app once published under a key can never be updated
            // with a different one.
            if (hasReleaseKeystore) {
                signingConfig = signingConfigs.getByName("release")
            } else {
                signingConfig = signingConfigs.getByName("debug")
                logger.warn("========================================================")
                logger.warn(" WARNING: release build is signed with the DEBUG key.")
                logger.warn(" android/key.properties not found.")
                logger.warn(" This APK CANNOT be published to Google Play.")
                logger.warn(" Fine for sideloading/testing; see RELEASE_SIGNING.md.")
                logger.warn("========================================================")
            }
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

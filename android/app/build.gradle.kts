import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The release key lives outside the repository. CI writes key.properties
// from secrets; without it, release builds fall back to the debug key and
// must not be published.
val keyProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

android {
    namespace = "net.wiseless.wisetalk"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // flutter_local_notifications needs newer Java APIs on old Androids.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "net.wiseless.wisetalk"
        // Android 11: the first that lets the app keep call keys out of
        // the system log (lib/data/android_logs.dart).
        minSdk = 30
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keyProperties.isNotEmpty()) {
            create("release") {
                storeFile = rootProject.file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
        }
    }

    packaging {
        jniLibs {
            // The desktop tray's library, built for every platform: 6.6 MB no phone loads.
            excludes += "**/libcnativeapi.so"
            // Compressed: the file comes straight from GitHub, and no store does it on the way.
            useLegacyPackaging = true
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

// What is left in the APK decides where it installs, and the plugins bring
// their libraries for every processor, while the app itself is built for these
// two (scripts/build-android.sh). Elsewhere it would install and not start.
androidComponents {
    onVariants(selector().withBuildType("release")) { variant ->
        for (abi in listOf("x86", "x86_64", "riscv64")) {
            variant.packaging.jniLibs.excludes.add("**/$abi/*.so")
        }
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    // ScreenSound.kt hooks into flutter_webrtc's audio processing, whose
    // interfaces extend libwebrtc's: the same version flutter_webrtc ships.
    compileOnly("io.github.webrtc-sdk:android:150.7871.10")
}

android {
    namespace = "com.example.chartroom"

    // 🔥 REQUIRED by shared_preferences_android
    compileSdk = 36

    defaultConfig {
        applicationId = "com.example.chartroom"

        // 🔥 Must be >= 21
        minSdk = 21

        // Can stay 34 or 36 (both OK)
        targetSdk = 36

        versionCode = 1
        versionName = "1.0"
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17

        // 🔥 Required for flutter_local_notifications
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

dependencies {
    // 🔥 Required for desugaring
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}

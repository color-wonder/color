import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    fun loadKeystoreProperties(fileName: String): Pair<Properties, Boolean> {
        val properties = Properties()
        val propertiesFile = rootProject.file(fileName)
        if (propertiesFile.exists()) {
            properties.load(FileInputStream(propertiesFile))
        }

        val hasRequiredProperties = propertiesFile.exists() &&
            properties["keyAlias"] != null &&
            properties["keyPassword"] != null &&
            properties["storeFile"] != null &&
            properties["storePassword"] != null
        return properties to hasRequiredProperties
    }

    val (globalKeystoreProperties, hasGlobalKeystore) =
        loadKeystoreProperties("key-global.properties")
    val (cnKeystoreProperties, hasCnKeystore) =
        loadKeystoreProperties("key-cn.properties")
    val (earlyKeystoreProperties, hasEarlyKeystore) =
        loadKeystoreProperties("key-early.properties")

    namespace = "com.colorlab.color"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "28.2.13676358"

    compileOptions {
        // Required by flutter_local_notifications to schedule reminders.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.colorlab.color"
        minSdk = 26  // Required by health plugin 13.2.1
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasGlobalKeystore) {
            create("globalRelease") {
                keyAlias = globalKeystoreProperties["keyAlias"] as String
                keyPassword = globalKeystoreProperties["keyPassword"] as String
                storeFile = file(globalKeystoreProperties["storeFile"] as String)
                storePassword = globalKeystoreProperties["storePassword"] as String
            }
        }
        if (hasCnKeystore) {
            create("cnRelease") {
                keyAlias = cnKeystoreProperties["keyAlias"] as String
                keyPassword = cnKeystoreProperties["keyPassword"] as String
                storeFile = file(cnKeystoreProperties["storeFile"] as String)
                storePassword = cnKeystoreProperties["storePassword"] as String
            }
        }
        if (hasEarlyKeystore) {
            create("earlyRelease") {
                keyAlias = earlyKeystoreProperties["keyAlias"] as String
                keyPassword = earlyKeystoreProperties["keyPassword"] as String
                storeFile = file(earlyKeystoreProperties["storeFile"] as String)
                storePassword = earlyKeystoreProperties["storePassword"] as String
            }
        }
    }

    val globalApplicationId = "com.colorlab.color"
    val cnApplicationId = "com.colorlab.color.cn"
    val globalEarlyApplicationId = "com.colorlab.color.early"
    val cnEarlyApplicationId = "com.colorlab.color.cn.early"
    val globalDevApplicationId = "com.colorlab.color.dev"
    val cnDevApplicationId = "com.colorlab.color.cn.dev"

    // Static shortcut targetPackage must be a literal in each flavor overlay.
    // Android persists @string references as resource IDs in ShortcutInfo intents.
    flavorDimensions += "market"
    productFlavors {
        create("global") {
            dimension = "market"
            applicationId = globalApplicationId
            manifestPlaceholders["appLabel"] = "C.O.L.O.R."
            if (hasGlobalKeystore) {
                signingConfig = signingConfigs.getByName("globalRelease")
            }
        }
        create("cn") {
            dimension = "market"
            applicationId = cnApplicationId
            manifestPlaceholders["appLabel"] = "C.O.L.O.R."
            if (hasCnKeystore) {
                signingConfig = signingConfigs.getByName("cnRelease")
            }
        }
        create("globalEarly") {
            dimension = "market"
            applicationId = globalEarlyApplicationId
            manifestPlaceholders["appLabel"] = "C.O.L.O.R. Early"
            if (hasEarlyKeystore) {
                signingConfig = signingConfigs.getByName("earlyRelease")
            }
        }
        create("cnEarly") {
            dimension = "market"
            applicationId = cnEarlyApplicationId
            manifestPlaceholders["appLabel"] = "C.O.L.O.R. Early CN"
            if (hasEarlyKeystore) {
                signingConfig = signingConfigs.getByName("earlyRelease")
            }
        }
        create("globalDev") {
            dimension = "market"
            applicationId = globalDevApplicationId
            manifestPlaceholders["appLabel"] = "C.O.L.O.R. Dev"
        }
        create("cnDev") {
            dimension = "market"
            applicationId = cnDevApplicationId
            manifestPlaceholders["appLabel"] = "C.O.L.O.R. Dev CN"
        }
    }

    buildTypes {
        debug {
            signingConfig = signingConfigs.getByName("debug")
        }
        release {
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }

    applicationVariants.all {
        val variant = this
        outputs.all {
            val output = this as com.android.build.gradle.internal.api.BaseVariantOutputImpl
            output.outputFileName = "color_${variant.flavorName}_${variant.versionName}_${variant.versionCode}.apk"
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    implementation("androidx.core:core-ktx:1.13.1")
    implementation("androidx.work:work-runtime:2.10.2")
    implementation("com.google.mlkit:text-recognition-chinese:16.0.1")
}

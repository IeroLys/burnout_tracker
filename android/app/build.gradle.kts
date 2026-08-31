plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.ierolys.burnout_tracker"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // В Kotlin DSL используется "is" перед булевыми свойствами
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.ierolys.burnout_tracker"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        resValue("string", "app_name", "InBalance")
    }
        buildTypes {
        release {
            // Твоя конфигурация подписи (может быть debug или release)
            signingConfig = signingConfigs.getByName("debug") 
            
            // Включаем минификацию и обфускацию
            isMinifyEnabled = true
            isShrinkResources = true
            
            // ✅ ДОБАВЬ ЭТУ СТРОКУ:
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }

}

flutter {
    source = "../.."
}

dependencies {
    // В Kotlin DSL обязательно используются круглые скобки ()
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
    
    // Строку с kotlin-stdlib-jdk7 лучше убрать или заменить на современную, 
    // так как Flutter-плагин уже управляет зависимостями Kotlin.
    // Если очень хочется оставить, то так:
    // implementation("org.jetbrains.kotlin:kotlin-stdlib:$kotlin_version")
}
plugins {
    id("com.android.application")
    // ✅ Firebase Google Services Plugin Apply
    id("com.google.gms.google-services")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.gpay_clone"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.gpay_clone"
        
        // ⚠️ Firebase માટે minSdk 21 અથવા તેથી વધુ હોવું જોઈએ
        minSdk = 21 
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Firebase માટે જરૂરી ડિપેન્ડન્સી અહીં આપોઆપ FlutterFire સંભાળી લેશે
    // પણ જો મેન્યુઅલી કંઈ ઉમેરવું હોય તો અહીં ઉમેરી શકાય
}
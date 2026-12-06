plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.rumbo"
    // 37: lo exigen flutter_local_notifications y androidx.core 1.19.
    // Solo define con qué APIs se compila; no cambia en qué teléfonos se
    // instala (eso es minSdk).
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // Lo exige flutter_local_notifications (notificaciones programadas).
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // Identificador de la app en Android y en Google (inicio de sesión
        // con Google). Cambiarlo obliga a desinstalar la versión anterior.
        applicationId = "com.recuerdamas.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Firma fija de la app. Google identifica la app por esta firma (inicio
    // de sesión con Google) y Android solo deja instalar una versión nueva
    // encima de la anterior si la firma es la misma. Los datos vienen de
    // variables de entorno (secretos de GitHub en la compilación); si no
    // están, se firma con la clave de depuración para poder probar en local.
    val claveRuta = System.getenv("RM_KEYSTORE_PATH")
    signingConfigs {
        if (claveRuta != null) {
            create("recuerdamas") {
                storeFile = file(claveRuta)
                storePassword = System.getenv("RM_KEYSTORE_PASSWORD")
                keyAlias = System.getenv("RM_KEY_ALIAS")
                keyPassword = System.getenv("RM_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (claveRuta != null) {
                signingConfigs.getByName("recuerdamas")
            } else {
                signingConfigs.getByName("debug")
            }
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

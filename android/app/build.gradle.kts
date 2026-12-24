import java.util.Properties
import java.security.KeyStore
import java.security.MessageDigest

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// C-1 (firetest 2026-11-06): release used to sign with the public Android debug key - any leaked APK
// copy could sign legitimate fleet updates. The release key is the PDV release keystore (ceremony
// 2026-11-07). Gradle enforces the pinned certificate itself: pointing the config at the debug
// keystore (or any other) FAILS configuration, and WITHOUT keystore.properties the release variant
// is disabled outright - an unsigned release APK cannot be produced by plain gradle/flutter at all.
// The one other thing that enables it is the Play upload key (IBIRAPAY_UPLOAD_KEYSTORE, tool/build-aab.sh).
val pdvReleaseCertPin = "73ce99c9b2b9ad02c1fa511eab2b4cdfdafe1a372759a13ccd8933cb847287f8"
val keystorePropertiesFile = rootProject.file("keystore.properties")

// A chave de upload do Play: só o tool/build-aab.sh exporta estas variáveis. A chave nunca entra no repo.
val uploadStore = System.getenv("IBIRAPAY_UPLOAD_KEYSTORE")

androidComponents {
    beforeVariants(selector().withName("release")) { builder ->
        builder.enable = keystorePropertiesFile.exists() || uploadStore != null
    }
}

android {
    namespace = "com.ibirapay.ibirapay_pdv"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    // the built-in thermal printer is the vendor's IPosPrinterService (src/main/aidl)
    buildFeatures {
        aidl = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.ibirapay.ibirapay_pdv"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // versionCode comes from --build-number (tool/build-apk.sh). With --split-per-abi Flutter adds ABI_CODE * 1000
        // (armeabi-v7a 1, arm64-v8a 2): +187 ships as 1187 and 2187. We WANT that and do NOT pass
        // `-P force-version-code-ignoring-abi=true`: the codes stay distinct per ABI (an arm64 phone that could run both
        // files prefers the higher, 64-bit one; the two files can never be mistaken for each other in the update
        // manifest or on a device) and every split code is above the old universal ones (< 1000), so installs go
        // forward. It is permanent: Android never installs a lower versionCode over a higher one. See the header of
        // tool/build-apk.sh (also: build must stay < 1000).
        //
        // The M3 till fleet is armv7 and 64-bit handhelds need arm64; the Breez native library exists for these two
        // only. In a split build the ABI list comes from `--target-platform` (Flutter registers the splits); setting
        // ndk.abiFilters as well makes AGP fail with "Conflicting configuration ... abiFilters cannot be present when
        // splits abi filters are set". So the filter applies to non-split builds only.
        if (!project.hasProperty("split-per-abi")) {
            ndk {
                abiFilters += listOf("armeabi-v7a", "arm64-v8a")
            }
        }
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // independe do keystore.properties: gerar o bundle não exige a chave de release
    if (uploadStore != null) {
        signingConfigs {
            create("upload") {
                val uploadPass = System.getenv("IBIRAPAY_UPLOAD_PASS")
                    ?: error("IBIRAPAY_UPLOAD_KEYSTORE definido sem IBIRAPAY_UPLOAD_PASS")
                storeFile = file(uploadStore)
                storePassword = uploadPass
                keyAlias = "upload"
                keyPassword = uploadPass
                enableV2Signing = true
            }
        }
    }

    if (keystorePropertiesFile.exists()) {
        val keystoreProperties = Properties().apply {
            keystorePropertiesFile.inputStream().use { load(it) }
        }
        val storeFileProp = keystoreProperties.getProperty("pdv.store.file")
            ?: error("keystore.properties: pdv.store.file missing")
        val storePassProp = keystoreProperties.getProperty("pdv.store.password")
            ?: error("keystore.properties: pdv.store.password missing")
        val aliasProp = keystoreProperties.getProperty("pdv.key.alias")
            ?: error("keystore.properties: pdv.key.alias missing")

        signingConfigs {
            create("release") {
                storeFile = rootProject.file(storeFileProp)
                storePassword = storePassProp
                keyAlias = aliasProp
                keyPassword = keystoreProperties.getProperty("pdv.key.password")
                    ?: error("keystore.properties: pdv.key.password missing")
                enableV2Signing = true
            }
        }

        val pinCheckStore = KeyStore.getInstance("PKCS12")
        rootProject.file(storeFileProp).inputStream().use { pinCheckStore.load(it, storePassProp.toCharArray()) }
        val pinCert = pinCheckStore.getCertificate(aliasProp)
            ?: error("keystore: alias '$aliasProp' not found")
        val pinSha = MessageDigest.getInstance("SHA-256")
            .digest(pinCert.encoded)
            .joinToString("") { "%02x".format(it) }
        if (pinSha != pdvReleaseCertPin) {
            error("release keystore cert sha256 $pinSha != pinned $pdvReleaseCertPin - refusing to configure signing")
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("upload") ?: signingConfigs.findByName("release")
        }
    }
}

// A chave de upload assina SÓ o bundle do Play; APK de release sai do tool/build-apk.sh, com a chave do F-Droid. Com a
// chave de upload no ambiente, este módulo só aceita que se peça `bundleRelease` (o único task que o
// `flutter build appbundle` pede): qualquer outro nome derruba o build na configuração. É uma allow-list de nomes, e não
// um padrão dos tasks que geram APK, para falhar fechado: o AGP gera APK também a partir do bundle
// (packageReleaseUniversalApk, extractApksForRelease) e pode ganhar tasks novos.
if (uploadStore != null) {
    val onlyBundle = gradle.startParameter.taskNames.all { it.removePrefix(":app:").removePrefix("app:") == "bundleRelease" }
    if (!onlyBundle) {
        throw GradleException(
            "Com a chave de upload do Play no ambiente (IBIRAPAY_UPLOAD_KEYSTORE), este módulo só builda o bundle do Play: " +
                "use tool/build-aab.sh ou rode só o task bundleRelease. APK sai do tool/build-apk.sh, sem essa variável.",
        )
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

# Setup, release build and developer tools

Run the commands in PowerShell from the project folder.

## 1. Packages

Windows needs Developer Mode on to build with plugins. Open the setting with
`start ms-settings:developers` and switch it on.

    flutter pub add shared_preferences package_info_plus

## 2. App icon and splash screen

Put the three images in `assets/icon/` and the two `.yaml` files in the project
root. Generate the icon, then the splash screen. Remove
`flutter_launcher_icons` and `flutter_native_splash` from the project first if
they are listed in `pubspec.yaml`: old versions of them hold each other back.

    flutter pub global activate flutter_launcher_icons
    flutter pub global run flutter_launcher_icons
    flutter pub add dev:flutter_native_splash:^2.4.8
    dart run flutter_native_splash:create
    flutter pub remove flutter_native_splash

The generated files stay in `android/` after the package is removed. The splash
tool cannot be installed globally, because it needs the Flutter SDK.

## 3. Keystore (once)

    & "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkeypair -v -keystore "$env:USERPROFILE\upload-keystore.jks" -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias upload

Create `android/key.properties` with your own passwords:

    storePassword=YOUR_STORE_PASSWORD
    keyPassword=YOUR_KEY_PASSWORD
    keyAlias=upload
    storeFile=C:/Users/MSI/upload-keystore.jks

Keep both files private and backed up. Never commit or share them (the default
`android/.gitignore` already lists them).

## 4. Signing: three edits in `android/app/build.gradle.kts`

At the very top of the file:

```kotlin
import java.util.Properties
```

Between the `plugins { ... }` block and `android {`:

```kotlin
val keystoreFile = rootProject.file("key.properties")
val keystore = Properties()
if (keystoreFile.exists()) keystoreFile.inputStream().use { keystore.load(it) }
```

Inside `android { ... }`, replace the whole `buildTypes { ... }` block with:

```kotlin
    signingConfigs {
        create("release") {
            keyAlias = keystore.getProperty("keyAlias")
            keyPassword = keystore.getProperty("keyPassword")
            storeFile = keystore.getProperty("storeFile")?.let { file(it) }
            storePassword = keystore.getProperty("storePassword")
        }
    }

    buildTypes {
        release {
            // Without key.properties the build is signed with the debug key.
            signingConfig = signingConfigs.getByName(
                if (keystoreFile.exists()) "release" else "debug"
            )
        }
    }
```

## 5. App Bundle (AAB)

    flutter build appbundle

Result: `build/app/outputs/bundle/release/app-release.aab`.

- Raise `version:` in `pubspec.yaml` before each new release (`name+code`).
- The mock server address is fixed at build time: add
  `--dart-define=API_URL=http://<computer IP>:8080` if needed.
- Google Play refuses `com.example...` application IDs. Change the ID before
  publishing there.

## 6. Developer tools

| Tool        | How to show it |
|-------------|----------------|
| Inspector   | Command palette > "Flutter: Open DevTools" > Widget Inspector |
| Performance | `flutter run --profile`, then DevTools > Performance |
| Network     | DevTools > Network: the API and weather requests |
| Hot Reload  | Save a file, or `r` in the `flutter run` terminal |
| Hot Restart | Ctrl+Shift+F5 in VS Code, or `R` in the terminal |
| Logs        | Debug Console: the `[API]` lines |

Changes to Kotlin, the manifest, Gradle or packages need a full stop and run.
For profile mode from a terminal, start the mock server and
`adb reverse tcp:8080 tcp:8080` first, and pass
`--dart-define=API_URL=http://127.0.0.1:8080`.
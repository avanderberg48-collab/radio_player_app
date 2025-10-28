# Radio Player & Recorder - Build Instructions

## Overview
This is a complete Flutter application for Android that provides radio streaming and audio recording capabilities. The app is compatible with Android 12 through Android 15 (API levels 31-35).

## Features
- **Internet Radio Streaming**: Play radio stations from HTTP/HTTPS URLs
- **Audio Recording**: Record audio using device microphone in AAC format
- **Station Management**: Add, delete, and persist custom radio stations
- **Modern UI**: Material Design 3 with gradient interface
- **Permissions**: Proper handling for Android 12+ permissions

## Prerequisites

### Required Software
1. **Flutter SDK** (3.35.7 or later)
   - Download from: https://flutter.dev/docs/get-started/install
   
2. **Android Studio** (Latest version recommended)
   - Download from: https://developer.android.com/studio
   
3. **Java Development Kit (JDK) 17**
   - Included with Android Studio or download separately

### Android SDK Requirements
- **Minimum SDK**: API 24 (Android 7.0)
- **Target SDK**: API 36 (Android 15)
- **Compile SDK**: API 36

## Build Instructions

### Method 1: Using Flutter Command Line

1. **Install Flutter SDK**
   ```bash
   # Download and extract Flutter
   git clone https://github.com/flutter/flutter.git -b stable
   export PATH="$PATH:`pwd`/flutter/bin"
   ```

2. **Verify Flutter Installation**
   ```bash
   flutter doctor
   ```
   Ensure Android toolchain is properly configured.

3. **Navigate to Project Directory**
   ```bash
   cd radio_player_app
   ```

4. **Get Dependencies**
   ```bash
   flutter pub get
   ```

5. **Build APK**
   
   **Option A: Build for all architectures (larger file)**
   ```bash
   flutter build apk --release
   ```
   Output: `build/app/outputs/flutter-apk/app-release.apk` (~50-60 MB)

   **Option B: Build split APKs (smaller files)**
   ```bash
   flutter build apk --release --split-per-abi
   ```
   Outputs:
   - `app-armeabi-v7a-release.apk` (~20 MB) - For older 32-bit devices
   - `app-arm64-v8a-release.apk` (~22 MB) - For modern 64-bit devices (recommended)
   - `app-x86_64-release.apk` (~23 MB) - For emulators and x86 devices

   **Recommended**: Use `app-arm64-v8a-release.apk` for most modern Android devices.

### Method 2: Using Android Studio

1. **Open Project**
   - Launch Android Studio
   - Select "Open an Existing Project"
   - Navigate to `radio_player_app` folder

2. **Sync Dependencies**
   - Android Studio will automatically detect Flutter project
   - Wait for Gradle sync and dependency download to complete

3. **Build APK**
   - Go to `Build` → `Flutter` → `Build APK`
   - Or use terminal in Android Studio:
     ```bash
     flutter build apk --release
     ```

4. **Locate APK**
   - APK will be in `build/app/outputs/flutter-apk/`

## Installation on Device

### Via ADB (Android Debug Bridge)
```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

### Via File Transfer
1. Copy APK file to your Android device
2. Open file manager on device
3. Tap the APK file
4. Allow installation from unknown sources if prompted
5. Follow installation prompts

## Permissions

The app requires the following permissions (automatically requested at runtime):

- **INTERNET**: For streaming radio stations
- **RECORD_AUDIO**: For audio recording functionality
- **WRITE_EXTERNAL_STORAGE** (Android 12 and below): For saving recordings
- **READ_EXTERNAL_STORAGE** (Android 12 and below): For accessing recordings
- **POST_NOTIFICATIONS** (Android 13+): For playback notifications
- **FOREGROUND_SERVICE**: For background audio playback
- **WAKE_LOCK**: To keep device awake during playback

## Dependencies

The app uses the following Flutter packages:

```yaml
dependencies:
  just_audio: ^0.9.36          # Audio playback
  record: ^5.1.0               # Audio recording
  shared_preferences: ^2.2.2   # Local data storage
  permission_handler: ^11.1.0  # Runtime permissions
  path_provider: ^2.1.1        # File system access
```

## Troubleshooting

### Build Fails with Memory Error
If Gradle runs out of memory during build:

1. Edit `android/gradle.properties`
2. Adjust memory settings:
   ```properties
   org.gradle.jvmargs=-Xmx4G -XX:MaxMetaspaceSize=1G
   ```

### License Errors
If you see Android SDK license errors:
```bash
flutter doctor --android-licenses
```
Accept all licenses when prompted.

### Dependency Conflicts
If you encounter dependency version conflicts:
```bash
flutter pub upgrade
flutter clean
flutter pub get
```

### Build Cache Issues
Clear Flutter build cache:
```bash
flutter clean
cd android
./gradlew clean
cd ..
flutter build apk --release
```

## Android Version Compatibility

| Android Version | API Level | Supported |
|----------------|-----------|-----------|
| Android 7.0    | 24        | ✅ Minimum |
| Android 8.0-8.1| 26-27     | ✅ Yes     |
| Android 9      | 28        | ✅ Yes     |
| Android 10     | 29        | ✅ Yes     |
| Android 11     | 30        | ✅ Yes     |
| Android 12     | 31        | ✅ Yes     |
| Android 12L    | 32        | ✅ Yes     |
| Android 13     | 33        | ✅ Yes     |
| Android 14     | 34        | ✅ Yes     |
| Android 15     | 35-36     | ✅ Yes     |

## App Configuration

### Change App Name
Edit `android/app/src/main/AndroidManifest.xml`:
```xml
<application android:label="Your App Name">
```

### Change Package Name
1. Edit `android/app/build.gradle.kts`:
   ```kotlin
   applicationId = "com.yourcompany.yourapp"
   ```
2. Rename package directories in `android/app/src/main/kotlin/`

### Change App Icon
Replace files in:
- `android/app/src/main/res/mipmap-*/ic_launcher.png`

## Default Radio Stations

The app comes with two default stations:
1. **BBC Radio 1**: `http://stream.live.vc.bbcmedia.co.uk/bbc_radio_one`
2. **NPR**: `https://npr-ice.streamguys1.com/live.mp3`

Users can add custom stations through the app interface.

## Recording Format

Audio recordings are saved in:
- **Format**: M4A (AAC-LC)
- **Bitrate**: 128 kbps
- **Sample Rate**: 44.1 kHz
- **Location**: App's documents directory

## Support

For Flutter-related issues:
- Flutter Documentation: https://flutter.dev/docs
- Flutter GitHub: https://github.com/flutter/flutter

For Android-specific issues:
- Android Developer Guide: https://developer.android.com/guide

## License

This project code is provided as-is for educational and development purposes.

## Version Information

- **App Version**: 1.0.0+1
- **Flutter Version**: 3.35.7
- **Dart SDK**: ^3.9.2
- **Minimum Android SDK**: 24
- **Target Android SDK**: 36


# Quick Start Guide - Radio Player App

## Fastest Way to Build the APK

### Prerequisites
- Flutter SDK installed
- Android SDK installed
- Java 17 or later

### Steps

1. **Extract the project**
   ```bash
   tar -xzf radio_player_app.tar.gz
   cd radio_player_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Build the APK**
   ```bash
   flutter build apk --release --target-platform android-arm64
   ```

4. **Find your APK**
   ```
   build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
   ```

### Install on Your Phone

**Method 1: USB Cable**
```bash
adb install build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
```

**Method 2: Direct Transfer**
1. Copy the APK file to your phone
2. Open it with file manager
3. Tap "Install"
4. Grant permissions when the app runs

## Troubleshooting

**Problem**: `flutter: command not found`
- **Solution**: Add Flutter to PATH or use full path to flutter binary

**Problem**: Android SDK not found
- **Solution**: Run `flutter doctor` and follow instructions

**Problem**: Build fails with memory error
- **Solution**: Close other applications and try again, or increase Gradle memory in `android/gradle.properties`

**Problem**: App won't install on phone
- **Solution**: Enable "Install from Unknown Sources" in phone settings

## What This App Does

✅ Stream internet radio stations  
✅ Record audio from microphone  
✅ Add/remove custom radio stations  
✅ Save recordings to device storage  
✅ Modern Material Design interface  

## Supported Devices

- Android 7.0 and newer
- Both 32-bit and 64-bit devices
- Phones and tablets

## First Time Using the App

1. **Grant Permissions**: The app will ask for microphone, storage, and notification permissions
2. **Select a Station**: Tap on "BBC Radio 1" or "NPR" from the list
3. **Play**: Press the Play button to start streaming
4. **Record**: Press the Record button to record audio
5. **Add Stations**: Tap the + button to add your own radio stations

## Adding Custom Radio Stations

1. Find a radio station streaming URL (must be HTTP or HTTPS)
2. Tap the + (plus) button
3. Enter station name and URL
4. Tap "Add"

Example URLs:
- `https://stream.example.com/radio.mp3`
- `http://icecast.server.com:8000/stream`

## Need More Help?

See `BUILD_INSTRUCTIONS.md` for detailed information.


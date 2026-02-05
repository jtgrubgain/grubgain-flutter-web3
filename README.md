# GrubGain App

A Flutter-based mobile application for restaurant discovery and bill payment.

## Table of Contents

- [Prerequisites](#prerequisites)
- [System Requirements](#system-requirements)
- [Installation](#installation)
- [Configuration](#configuration)
- [Running the Project](#running-the-project)
- [Building for Production](#building-for-production)
- [Troubleshooting](#troubleshooting)

## Prerequisites

Before you begin, ensure you have the following installed on your system:

1. **Flutter SDK** (version 3.9.0 or higher)
   - Download from: https://docs.flutter.dev/get-started/install
   - Verify installation: `flutter doctor`

2. **Dart SDK** (comes with Flutter)

3. **Android Studio** (for Android development)
   - Download from: https://developer.android.com/studio
   - Install Android SDK, Android SDK Platform-Tools, and Android Emulator

4. **Xcode** (for iOS development - macOS only)
   - Download from: App Store
   - Install Xcode Command Line Tools: `xcode-select --install`

5. **Git** (for version control)

6. **Firebase Account** (for Firebase services)
   - Create account at: https://firebase.google.com/

## System Requirements

### macOS (for iOS development)
- macOS 10.15 (Catalina) or later
- Xcode 12.0 or later
- CocoaPods: `sudo gem install cocoapods`

### Windows/Linux (Android only)
- Windows 10 or later / Linux (Ubuntu 18.04 or later)
- Android Studio

### Android
- Android SDK (API level 21 or higher)
- Android Emulator or physical device

### iOS (macOS only)
- iOS 12.0 or later
- iOS Simulator or physical device

## Installation

### 1. Clone the Repository

```bash
git clone <repository-url>
cd grubgain_app
```

### 2. Install Flutter Dependencies

```bash
flutter pub get
```

### 3. Install iOS Dependencies (macOS only)

```bash
cd ios
pod install
cd ..
```

### 4. Verify Flutter Setup

```bash
flutter doctor
```

Ensure all required components show a checkmark (✓). Fix any issues reported.

## Configuration

### Firebase Configuration

1. **Create a Firebase Project**
   - Go to [Firebase Console](https://console.firebase.google.com/)
   - Create a new project or use an existing one

2. **Android Configuration**
   - Download `google-services.json` from Firebase Console
   - Place it in: `android/app/google-services.json`
   - The file should already be present in the project

3. **iOS Configuration**
   - Download `GoogleService-Info.plist` from Firebase Console
   - Place it in: `ios/Runner/GoogleService-Info.plist`
   - The file should already be present in the project

4. **Generate Firebase Options**
   - If needed, run: `flutterfire configure`
   - This updates `lib/firebase_options.dart`

### Google Maps API Key

The project uses Google Maps API. The API key is configured in `lib/utils/app_constants.dart`.

**Note:** For production, consider using environment variables or a secure configuration file instead of hardcoding the API key.

### Android Configuration

1. **Local Properties**
   - The `android/local.properties` file contains SDK paths
   - Update it if your Android SDK is in a different location:
     ```
     sdk.dir=/path/to/your/android/sdk
     flutter.sdk=/path/to/your/flutter/sdk
     ```

2. **Signing Configuration (for Release Builds)**
   - Create `android/key.properties` file (if not exists):
     ```properties
     storePassword=your_store_password
     keyPassword=your_key_password
     keyAlias=your_key_alias
     storeFile=path/to/your/keystore.jks
     ```
   - **Important:** Never commit this file to version control!

### iOS Configuration (macOS only)

1. **Bundle Identifier**
   - Open `ios/Runner.xcworkspace` in Xcode
   - Update Bundle Identifier if needed

2. **Signing & Capabilities**
   - In Xcode, select the Runner target
   - Go to "Signing & Capabilities"
   - Select your development team
   - Enable required capabilities (Maps, Location Services, etc.)

3. **Info.plist**
   - Location permissions are configured in `ios/Runner/Info.plist`
   - Ensure `NSLocationWhenInUseUsageDescription` is set

## Running the Project

### Run on Android

1. **Start an Android Emulator** or connect a physical device:
   ```bash
   # List available devices
   flutter devices
   
   # Start emulator from Android Studio or command line
   ```

2. **Run the app:**
   ```bash
   flutter run
   ```

   Or specify a device:
   ```bash
   flutter run -d <device-id>
   ```

### Run on iOS (macOS only)

1. **Start an iOS Simulator** or connect a physical device:
   ```bash
   # List available devices
   flutter devices
   
   # Open Simulator
   open -a Simulator
   ```

2. **Run the app:**
   ```bash
   flutter run
   ```

   Or specify a device:
   ```bash
   flutter run -d <device-id>
   ```

### Run in Debug Mode

```bash
flutter run --debug
```

### Run in Release Mode

```bash
flutter run --release
```

### Hot Reload and Hot Restart

- **Hot Reload:** Press `r` in the terminal (preserves app state)
- **Hot Restart:** Press `R` in the terminal (resets app state)
- **Quit:** Press `q` in the terminal

## Building for Production

### Android APK

```bash
flutter build apk --release
```

The APK will be generated at: `build/app/outputs/flutter-apk/app-release.apk`

### Android App Bundle (for Play Store)

```bash
flutter build appbundle --release
```

The AAB will be generated at: `build/app/outputs/bundle/release/app-release.aab`

### iOS (macOS only)

1. **Build for iOS:**
   ```bash
   flutter build ios --release
   ```

2. **Open in Xcode:**
   ```bash
   open ios/Runner.xcworkspace
   ```

3. **Archive and Upload:**
   - In Xcode: Product → Archive
   - Follow the App Store Connect workflow

## Project Structure

```
grubgain_app/
├── android/          # Android-specific files
├── ios/              # iOS-specific files
├── lib/              # Main application code
│   ├── datasource/   # Data sources and API clients
│   ├── helper/       # Helper utilities
│   ├── models/       # Data models
│   ├── provider/     # State management (Provider)
│   ├── ui/           # UI screens and widgets
│   └── utils/        # Constants and utilities
├── assets/           # Images, fonts, and other assets
└── pubspec.yaml      # Flutter dependencies
```

## Key Dependencies

- **firebase_core**: Firebase integration
- **google_maps_flutter**: Google Maps functionality
- **google_sign_in**: Google authentication
- **razorpay_flutter**: Payment processing
- **geolocator**: Location services
- **provider**: State management
- **dio**: HTTP client
- **shared_preferences**: Local storage

## Troubleshooting

### Flutter Doctor Issues

```bash
flutter doctor -v
```

Common fixes:
- **Android licenses:** `flutter doctor --android-licenses`
- **CocoaPods (iOS):** `cd ios && pod install && cd ..`
- **Xcode:** Ensure Xcode Command Line Tools are installed

### Build Errors

1. **Clean build:**
   ```bash
   flutter clean
   flutter pub get
   ```

2. **iOS Pod Issues:**
   ```bash
   cd ios
   pod deintegrate
   pod install
   cd ..
   ```

3. **Android Gradle Issues:**
   ```bash
   cd android
   ./gradlew clean
   cd ..
   ```

### Firebase Issues

- Ensure `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) are correctly placed
- Verify Firebase project configuration matches your app's package name
- Check Firebase console for API enablement (Maps, Authentication, etc.)

### Google Maps Not Loading

- Verify Google Maps API key is valid
- Check API restrictions in Google Cloud Console
- Ensure Maps SDK is enabled for your project

### Location Services Not Working

- Check device permissions (Settings → Apps → GrubGain → Permissions)
- Verify location permissions in `Info.plist` (iOS) and `AndroidManifest.xml` (Android)
- Test on a physical device (emulators may have location limitations)

### Payment Issues (Razorpay)

- Verify Razorpay keys in `lib/utils/app_constants.dart`
- Check Razorpay dashboard for account status
- Ensure network connectivity

## Development Tips

1. **Use VS Code or Android Studio** with Flutter extensions for better development experience

2. **Enable Developer Options** on Android devices:
   - Settings → About Phone → Tap "Build Number" 7 times
   - Enable USB Debugging

3. **iOS Simulator Location:**
   - Features → Location → Custom Location (for testing)

4. **Check Logs:**
   ```bash
   flutter logs
   ```

## Additional Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Firebase Documentation](https://firebase.google.com/docs)
- [Google Maps Flutter Plugin](https://pub.dev/packages/google_maps_flutter)
- [Razorpay Flutter Plugin](https://pub.dev/packages/razorpay_flutter)

## Support

For issues or questions, please contact the development team or create an issue in the repository.

---

**Note:** This project requires active internet connection for API calls, Firebase services, and Google Maps functionality.

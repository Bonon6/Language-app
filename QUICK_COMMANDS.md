# ⚡ Quick Command Reference

## 🚀 Essential Commands (Copy & Paste)

### 1️⃣ First-Time Setup

```bash
# Navigate to project
cd "/Users/anhnguyen/Library/Mobile Documents/com~apple~CloudDocs/Language App/Language-app"

# Install dependencies
flutter pub get

# Configure Firebase (interactive)
dart pub global activate flutterfire_cli
export PATH="$PATH:$HOME/.pub-cache/bin"
flutterfire configure

# Generate code
flutter pub run build_runner build --delete-conflicting-outputs
```

---

### 2️⃣ Run on iOS

```bash
# Open simulator
open -a Simulator

# Run app
flutter run -d ios

# If CocoaPods error:
cd ios && pod install && cd ..
flutter run -d ios
```

---

### 3️⃣ Run on Android

```bash
# List emulators
flutter emulators

# Launch emulator
flutter emulators --launch <emulator_id>

# Run app
flutter run -d android

# If Gradle error:
cd android && ./gradlew clean && cd ..
flutter clean && flutter pub get
flutter run -d android
```

---

### 4️⃣ Fix Common Issues

```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs

# iOS: Reinstall pods
cd ios
rm Podfile.lock
rm -rf Pods
pod install --repo-update
cd ..

# Android: Get SHA-1 for Firebase
cd android
./gradlew signingReport
cd ..

# Check for issues
flutter doctor
```

---

### 5️⃣ Deploy Firebase

```bash
# Login
firebase login

# Deploy rules
firebase deploy --only firestore:rules,storage

# Deploy functions (after adding OpenAI key)
cd functions && npm install && cd ..
firebase functions:config:set openai.api_key="sk-your-key"
firebase deploy --only functions
```

---

### 6️⃣ Development Workflow

```bash
# Hot reload: press 'r' in terminal while app is running
# Hot restart: press 'R'
# Quit: press 'q'

# Run in release mode (faster)
flutter run --release

# Build for distribution
flutter build ios --release
flutter build appbundle --release
```

---

## 📋 Pre-Flight Checklist

Before running for the first time:

- [ ] Flutter SDK installed and in PATH (`flutter --version`)
- [ ] Xcode installed (for iOS)
- [ ] Android Studio installed (for Android)
- [ ] Firebase project created
- [ ] `flutterfire configure` completed
- [ ] `flutter pub get` completed
- [ ] Code generation completed (`build_runner`)
- [ ] Simulator/emulator running

---

## ⚡ Fastest Path to Running App

```bash
# 1. Install dependencies
flutter pub get

# 2. Configure Firebase
flutterfire configure
# (Follow prompts to select/create Firebase project)

# 3. Generate code
flutter pub run build_runner build --delete-conflicting-outputs

# 4. Run!
open -a Simulator
flutter run -d ios
```

**Total time: ~5 minutes** ⏱️

---

## 🔥 Emergency Reset

If everything breaks:

```bash
# Nuclear option - start fresh
flutter clean
rm -rf ios/Pods ios/Podfile.lock
rm -rf android/.gradle android/build
flutter pub get
cd ios && pod install && cd ..
flutter pub run build_runner build --delete-conflicting-outputs
flutter run
```

---

## 📱 Device Selection

```bash
# List all devices
flutter devices

# Run on specific device
flutter run -d <device_id>

# Run on all devices
flutter run -d all

# Run on Chrome (web)
flutter run -d chrome
```

---

## 🧪 Testing Commands

```bash
# Run all tests
flutter test

# Run specific test
flutter test test/widget_test.dart

# Run with coverage
flutter test --coverage

# Integration tests
flutter test integration_test/
```

---

## 📦 Build Commands

```bash
# iOS
flutter build ios --release
flutter build ipa

# Android
flutter build apk --release
flutter build appbundle --release

# Check build size
flutter build appbundle --analyze-size
```

---

## 🛠️ Useful Development Commands

```bash
# Check for updates
flutter upgrade

# See what's outdated
flutter pub outdated

# Update dependencies
flutter pub upgrade

# Analyze code
flutter analyze

# Format code
dart format lib/

# Watch mode for code generation
flutter pub run build_runner watch
```

---

## 🔍 Debugging Commands

```bash
# Enable verbose logging
flutter run -v

# Profile mode
flutter run --profile

# Observatory (performance)
flutter run --observatory-port=8888

# DevTools
flutter pub global activate devtools
flutter pub global run devtools
```

---

## 📊 Firebase Commands

```bash
# Login
firebase login

# Select project
firebase use <project_id>

# View functions logs
firebase functions:log

# Local emulators
firebase emulators:start

# Deploy everything
firebase deploy

# Deploy specific services
firebase deploy --only functions
firebase deploy --only firestore:rules
firebase deploy --only storage
```

---

## ⚠️ If Flutter Command Not Found

```bash
# Check current shell
echo $SHELL

# For zsh (default on macOS)
echo 'export PATH="$PATH:/path/to/flutter/bin"' >> ~/.zshrc
source ~/.zshrc

# For bash
echo 'export PATH="$PATH:/path/to/flutter/bin"' >> ~/.bash_profile
source ~/.bash_profile

# Verify
which flutter
flutter --version
```

---

## 📞 Quick Troubleshooting

| Problem | Solution |
|---------|----------|
| Flutter not found | Add Flutter to PATH (see above) |
| Firebase error | Run `flutterfire configure` |
| Build fails | Run `flutter clean && flutter pub get` |
| .freezed.dart errors | Run `build_runner build` |
| Google Sign-In fails | Add SHA-1 (Android) or check bundle ID (iOS) |
| CocoaPods error | `cd ios && pod install` |
| Gradle error | `cd android && ./gradlew clean` |

---

## 🎯 Success Indicators

✅ App builds without errors
✅ Sign-in screen appears
✅ Google Sign-In works
✅ Home screen shows 4 cards
✅ Navigation works between screens
✅ No red error screens

---

**Ready? Run this now:**

```bash
cd "/Users/anhnguyen/Library/Mobile Documents/com~apple~CloudDocs/Language App/Language-app"
flutter pub get
flutterfire configure
flutter pub run build_runner build --delete-conflicting-outputs
open -a Simulator
flutter run -d ios
```

**That's it! 🚀**

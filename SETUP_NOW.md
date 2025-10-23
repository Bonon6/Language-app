# 🚀 Setup & Run Instructions

## ⚠️ Prerequisites

Before starting, ensure you have:

1. **Flutter SDK installed** (3.2.0 or later)
   - Install from: https://docs.flutter.dev/get-started/install
   - Add Flutter to your PATH

2. **Xcode installed** (for iOS development)
   - Install from Mac App Store
   - Run: `sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer`

3. **Android Studio installed** (for Android development)
   - Install from: https://developer.android.com/studio
   - Install Android SDK and emulator

4. **Firebase CLI** (optional, for functions deployment)
   ```bash
   npm install -g firebase-tools
   ```

## 📱 Step-by-Step Setup

### Step 1: Verify Flutter Installation

```bash
# Check Flutter is in PATH
flutter --version

# Check for any issues
flutter doctor
```

**Expected output**: Flutter version 3.x.x or later

If Flutter is not found, add it to your PATH:
```bash
# Add to ~/.zshrc or ~/.bash_profile
export PATH="$PATH:/path/to/flutter/bin"
source ~/.zshrc
```

---

### Step 2: Navigate to Project Directory

```bash
cd "/Users/anhnguyen/Library/Mobile Documents/com~apple~CloudDocs/Language App/Language-app"
```

---

### Step 3: Install Flutter Dependencies

```bash
flutter pub get
```

This will download all required packages from pubspec.yaml.

**Expected output**: "Got dependencies!" message

---

### Step 4: Configure Firebase

#### Option A: Use FlutterFire CLI (Recommended)

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Make sure it's in your PATH
export PATH="$PATH:$HOME/.pub-cache/bin"

# Configure Firebase (interactive)
flutterfire configure
```

**What this does:**
1. Prompts you to login to Firebase
2. Lists your Firebase projects (or creates a new one)
3. Registers iOS and Android apps
4. Generates `lib/firebase_options.dart` with your credentials
5. Downloads `GoogleService-Info.plist` (iOS) and `google-services.json` (Android)

**Important:** Select or create a Firebase project when prompted!

#### Option B: Manual Configuration (if FlutterFire CLI fails)

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project or select existing one
3. Add iOS app:
   - Bundle ID: `com.alphaschool.alphaSchoolLanguage`
   - Download `GoogleService-Info.plist`
   - Place in `ios/Runner/`
4. Add Android app:
   - Package name: `com.alphaschool.alpha_school_language`
   - Download `google-services.json`
   - Place in `android/app/`
5. Update `lib/firebase_options.dart` with your credentials

---

### Step 5: Enable Firebase Services

In [Firebase Console](https://console.firebase.google.com/):

1. **Authentication**
   - Click "Authentication" → "Get Started"
   - Enable "Google" provider
   - For iOS: Add iOS URL scheme (auto-configured by FlutterFire)
   - For Android: Add SHA-1 fingerprint:
     ```bash
     cd android
     ./gradlew signingReport
     # Copy SHA-1 and add to Firebase Console
     ```

2. **Firestore Database**
   - Click "Firestore Database" → "Create database"
   - Start in **test mode** (we'll deploy rules later)
   - Choose a region

3. **Storage**
   - Click "Storage" → "Get Started"
   - Start in test mode

---

### Step 6: Add OpenAI API Key (Optional - for AI features)

```bash
# Edit .env file
nano .env
```

Add your OpenAI API key:
```
OPENAI_API_KEY=sk-your-actual-api-key-here
```

Get API key from: https://platform.openai.com/api-keys

**Note:** The app will run without this, but AI features won't work.

---

### Step 7: Generate Code (Freezed models)

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

This generates:
- `.freezed.dart` files for immutable models
- `.g.dart` files for JSON serialization

**Expected**: 8-10 files generated

---

### Step 8: Run on iOS Simulator

```bash
# Open iOS Simulator
open -a Simulator

# Run the app
flutter run -d ios
```

**If you get errors:**

1. **CocoaPods error:**
   ```bash
   cd ios
   pod install
   cd ..
   flutter run -d ios
   ```

2. **Signing error:**
   - Open `ios/Runner.xcworkspace` in Xcode
   - Select Runner → Signing & Capabilities
   - Choose your development team
   - Close Xcode and run: `flutter run -d ios`

3. **GoogleService-Info.plist not found:**
   - Make sure you ran `flutterfire configure`
   - Or manually download from Firebase Console and place in `ios/Runner/`

---

### Step 9: Run on Android Emulator

```bash
# List available emulators
flutter emulators

# Launch an emulator (or use Android Studio)
flutter emulators --launch <emulator_id>

# Run the app
flutter run -d android
```

**If you get errors:**

1. **google-services.json not found:**
   - Make sure you ran `flutterfire configure`
   - Or manually download from Firebase Console and place in `android/app/`

2. **Gradle sync error:**
   ```bash
   cd android
   ./gradlew clean
   cd ..
   flutter clean
   flutter pub get
   flutter run -d android
   ```

3. **SDK version error:**
   - Update `android/app/build.gradle` if needed
   - Ensure `compileSdk 34` and `minSdk 21`

---

### Step 10: Deploy Firebase Rules (Optional)

```bash
# Login to Firebase
firebase login

# Initialize Firebase (if not done)
firebase init

# Deploy Firestore and Storage rules
firebase deploy --only firestore:rules,storage

# Deploy Cloud Functions (requires OpenAI API key)
cd functions
npm install
cd ..
firebase functions:config:set openai.api_key="sk-your-key"
firebase deploy --only functions
```

---

## ✅ Verification Checklist

After running the app, verify:

- [ ] App launches without errors
- [ ] Sign-in screen displays with Google button
- [ ] Click "Sign in with Google" shows Google auth flow
- [ ] After sign-in, home screen displays with 4 cards:
  - Focus Block
  - Synthesis Block
  - Creative Loop
  - Parent Dashboard (top-right icon)
- [ ] Can navigate to each screen
- [ ] Focus Block shows mock story with play button
- [ ] Speak Block shows microphone button
- [ ] Create Block shows drawing canvas
- [ ] Parent Dashboard shows empty state (no data yet)

---

## 🐛 Common Issues & Fixes

### Issue: "Flutter command not found"
**Fix:**
```bash
export PATH="$PATH:/path/to/flutter/bin"
source ~/.zshrc
```

### Issue: "No Firebase App '[DEFAULT]' has been created"
**Fix:** Run `flutterfire configure` or manually add Firebase config files

### Issue: Build fails with "could not find ... .freezed.dart"
**Fix:**
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Issue: Google Sign-In fails
**Fix iOS:**
1. Check `ios/Runner/GoogleService-Info.plist` exists
2. Verify bundle ID matches Firebase Console

**Fix Android:**
1. Check `android/app/google-services.json` exists
2. Add SHA-1 to Firebase Console:
   ```bash
   cd android && ./gradlew signingReport
   ```

### Issue: "DependencyResolutionException" on iOS
**Fix:**
```bash
cd ios
rm Podfile.lock
rm -rf Pods
pod install --repo-update
cd ..
flutter clean
flutter run -d ios
```

### Issue: Microphone permission doesn't work
**Fix:**
- iOS: Check `NSMicrophoneUsageDescription` in `ios/Runner/Info.plist`
- Android: Check `RECORD_AUDIO` permission in `android/app/src/main/AndroidManifest.xml`
- Test on **real device** (not simulator)

---

## 📊 Expected Project State After Setup

```
✅ Firebase configured
✅ Dependencies installed
✅ Code generated (.freezed.dart, .g.dart files)
✅ iOS can build and run
✅ Android can build and run
✅ Sign-in flow works
✅ Navigation works
✅ All screens display
```

---

## 🎯 Next Steps After Successful Run

1. **Test all features** using the verification checklist above
2. **Add your branding** (colors, fonts, images)
3. **Configure Firebase Functions** to enable AI features
4. **Deploy to TestFlight/Play Store** for beta testing

---

## 📞 Getting Help

If you encounter issues:

1. Check `flutter doctor` for environment issues
2. Review error messages carefully
3. Check Firebase Console for service status
4. Verify all config files are in place
5. See full troubleshooting in [README.md](README.md)

---

## 🎉 Success!

If the app runs successfully, you should see:
- ✅ Sign-in screen with Google button
- ✅ Home screen after authentication
- ✅ All navigation working
- ✅ No red error screens

**Congratulations! Your app is running!** 🚀

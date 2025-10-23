# Quick Start Guide

## Step-by-Step Setup (5 minutes)

### 1. Install Dependencies

```bash
flutter pub get
cd functions && npm install && cd ..
```

### 2. Set Up Firebase

**Option A: Use FlutterFire CLI (Recommended)**
```bash
# Install FlutterFire CLI if not already installed
dart pub global activate flutterfire_cli

# Configure Firebase
flutterfire configure
```

This will:
- Prompt you to select/create a Firebase project
- Automatically configure iOS and Android apps
- Generate `lib/firebase_options.dart` with your credentials

**Option B: Manual Configuration**

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project
3. Add iOS and Android apps
4. Download configuration files:
   - iOS: `GoogleService-Info.plist` → `ios/Runner/`
   - Android: `google-services.json` → `android/app/`
5. Update `lib/firebase_options.dart` with your credentials

### 3. Configure Environment Variables

```bash
# Copy example file
cp .env.example .env

# Edit with your API keys
# Required: OPENAI_API_KEY
# Optional: POSTHOG_API_KEY
nano .env
```

### 4. Enable Firebase Services

In Firebase Console:

1. **Authentication**
   - Enable Google Sign-In
   - Add OAuth 2.0 Client ID (iOS)
   - Add SHA-1/SHA-256 fingerprints (Android)

2. **Firestore Database**
   - Create database in test mode
   - Deploy rules: `firebase deploy --only firestore:rules`

3. **Storage**
   - Create default bucket
   - Deploy rules: `firebase deploy --only storage`

4. **Functions**
   - Upgrade to Blaze plan (required for Cloud Functions)
   - Set OpenAI API key:
     ```bash
     firebase functions:config:set openai.api_key="sk-your-key"
     ```
   - Deploy: `firebase deploy --only functions`

### 5. Generate Code

```bash
# Generate Freezed models and JSON serialization
flutter pub run build_runner build --delete-conflicting-outputs
```

### 6. Run the App

```bash
# iOS
flutter run -d ios

# Android
flutter run -d android
```

## Troubleshooting

### "No Firebase App"
- Run `flutterfire configure` again
- Check `lib/firebase_options.dart` exists

### Authentication Fails
- **iOS**: Verify bundle ID in Firebase Console matches Xcode
- **Android**: Add SHA-1 fingerprint to Firebase Console
  ```bash
  cd android
  ./gradlew signingReport
  ```

### Build Runner Fails
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### Functions Deploy Error
- Check Node.js version (need 18+)
- Run `cd functions && npm install`
- Check Firebase project is on Blaze plan

## Next Steps

1. **Add Fonts** (optional)
   - Download [Poppins font](https://fonts.google.com/specimen/Poppins)
   - Add to `assets/fonts/`

2. **Add Images** (optional)
   - Add Google logo: `assets/images/google_logo.png`
   - Add app icon and splash screen

3. **Test Features**
   - Sign in with Google
   - Navigate through Focus, Speak, Create screens
   - Check Parent Dashboard

4. **Deploy to Production**
   - Update Firebase rules for production
   - Generate release builds
   - Submit to App Store / Play Store

## Development Tips

- Use `flutter run --release` for better performance
- Test on real devices (audio/camera features)
- Use Firebase Emulators for local testing:
  ```bash
  firebase emulators:start
  ```

## Resources

- [Flutter Docs](https://docs.flutter.dev/)
- [Firebase Docs](https://firebase.google.com/docs)
- [OpenAI API Docs](https://platform.openai.com/docs)
- [Riverpod Guide](https://riverpod.dev/)

---

**Need Help?** Check the full [README.md](README.md) for detailed documentation.

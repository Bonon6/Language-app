# Alpha School AI: Language Edition — Project Brief

## What This App Does

**Alpha School AI: Language Edition** is a bilingual language learning app (English ↔ Vietnamese) designed for children ages 7–12. The app uses AI to create personalized, immersive learning experiences in a **2-hour-per-day structured framework** called the "Mission Loop."

### Core Learning Philosophy

The app is built around three distinct learning phases:
1. **Focus Block (30 min)** — Input-heavy learning with AI-generated bilingual lessons
2. **Synthesis Block (30 min)** — Practice through speaking exercises with AI pronunciation grading
3. **Creative Loop (60 min)** — Self-expression through drawing and storytelling

Children progress through daily "missions" that combine comprehensible input, active practice, and creative output—all powered by AI that adapts to each child's level.

---

## Key Features Overview

### 1. Focus Block (Input Phase)
- **AI-Generated Lessons**: GPT-4 creates contextual bilingual lessons based on child's age and topic
- **Bilingual Captions**: Toggle between English and Vietnamese
- **Interactive Vocabulary**: Tap words for instant translations
- **Audio Narration**: Text-to-speech for pronunciation modeling

### 2. Synthesis Block (Practice Phase)
- **Speech Recording**: Record pronunciation attempts
- **AI Transcription**: Whisper API converts speech to text
- **Pronunciation Grading**: GPT-4 provides detailed feedback with scores
- **Progress Tracking**: Visual feedback on speaking accuracy

### 3. Creative Loop (Output Phase)
- **Drawing Canvas**: Freehand drawing with color palette
- **Story Creation**: AI-assisted storytelling from drawings
- **Artifact Gallery**: Save and revisit created content

### 4. Parent Dashboard
- **Analytics Overview**: Total hours, lessons completed, speaking accuracy
- **Progress Charts**: Weekly/monthly learning trends
- **Safety Controls**: COPPA/FERPA compliant with parental consent flows

---

## Technology Stack

### Frontend (Flutter)
```
flutter: 3.2.0+
dart: 3.0+
```

**Core Dependencies:**
- `flutter_riverpod: ^2.5.1` — State management
- `go_router: ^14.2.7` — Declarative navigation
- `freezed: ^2.5.7` — Immutable models with JSON serialization
- `flutter_localizations` — i18n support (EN/VN)

**Feature Libraries:**
- `record: ^5.1.2` — Audio recording for speech exercises
- `signature: ^5.5.0` — Drawing canvas for creative block
- `audioplayers: ^6.1.0` — Audio playback for lessons
- `flutter_tts: ^4.1.0` — Text-to-speech synthesis

### Backend (Firebase)
```
Firebase Project: alpha-school-language
Region: us-central1
```

**Services Used:**
- **Firebase Authentication** — Google Sign-In OAuth2
- **Cloud Firestore** — NoSQL database for structured data
- **Cloud Storage** — File storage for audio/images
- **Cloud Functions** — Serverless Node.js 18 backend

### AI Layer (OpenAI)
```
API Version: v1
Models: gpt-4, whisper-1, tts-1
```

**AI Functions:**
1. **Lesson Generation** — GPT-4 creates bilingual lessons
2. **Speech Transcription** — Whisper converts audio to text
3. **Pronunciation Grading** — GPT-4 evaluates speaking attempts
4. **Text-to-Speech** — TTS-1 generates audio narration

---

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                         FLUTTER APP (iOS/Android)                    │
├─────────────────────────────────────────────────────────────────────┤
│                                                                       │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐              │
│  │  Sign In     │  │  Home Page   │  │  Dashboard   │              │
│  │  (Google)    │  │  (Missions)  │  │  (Analytics) │              │
│  └──────────────┘  └──────────────┘  └──────────────┘              │
│                                                                       │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐              │
│  │ Focus Screen │  │ Speak Screen │  │ Create Screen│              │
│  │ (AI Lessons) │  │ (Record/AI)  │  │ (Draw/Story) │              │
│  └──────────────┘  └──────────────┘  └──────────────┘              │
│                                                                       │
│  ┌───────────────────────────────────────────────────┐              │
│  │          State Management (Riverpod)               │              │
│  │  • authStateProvider                               │              │
│  │  • userProfileProvider                             │              │
│  │  • lessonsProvider                                 │              │
│  └───────────────────────────────────────────────────┘              │
│                                                                       │
│  ┌───────────────────────────────────────────────────┐              │
│  │              Service Layer                         │              │
│  │  • AuthService                                     │              │
│  │  • FirestoreService                                │              │
│  │  • StorageService                                  │              │
│  │  • CloudFunctionsService                           │              │
│  └───────────────────────────────────────────────────┘              │
│                          ▲                                            │
└──────────────────────────┼────────────────────────────────────────────┘
                           │
                           │ HTTPS / Firebase SDK
                           │
┌──────────────────────────▼────────────────────────────────────────────┐
│                        FIREBASE BACKEND                                │
├───────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┌─────────────────────┐         ┌─────────────────────┐             │
│  │  Authentication     │         │   Cloud Firestore   │             │
│  │  ┌───────────────┐  │         │  ┌───────────────┐  │             │
│  │  │ Google OAuth2 │  │◀────────▶  │ users/        │  │             │
│  │  └───────────────┘  │         │  │ lessons/      │  │             │
│  │  • uid              │         │  │ lessonAttempts/│ │             │
│  │  • email            │         │  │ artifacts/    │  │             │
│  │  • displayName      │         │  └───────────────┘  │             │
│  └─────────────────────┘         │  • Security Rules   │             │
│                                   └─────────────────────┘             │
│                                                                         │
│  ┌─────────────────────┐         ┌─────────────────────┐             │
│  │  Cloud Storage      │         │  Cloud Functions    │             │
│  │  ┌───────────────┐  │         │  (Node.js 18)       │             │
│  │  │ /users/{uid}/ │  │         │  ┌───────────────┐  │             │
│  │  │  • audio/     │  │         │  │ generateLesson│  │             │
│  │  │  • images/    │  │         │  │ transcribeAudio│ │             │
│  │  │  • drawings/  │  │         │  │ gradePronun...│  │             │
│  │  └───────────────┘  │         │  │ ttsSynthesize │  │             │
│  │  • Security Rules   │         │  └───────────────┘  │             │
│  └─────────────────────┘         └──────────┬──────────┘             │
│                                              │                         │
└──────────────────────────────────────────────┼─────────────────────────┘
                                               │
                                               │ HTTPS API Calls
                                               │
┌──────────────────────────────────────────────▼─────────────────────────┐
│                          OPENAI API                                     │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐     │
│  │    GPT-4         │  │   Whisper-1      │  │     TTS-1        │     │
│  │ ┌──────────────┐ │  │ ┌──────────────┐ │  │ ┌──────────────┐ │     │
│  │ │Lesson        │ │  │ │Speech→Text   │ │  │ │Text→Speech   │ │     │
│  │ │Generation    │ │  │ │Transcription │ │  │ │Synthesis     │ │     │
│  │ └──────────────┘ │  │ └──────────────┘ │  │ └──────────────┘ │     │
│  │                  │  │                  │  │                  │     │
│  │ ┌──────────────┐ │  │ Cost:            │  │ Cost:            │     │
│  │ │Pronunciation │ │  │ $0.006/min       │  │ $0.015/1K chars  │     │
│  │ │Grading       │ │  │                  │  │                  │     │
│  │ └──────────────┘ │  │                  │  │                  │     │
│  │                  │  │                  │  │                  │     │
│  │ Cost:            │  │                  │  │                  │     │
│  │ $0.03/1K tokens  │  │                  │  │                  │     │
│  └──────────────────┘  └──────────────────┘  └──────────────────┘     │
│                                                                          │
└──────────────────────────────────────────────────────────────────────────┘
```

### Data Flow Examples

#### 1. Focus Block — Lesson Generation
```
User taps "New Lesson"
  → Flutter calls CloudFunctionsService.generateLesson()
    → Firebase Function receives: {ageTier: "7-9", topic: "greetings", langMode: "en_base"}
      → Function calls OpenAI GPT-4 with prompt
        → GPT-4 returns JSON lesson structure
      → Function saves to Firestore /lessons/
    → Function returns {lessonId: "abc123"}
  → Flutter fetches lesson from Firestore
→ UI displays bilingual segments with audio
```

#### 2. Synthesis Block — Speech Grading
```
User records pronunciation
  → Flutter uploads audio to Storage: /users/{uid}/audio/{timestamp}.m4a
    → CloudFunctionsService.transcribeAudio(audioUrl)
      → Function calls OpenAI Whisper
        → Returns transcript: "xin chào"
      → Function calls CloudFunctionsService.gradePronunciation()
        → GPT-4 compares transcript to target text
        → Returns {pronunciation: 85, feedback: "Good tones..."}
      → Function saves to Firestore /lessonAttempts/
    → Returns grading result
  → Flutter displays score + feedback
```

#### 3. Create Block — Artifact Saving
```
User finishes drawing
  → Flutter exports canvas as PNG
    → Uploads to Storage: /users/{uid}/images/{timestamp}.png
      → FirestoreService.createArtifact()
        → Saves metadata to /artifacts/
      → Returns {artifactId: "xyz789"}
    → Updates UI with saved artifact
  → Shows in artifact gallery
```

---

## Data Models

### 1. User Profile
```dart
{
  "uid": "firebase_auth_uid",
  "email": "parent@example.com",
  "displayName": "Mai Nguyen",
  "ageTier": "7-9",              // or "10-12"
  "targetLang": "vietnamese",
  "nativeLang": "english",
  "parentEmail": "parent@example.com",
  "createdAt": Timestamp,
  "updatedAt": Timestamp,
  "totalHoursLogged": 12.5,
  "lessonsCompleted": 25,
  "averageSpeakingScore": 82.3
}
```

### 2. Lesson
```dart
{
  "id": "lesson_abc123",
  "title": "Greetings",
  "titleVn": "Lời chào",
  "type": "focus",
  "ageTier": "7-9",
  "topic": "greetings",
  "langMode": "en_base",         // or "vn_base"
  "segments": [
    {
      "textEn": "Hello, how are you?",
      "textVn": "Xin chào, bạn khỏe không?",
      "audioUrl": "https://storage.../audio.mp3",
      "imageUrl": "https://storage.../image.jpg"
    }
  ],
  "vocab": [
    {
      "word": "hello",
      "translation": "xin chào",
      "pronunciation": "/sɪn tʃaʊ/"
    }
  ],
  "speakPrompts": ["Say: xin chào", "Say: bạn khỏe không?"],
  "createdAt": Timestamp
}
```

### 3. Lesson Attempt
```dart
{
  "id": "attempt_xyz789",
  "userId": "firebase_auth_uid",
  "lessonId": "lesson_abc123",
  "phase": "synthesis",          // or "focus", "create"
  "audioUrl": "https://storage.../recording.m4a",
  "transcription": "xin chào",
  "targetText": "xin chào",
  "score": 85,
  "feedback": {
    "pronunciation": 85,
    "fluency": 80,
    "suggestions": "Great tones! Try to be more fluid..."
  },
  "status": "graded",            // or "pending", "failed"
  "createdAt": Timestamp,
  "updatedAt": Timestamp
}
```

### 4. Artifact
```dart
{
  "id": "artifact_def456",
  "userId": "firebase_auth_uid",
  "type": "drawing",             // or "audio_story"
  "title": "My Family",
  "storageUrl": "https://storage.../drawing.png",
  "metadata": {
    "duration": 600,             // seconds spent creating
    "colors": ["#FF0000", "#00FF00"]
  },
  "createdAt": Timestamp
}
```

---

## Security & Compliance

### COPPA/FERPA Compliance
- **Age Verification**: Parent email required during sign-up
- **Data Minimization**: Only collect essential learning data
- **Parental Consent**: Explicit consent flow before data collection
- **Data Deletion**: Support for account deletion requests

### Firestore Security Rules
```javascript
match /users/{userId} {
  allow read, write: if request.auth.uid == userId;
}

match /lessonAttempts/{attemptId} {
  allow read: if request.auth.uid == resource.data.userId;
  allow create: if request.auth.uid == request.resource.data.userId;
}

match /artifacts/{artifactId} {
  allow read: if request.auth.uid == resource.data.userId;
  allow create: if request.auth.uid == request.resource.data.userId;
}
```

### Storage Security Rules
```javascript
match /users/{userId}/{allPaths=**} {
  allow read, write: if request.auth.uid == userId
    && request.resource.size < 10 * 1024 * 1024
    && (request.resource.contentType.matches('image/.*')
     || request.resource.contentType.matches('audio/.*'));
}
```

---

## Cost Estimates

### Development Costs
- **Developer Hiring**: $300-500 (one-time, for setup + TestFlight)
- **Apple Developer Account**: $99/year (required for iOS)
- **Firebase**: Free tier (Spark Plan) is sufficient for initial testing

### Ongoing AI Costs (per child, per month)
Assuming 2 hours/day × 30 days = 60 hours/month:

| Service | Usage | Cost/Month |
|---------|-------|------------|
| GPT-4 Lesson Generation | ~30 lessons × 500 tokens | $0.45 |
| GPT-4 Pronunciation Grading | ~60 attempts × 300 tokens | $0.54 |
| Whisper Transcription | ~60 recordings × 1 min | $0.36 |
| TTS Synthesis | ~30 lessons × 500 chars | $0.23 |
| **Total AI** | | **~$1.58/month** |
| Firebase (Storage/Firestore) | ~500 MB + 10K reads | $0.20 |
| **Grand Total** | | **~$1.78/child/month** |

---

## Current State

### ✅ What's Already Done
1. **Complete Flutter Project Structure**
   - All screens implemented (Sign In, Home, Focus, Speak, Create, Dashboard)
   - Navigation with go_router
   - State management with Riverpod
   - Localization (EN/VN) setup

2. **Data Models**
   - Freezed models for Lesson, LessonAttempt, Artifact, UserProfile
   - JSON serialization ready

3. **Service Layer**
   - AuthService (Google Sign-In)
   - FirestoreService (CRUD operations)
   - StorageService (file uploads)
   - CloudFunctionsService (AI integration client)

4. **Firebase Configuration Files**
   - firebase.json
   - firestore.rules
   - storage.rules
   - firestore.indexes.json

5. **Cloud Functions (Node.js)**
   - `generateLesson` — GPT-4 lesson creation
   - `transcribeAudio` — Whisper transcription (placeholder mode ready)
   - `gradePronunciation` — GPT-4 grading with feedback
   - `ttsSynthesize` — Text-to-speech (not yet implemented)

6. **AI Integration**
   - OpenAI SDK configured
   - Functions read API key from Firebase config (secure)
   - Placeholder mode for testing without API key

### ⚠️ What Still Needs Doing
1. **Local Environment Setup** (3-4 hours)
   - Install Flutter SDK, Xcode, CocoaPods
   - Run `flutter pub get` and `pod install`
   - Verify app builds locally

2. **Firebase Project Setup** (45 min)
   - Create Firebase project
   - Add iOS app to Firebase
   - Download and add GoogleService-Info.plist
   - Deploy Firestore rules and indexes
   - Deploy Storage rules

3. **OpenAI Integration** (15 min)
   - Set Firebase Functions config: `firebase functions:config:set openai.key="sk-..."`
   - Deploy Cloud Functions

4. **iOS App Configuration** (30 min)
   - Configure Bundle Identifier
   - Add Google Sign-In URL scheme to Info.plist
   - Test Google Sign-In flow

5. **TestFlight Deployment** (60 min)
   - Create App Store Connect app record
   - Archive app in Xcode
   - Upload to App Store Connect
   - Add tester email addresses
   - Send TestFlight invitation

---

## Success Criteria

The app is considered "complete" when:

1. ✅ **Local Testing Works**
   - App launches on simulator
   - Google Sign-In succeeds
   - Focus Block generates a lesson using GPT-4
   - Speak Block records audio and grades pronunciation
   - Create Block saves a drawing
   - Parent Dashboard shows analytics

2. ✅ **TestFlight Build Available**
   - App installed via TestFlight on physical iPhone
   - All features work on real device
   - Parent can sign in and see child's progress

3. ✅ **Handoff Complete**
   - Developer provides screen recording of all features
   - Developer shares Firebase project access
   - Developer provides TestFlight invitation link
   - Code is pushed to GitHub (or provided as zip)

---

## Platform-Specific Notes

### iOS (Priority)
- Minimum iOS version: 13.0
- Required permissions: Microphone, Photo Library
- Google Sign-In requires custom URL scheme in Info.plist
- TestFlight supports up to 10,000 testers (100 external)

### Android (Optional)
- Minimum SDK: 21 (Android 5.0)
- Required permissions: INTERNET, RECORD_AUDIO, WRITE_EXTERNAL_STORAGE
- Google Sign-In requires SHA-1 fingerprint in Firebase
- Can be added later if needed

---

## Next Steps for Developer

1. Read [DEVELOPER_SETUP.md](./DEVELOPER_SETUP.md) for step-by-step deployment guide
2. Review [DEVELOPER_CHECKLIST.md](./DEVELOPER_CHECKLIST.md) for task breakdown
3. Use [ACCEPTANCE_TEST.md](./ACCEPTANCE_TEST.md) to verify completion
4. Follow milestone structure for payment (50% after local setup, 50% after TestFlight)

---

## Questions for Developer to Ask

Before starting, the developer should clarify:
- ✅ Do you have an Apple Developer account? ($99/year required)
- ✅ Do you have a Firebase account? (Free tier is fine)
- ✅ Do you have an OpenAI account with API key?
- ✅ What email should be added to TestFlight for testing?
- ✅ Do you want the app only on iOS, or also Android?

---

**Document Version**: 1.0
**Last Updated**: October 2025
**Contact**: Provide via developer handoff

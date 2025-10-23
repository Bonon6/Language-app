# AI Integration - Deployment Guide

## 🚀 Quick Deploy (5 minutes)

### Prerequisites
- Flutter SDK installed
- Firebase project configured (`flutterfire configure` completed)
- Firebase CLI installed (`npm install -g firebase-tools`)

---

## Step 1: Install Dependencies

```bash
cd "/Users/anhnguyen/Library/Mobile Documents/com~apple~CloudDocs/Language App/Language-app"

# Install Flutter dependencies
flutter pub get

# Install Functions dependencies
cd functions
npm install
cd ..
```

---

## Step 2: Configure OpenAI API Key

### Option A: For Testing (Placeholder Mode)
No API key needed! The app works with placeholder data:
- `transcribeAudio` returns random Vietnamese/English phrases
- `generateLesson` can be tested without OpenAI (manual Firestore entry)
- `gradePronunciation` works but needs manual transcript input

### Option B: For Production (Real AI)
```bash
# Set OpenAI API key in Firebase Functions config
firebase functions:config:set openai.key="sk-your-openai-api-key-here"

# Verify it's set
firebase functions:config:get
```

---

## Step 3: Deploy Cloud Functions

```bash
# Login to Firebase (if not already)
firebase login

# Select your project
firebase use <your-project-id>

# Deploy functions
firebase deploy --only functions

# Expected output:
# ✔ functions[generateLesson]: Successful create operation.
# ✔ functions[transcribeAudio]: Successful create operation.
# ✔ functions[gradePronunciation]: Successful create operation.
# ✔ functions[ttsSynthesize]: Successful create operation.
# ✔ functions[chatReply]: Successful create operation.
# ✔ functions[createUserProfile]: Successful create operation.
```

### Verify Deployment
```bash
firebase functions:list

# Should show:
# - generateLesson (https)
# - transcribeAudio (https)
# - gradePronunciation (https)
# - ttsSynthesize (https)
# - chatReply (https)
# - createUserProfile (event)
```

---

## Step 4: Generate Dart Code

```bash
# Generate Freezed models and JSON serialization
flutter pub run build_runner build --delete-conflicting-outputs

# Expected: ~8 files generated
# - lesson.freezed.dart, lesson.g.dart
# - lesson_attempt.freezed.dart, lesson_attempt.g.dart
# - artifact.freezed.dart, artifact.g.dart
# - user_profile.freezed.dart, user_profile.g.dart
```

---

## Step 5: Update Code Files

Apply the changes from `AI_INTEGRATION_CHANGES.md`:

### 5.1 Focus Screen (Complete Replacement)
```bash
# Backup original
mv lib/features/focus/screens/focus_screen.dart lib/features/focus/screens/focus_screen.backup.dart

# Use new version
mv lib/features/focus/screens/focus_screen_new.dart lib/features/focus/screens/focus_screen.dart
```

### 5.2 Speak Screen (Targeted Edits)
Apply changes from `AI_INTEGRATION_CHANGES.md` Section C:
- Add `_attemptId` and `_audioPath` fields
- Update `_submitRecording()` method
- Update feedback display

### 5.3 Create Screen (Targeted Edits)
Apply changes from Section D:
- Update `_saveDrawing()` to use new artifact schema

### 5.4 Dashboard Screen (Targeted Edits)
Apply changes from Section E:
- Add `_calculateStats()` method
- Update `_buildStatsGrid()` widget

---

## Step 6: Run the App

```bash
# iOS
open -a Simulator
flutter run -d ios

# Android
flutter emulators --launch <emulator_id>
flutter run -d android
```

---

## Step 7: Test the Integration

### Test Flow:
1. **Sign In**
   ```
   ✓ Google Sign-In works
   ✓ User profile created in Firestore
   ```

2. **Generate Lesson (Focus Block)**
   ```
   ✓ Tap Focus Block card
   ✓ Tap + icon in AppBar
   ✓ Wait ~10 seconds (with OpenAI) or add manual lesson
   ✓ Lesson displays with EN/VN toggle
   ✓ Words are clickable for vocab tooltips
   ```

3. **Record & Grade Speech (Speak Block)**
   ```
   ✓ Tap Synthesis Block card
   ✓ Grant microphone permission
   ✓ Tap microphone icon to record
   ✓ Say "xin chào" for 2-3 seconds
   ✓ Tap stop, then Submit
   ✓ Wait for transcription (placeholder or real)
   ✓ See score/feedback/tip display
   ```

4. **Save Artifact (Create Block)**
   ```
   ✓ Tap Creative Loop card
   ✓ Select color
   ✓ Draw on canvas
   ✓ Tap Save
   ✓ Success message appears
   ```

5. **View Dashboard**
   ```
   ✓ Tap dashboard icon (top-right)
   ✓ See Avg Score (from speech attempts)
   ✓ See Total Attempts count
   ✓ See 7-Day Streak
   ✓ See recent activity list
   ✓ See artifacts gallery
   ```

---

## Step 8: Verify Analytics Logs

Check the Flutter console for analytics events:

```
📊 Analytics Event: lesson_generated
   Parameters: {uid: ..., lessonId: ..., ageTier: 7-9, ...}

📊 Analytics Event: speech_recorded
   Parameters: {uid: ..., attemptId: ..., ...}

📊 Analytics Event: speech_graded
   Parameters: {pronunciation: 85, ...}

📊 Analytics Event: artifact_saved
   Parameters: {type: drawing, ...}
```

---

## Step 9: Verify Firestore Data

Check Firebase Console → Firestore:

### Collections Created:
1. **lessons** - AI-generated lessons
   ```
   {
     title, titleVn, ageTier, topic, langMode,
     segments[], vocab[], prompts[], createdAt
   }
   ```

2. **lessonAttempts** - Student progress
   ```
   {
     userId, lessonId, phase: "synthesis",
     transcript, target, pronunciation: 0-100,
     feedback, audioPath, createdAt
   }
   ```

3. **artifacts** - Creative work
   ```
   {
     userId, type: "drawing"|"audio",
     assetPath, transcript?, summary?, createdAt
   }
   ```

4. **users** - User profiles (auto-created on sign-up)
   ```
   {
     id, email, displayName, role: "student",
     totalLessons, totalMinutes, streakDays
   }
   ```

---

## Step 10: Test Offline/Error Handling

### Test Error Scenarios:
1. **No OpenAI Key (Placeholder Mode)**
   - `transcribeAudio` returns placeholder
   - `generateLesson` can use manual Firestore entry
   - App doesn't crash

2. **Network Offline**
   - Focus Block loads cached lesson from Firestore
   - Upload errors show retry button
   - No crashes

3. **Permission Denied**
   - Microphone permission shows dialog
   - "Grant Permission" button opens settings

---

## Troubleshooting

### Functions Deploy Fails
```bash
# Check Node version (need 18+)
node --version

# Reinstall dependencies
cd functions
rm -rf node_modules package-lock.json
npm install
cd ..

# Try deploy again
firebase deploy --only functions
```

### "OpenAI API Error"
- Check API key is set: `firebase functions:config:get`
- Check OpenAI account has credits
- Use placeholder mode for testing (no key needed)

### "Auth Required" Error
- Ensure user is signed in
- Check Firebase Auth is enabled
- Check security rules allow operation

### Build Runner Fails
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

---

## Production Checklist

Before deploying to app stores:

- [ ] OpenAI API key configured in production
- [ ] Firestore security rules deployed
- [ ] Storage security rules deployed
- [ ] Firebase App Check enabled
- [ ] Analytics properly configured (PostHog/Mixpanel)
- [ ] Error tracking added (Sentry/Crashlytics)
- [ ] All API keys in environment variables (never hardcoded)
- [ ] Rate limiting added to Cloud Functions
- [ ] Budget alerts set on Firebase
- [ ] Privacy policy updated
- [ ] Terms of service updated
- [ ] COPPA/FERPA compliance verified

---

## Costs Estimate

### With OpenAI API:
- **GPT-4** (generateLesson): ~$0.03 per lesson
- **Whisper** (transcribeAudio): ~$0.006 per minute
- **GPT-4** (gradePronunciation): ~$0.01 per grading

**Example:** 1000 active students, 10 lessons/week each
- Lessons: 10,000 × $0.03 = $300/week
- Speech: 10,000 × 2 min × $0.006 = $120/week
- Grading: 10,000 × $0.01 = $100/week
- **Total**: ~$520/week or ~$2,080/month

### Firebase (Free Tier Limits):
- Firestore: 50K reads, 20K writes/day (free)
- Storage: 5GB, 1GB downloads/day (free)
- Functions: 2M invocations/month (free)
- Auth: Unlimited (free)

**Production**: Expect ~$50-100/month for 1000 users

---

## Next Steps

1. **Test with real users** - Get feedback on AI quality
2. **Monitor costs** - Check OpenAI usage dashboard
3. **Add more lesson topics** - Expand beyond "greetings"
4. **Fine-tune prompts** - Improve AI generation quality
5. **Add real TTS** - Integrate text-to-speech for audio playback
6. **Add real Whisper** - Uncomment real transcription code
7. **Add PostHog** - Replace console logging with real analytics

---

## Success Criteria

✅ App compiles without errors
✅ All screens load and navigate correctly
✅ AI lesson generation works (or placeholder data loads)
✅ Audio recording and upload works
✅ Speech grading returns results
✅ Artifacts save to Firestore + Storage
✅ Dashboard shows accurate stats
✅ Analytics events logged to console
✅ No crashes or red error screens

---

**Ready to deploy!** 🚀

Run: `firebase deploy --only functions && flutter run`

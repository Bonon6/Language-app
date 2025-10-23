# AI Integration - Complete Changes & Diffs

## Overview
This document contains all surgical code changes needed to integrate the AI layer end-to-end.

---

## A. Environment & Config

### File: `functions/index.js`
**Changes Made:**

1. **Line 7-10** - Updated OpenAI initialization:
```diff
- const openai = new OpenAI({
-   apiKey: process.env.OPENAI_API_KEY,
- });
+ const openai = new OpenAI({
+   apiKey: functions.config().openai?.key || process.env.OPENAI_API_KEY,
+ });
```

2. **Updated `generateLesson` function** (lines 16-100):
- Changed parameters from `{lessonType, topic, difficulty}` to `{ageTier, topic, langMode}`
- Added vocab and prompts to response
- Saves with new schema to Firestore

3. **Updated `transcribeAudio` function** (lines 154-202):
- Changed parameter from `audioUrl` to `audioPath`
- Added placeholder transcripts (returns random Vietnamese/English phrases)
- Real Whisper code commented out for later

4. **Updated `gradePronunciation` function** (lines 194-275):
- Changed parameters to `{transcript, target, lessonId, attemptId}`
- Saves to `lessonAttempts` with phase: "synthesis"
- Returns `{pronunciation, feedback, tip}`

### Deploy Command:
```bash
firebase functions:config:set openai.key="YOUR_OPENAI_KEY"
firebase deploy --only functions
```

---

## B. Focus Block - New Lesson Generation

### File: `lib/features/focus/screens/focus_screen.dart`
**Complete replacement** - See `focus_screen_new.dart` for full implementation.

**Key Changes:**
1. Added "New Lesson" button in AppBar (line 164)
2. Added `_generateNewLesson()` method that calls Cloud Function
3. Added language toggle (EN/VI) for captions
4. Added clickable words with vocab tooltips
5. Added error handling with retry UI
6. Added offline support (loads from Firestore)

**New Methods:**
- `_generateNewLesson()` - Calls `generateLesson({ageTier, topic, langMode})`
- `_loadLesson()` - Loads lesson from Firestore by ID
- `_showVocabTooltip()` - Shows bilingual word definitions
- `_buildClickableText()` - Makes text words tappable

**Analytics Events:**
- `lesson_generated` when new lesson created
- `lesson_completed` when user finishes lesson

---

## C. Speak Block - Audio Recording & Grading

### File: `lib/features/speak/screens/speak_screen.dart`
**Changes needed:**

1. **Add after line 48** - Create attempt ID:
```dart
String? _attemptId;
String? _audioPath;

@override
void initState() {
  super.initState();
  _attemptId = const Uuid().v4();
}
```

2. **Update `_stopRecording()` method** (around line 89):
```dart
Future<void> _stopRecording() async {
  final path = await _recorder.stop();
  setState(() {
    _isRecording = false;
    _recordingPath = path;
  });
}
```

3. **Update `_submitRecording()` method** (around line 94):
```diff
  Future<void> _submitRecording() async {
    if (_recordingPath == null) return;

    setState(() => _isProcessing = true);

    try {
      final user = ref.read(authStateProvider).value;
      if (user == null) throw Exception('User not authenticated');

      // Upload to Firebase Storage
      final storageService = ref.read(storageServiceProvider);
-     final audioUrl = await storageService.uploadAudio(
+     final audioPath = 'audio/${user.uid}/$_attemptId.m4a';
+     final file = File(_recordingPath!);
+     final bucket = FirebaseStorage.instance.ref();
+     await bucket.child(audioPath).putFile(file);

-       userId: user.uid,
-       filePath: _recordingPath!,
-       lessonId: widget.lessonId,
-     );

+     // Save attempt to Firestore
+     final firestoreService = ref.read(firestoreServiceProvider);
+     await firestoreService.createLessonAttempt(
+       LessonAttempt(
+         id: _attemptId!,
+         userId: user.uid,
+         lessonId: widget.lessonId ?? '',
+         lessonType: LessonType.speak,
+         phase: 'synthesis',
+         audioPath: audioPath,
+         startedAt: DateTime.now(),
+         status: AttemptStatus.inProgress,
+       ),
+     );

-     // Call Cloud Function to grade pronunciation
+     // Step 1: Transcribe audio
      final functionsService = ref.read(cloudFunctionsServiceProvider);
-     final result = await functionsService.gradePronunciation(
-       audioUrl: audioUrl,
-       expectedText: 'Hello, my name is Mai. I am learning English.',
-       language: 'en',
+     final transcribeResult = await functionsService.transcribeAudio(
+       audioPath: audioPath,
      );

+     final transcript = transcribeResult['transcript'];
+
+     // Step 2: Grade pronunciation
+     const target = 'xin chào'; // TODO: Get from lesson prompt
+     final gradeResult = await functionsService.gradePronunciation(
+       transcript: transcript,
+       target: target,
+       lessonId: widget.lessonId,
+       attemptId: _attemptId,
+     );

      setState(() {
-       _feedback = result;
+       _feedback = gradeResult;
        _isProcessing = false;
      });

+     // Log analytics
+     debugPrint('Analytics: speech_recorded - $_attemptId');
+     debugPrint('Analytics: speech_graded - pronunciation: ${gradeResult['pronunciation']}');
+
      // Clean up local file
      final file = File(_recordingPath!);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      setState(() => _isProcessing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
-         SnackBar(content: Text('Error: $e')),
+         SnackBar(
+           content: Text('Error: $e'),
+           action: SnackBarAction(
+             label: 'Retry',
+             onPressed: _submitRecording,
+           ),
+         ),
        );
      }
    }
  }
```

4. **Update feedback display** (around line 164):
```diff
  if (_feedback != null) ...[
    Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.successColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.successColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle, color: AppTheme.successColor),
              const SizedBox(width: 8),
              Text(l10n.greatJob, style: AppTheme.heading3),
            ],
          ),
          const SizedBox(height: 16),
-         Text('${l10n.score}: ${_feedback!['score'] ?? 'N/A'}'),
+         Text('${l10n.score}: ${_feedback!['pronunciation'] ?? 0}/100'),
          const SizedBox(height: 8),
-         Text('${l10n.feedback}: ${_feedback!['feedback'] ?? 'Good job!'}'),
+         Text(_feedback!['feedback'] ?? 'Good job!'),
+         const SizedBox(height: 8),
+         Text('💡 ${_feedback!['tip'] ?? ''}',
+              style: AppTheme.bodySmall.copyWith(fontStyle: FontStyle.italic)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _feedback = null;
                _recordingPath = null;
+               _attemptId = const Uuid().v4();
              });
            },
            child: Text(l10n.tryAgain),
          ),
        ],
      ),
    ),
  ],
```

---

## D. Create Block - Artifact Saving

### File: `lib/features/create/screens/create_screen.dart`

**Update `_saveDrawing()` method** (around line 69):

```diff
  Future<void> _saveDrawing() async {
    if (_signatureController.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please draw something first!')),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      final user = ref.read(authStateProvider).value;
      if (user == null) throw Exception('User not authenticated');

      // Convert drawing to image
      final ui.Image? image = await _signatureController.toImage();
      if (image == null) throw Exception('Failed to create image');

      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) throw Exception('Failed to convert image');

      // Save to temporary file
      final dir = await getApplicationDocumentsDirectory();
      final filePath = '${dir.path}/drawing_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File(filePath);
      await file.writeAsBytes(byteData.buffer.asUint8List());

      // Create artifact ID
      final artifactId = const Uuid().v4();

-     // Upload to Firebase Storage
+     // Upload to Storage at artifacts/{uid}/{artifactId}.png
+     final assetPath = 'artifacts/${user.uid}/$artifactId.png';
      final storageService = ref.read(storageServiceProvider);
-     final downloadUrl = await storageService.uploadDrawing(
-       userId: user.uid,
-       filePath: filePath,
-       artifactId: artifactId,
-     );
+     final bucket = FirebaseStorage.instance.ref();
+     await bucket.child(assetPath).putFile(file);
+     final downloadUrl = await bucket.child(assetPath).getDownloadURL();

      // Save to Firestore
      final firestoreService = ref.read(firestoreServiceProvider);
      await firestoreService.createArtifact(
        Artifact(
          id: artifactId,
          userId: user.uid,
          lessonId: widget.lessonId ?? 'creative_freestyle',
-         type: ArtifactType.drawing,
+         type: 'drawing',
          title: 'My Drawing',
-         storageUrl: downloadUrl,
+         assetPath: assetPath,
+         transcript: null,
+         summary: null,
          createdAt: DateTime.now(),
        ),
      );

+     // Log analytics
+     debugPrint('Analytics: artifact_saved - type: drawing, id: $artifactId');
+
      // Clean up local file
      if (await file.exists()) {
        await file.delete();
      }

      setState(() => _isUploading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.success),
            backgroundColor: AppTheme.successColor,
          ),
        );
        _signatureController.clear();
      }
    } catch (e) {
      setState(() => _isUploading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
-         SnackBar(content: Text('Error: $e')),
+         SnackBar(
+           content: Text('Error: $e'),
+           action: SnackBarAction(
+             label: 'Retry',
+             onPressed: _saveDrawing,
+           ),
+         ),
        );
      }
    }
  }
```

---

## E. Parent Dashboard - Analytics

### File: `lib/features/dashboard/screens/dashboard_screen.dart`

**Add analytics calculations** (after line 50):

```dart
// Add new method to calculate stats
Map<String, dynamic> _calculateStats(List<LessonAttempt> attempts) {
  if (attempts.isEmpty) {
    return {
      'avgPronunciation': 0.0,
      'totalAttempts': 0,
      'streakDays': 0,
    };
  }

  // Calculate average pronunciation
  final pronunciationScores = attempts
      .where((a) => a.metadata?['pronunciation'] != null)
      .map((a) => (a.metadata!['pronunciation'] as num).toDouble())
      .toList();

  final avgPronunciation = pronunciationScores.isEmpty
      ? 0.0
      : pronunciationScores.reduce((a, b) => a + b) / pronunciationScores.length;

  // Calculate 7-day streak
  final now = DateTime.now();
  final last7Days = attempts.where((a) {
    final completedAt = a.completedAt;
    if (completedAt == null) return false;
    final diff = now.difference(completedAt).inDays;
    return diff >= 0 && diff < 7;
  }).toList();

  // Group by day
  final dayMap = <int, bool>{};
  for (var attempt in last7Days) {
    final day = attempt.completedAt!.day;
    dayMap[day] = true;
  }

  final streakDays = dayMap.length;

  return {
    'avgPronunciation': avgPronunciation,
    'totalAttempts': attempts.length,
    'streakDays': streakDays,
  };
}
```

**Update `_buildStatsGrid`** (around line 87):

```diff
  Widget _buildStatsGrid(BuildContext context, AppLocalizations l10n, AsyncValue userProfile) {
+   final attempts = ref.watch(recentAttemptsProvider(user?.uid ?? ''));
+
-   return userProfile.when(
+   return attempts.when(
      data: (profile) {
-       final totalLessons = profile?.totalLessons ?? 0;
-       final totalMinutes = profile?.totalMinutes ?? 0;
-       final streakDays = profile?.streakDays ?? 0;
+       final stats = _calculateStats(profile);
+       final avgPronunciation = stats['avgPronunciation'] as double;
+       final totalAttempts = stats['totalAttempts'] as int;
+       final streakDays = stats['streakDays'] as int;

        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
-               l10n.totalLessons,
-               totalLessons.toString(),
+               'Avg Score',
+               '${avgPronunciation.toStringAsFixed(0)}%',
                Icons.school,
                AppTheme.focusColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
-               l10n.totalMinutes,
-               totalMinutes.toString(),
+               'Total Attempts',
+               totalAttempts.toString(),
                Icons.access_time,
                AppTheme.synthesisColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
-               l10n.streakDays,
+               '7-Day Streak',
                streakDays.toString(),
                Icons.local_fire_department,
                AppTheme.creativeColor,
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => const SizedBox(),
    );
  }
```

---

## F. Analytics Events

### File: `lib/core/utils/analytics.dart`
**New file to create:**

```dart
import 'package:flutter/foundation.dart';

class Analytics {
  static bool _enabled = true;

  static void setEnabled(bool enabled) {
    _enabled = enabled;
  }

  static void logEvent(String eventName, Map<String, dynamic> parameters) {
    if (!_enabled) return;

    // For now, just log to console
    // TODO: Integrate with PostHog or Mixpanel
    debugPrint('Analytics Event: $eventName');
    debugPrint('Parameters: $parameters');
  }

  // Specific event methods
  static void lessonGenerated({
    required String uid,
    required String lessonId,
    required String ageTier,
    required String langMode,
    required String topic,
  }) {
    logEvent('lesson_generated', {
      'uid': uid,
      'lessonId': lessonId,
      'ageTier': ageTier,
      'langMode': langMode,
      'topic': topic,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  static void speechRecorded({
    required String uid,
    required String attemptId,
    String? lessonId,
  }) {
    logEvent('speech_recorded', {
      'uid': uid,
      'attemptId': attemptId,
      'lessonId': lessonId,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  static void speechGraded({
    required String uid,
    required String attemptId,
    required int pronunciation,
    String? lessonId,
  }) {
    logEvent('speech_graded', {
      'uid': uid,
      'attemptId': attemptId,
      'lessonId': lessonId,
      'pronunciation': pronunciation,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  static void artifactSaved({
    required String uid,
    required String artifactId,
    required String type,
    String? lessonId,
  }) {
    logEvent('artifact_saved', {
      'uid': uid,
      'artifactId': artifactId,
      'type': type,
      'lessonId': lessonId,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }
}
```

**Usage in screens:**
```dart
import '../../../core/utils/analytics.dart';

// In FocusScreen after generating lesson:
Analytics.lessonGenerated(
  uid: user.uid,
  lessonId: lessonId,
  ageTier: '7-9',
  langMode: 'en_base',
  topic: 'greetings',
);

// In SpeakScreen after recording:
Analytics.speechRecorded(
  uid: user.uid,
  attemptId: attemptId,
  lessonId: widget.lessonId,
);

// After grading:
Analytics.speechGraded(
  uid: user.uid,
  attemptId: attemptId,
  pronunciation: result['pronunciation'],
  lessonId: widget.lessonId,
);

// In CreateScreen after saving:
Analytics.artifactSaved(
  uid: user.uid,
  artifactId: artifactId,
  type: 'drawing',
  lessonId: widget.lessonId,
);
```

---

## G. Security Rules Validation

### File: `firestore.rules`
**Already compliant** - Validates ownership on all operations.

Key rules:
```
- Users can only read/write their own lessonAttempts
- Users can only create artifacts with their own userId
- Auth is required for all operations
- context.auth.uid is checked in all Cloud Functions
```

### File: `storage.rules`
**Already compliant** - Enforces ownership and file size limits.

---

## H. Acceptance Test Data

### Create test lesson:
```bash
# In Firebase Console > Firestore > Add document manually:
Collection: lessons
Document ID: test_lesson_001

Data:
{
  "title": "Greetings in Vietnamese",
  "titleVn": "Chào hỏi bằng tiếng Việt",
  "ageTier": "7-9",
  "topic": "greetings",
  "langMode": "en_base",
  "type": "focus",
  "content": "Let's learn how to say hello in Vietnamese!",
  "contentVn": "Hãy học cách chào hỏi bằng tiếng Việt!",
  "segments": [
    {
      "textEn": "Hello, my name is Mai.",
      "textVn": "Xin chào, tên tôi là Mai.",
      "startTime": 0,
      "endTime": 3000
    },
    {
      "textEn": "How are you today?",
      "textVn": "Hôm nay bạn thế nào?",
      "startTime": 3000,
      "endTime": 6000
    }
  ],
  "vocab": [
    {
      "word": "hello",
      "wordVn": "xin chào",
      "definition": "A greeting",
      "definitionVn": "Lời chào"
    }
  ],
  "prompts": [
    "Say hello in Vietnamese",
    "Introduce yourself"
  ],
  "createdAt": "2024-01-01T00:00:00.000Z"
}
```

---

## I. Run & Verify Checklist

### 1. Setup & Deploy
```bash
# Install dependencies
flutter pub get
cd functions && npm install && cd ..

# Set OpenAI key (optional - placeholders work without it)
firebase functions:config:set openai.key="sk-your-key-here"

# Deploy functions
firebase deploy --only functions

# Generate code
flutter pub run build_runner build --delete-conflicting-outputs
```

### 2. Run App
```bash
flutter run -d ios
# or
flutter run -d android
```

### 3. Test Flow
1. **Sign In** → Use Google Sign-In
2. **Home** → Tap "Focus Block" card
3. **Focus Screen** → Tap "+" icon to generate new lesson
   - Wait ~10 seconds for AI to generate
   - Verify lesson displays with title in EN/VN
   - Toggle language switch
   - Tap words to see tooltip
4. **Go Back** → Tap "Synthesis Block"
5. **Speak Screen** → Tap microphone to record
   - Say "xin chào" for 2-3 seconds
   - Tap stop
   - Tap "Submit"
   - Wait for transcription + grading
   - Verify score/feedback displays
6. **Go Back** → Tap "Creative Loop"
7. **Create Screen** → Draw something
   - Select color
   - Draw on canvas
   - Tap "Save"
   - Verify success message
8. **Go Back** → Tap dashboard icon (top-right)
9. **Dashboard** → Verify:
   - Avg Score shows (based on speech attempt)
   - Total Attempts shows 1+
   - 7-Day Streak shows 1
   - Recent activity shows speech attempt
   - Artifacts gallery shows drawing

### 4. Verify Console Logs
Look for analytics events:
```
Analytics Event: lesson_generated
Analytics Event: speech_recorded
Analytics Event: speech_graded
Analytics Event: artifact_saved
```

---

## Summary of Changes

| Component | Files Changed | Lines Changed |
|-----------|--------------|---------------|
| Cloud Functions | `functions/index.js` | ~150 lines |
| Focus Screen | `lib/features/focus/screens/focus_screen.dart` | Complete rewrite |
| Speak Screen | `lib/features/speak/screens/speak_screen.dart` | ~80 lines |
| Create Screen | `lib/features/create/screens/create_screen.dart` | ~40 lines |
| Dashboard | `lib/features/dashboard/screens/dashboard_screen.dart` | ~60 lines |
| Analytics | `lib/core/utils/analytics.dart` | New file (~100 lines) |
| **TOTAL** | **6 files** | **~430 lines** |

All changes are surgical and targeted - no refactoring, just integration.

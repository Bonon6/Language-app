import 'package:flutter/foundation.dart';

/// Analytics utility for tracking user events
/// Currently logs to console - can be extended to PostHog/Mixpanel
class Analytics {
  static bool _enabled = true;

  /// Enable/disable analytics tracking
  static void setEnabled(bool enabled) {
    _enabled = enabled;
  }

  /// Log a custom event with parameters
  static void logEvent(String eventName, Map<String, dynamic> parameters) {
    if (!_enabled) return;

    // For now, log to console
    // TODO: Integrate with PostHog or Mixpanel
    debugPrint('📊 Analytics Event: $eventName');
    debugPrint('   Parameters: $parameters');
  }

  /// Track when a new lesson is generated via AI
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

  /// Track when user records audio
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

  /// Track when pronunciation is graded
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

  /// Track when user saves an artifact (drawing/audio)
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

  /// Track when user completes a lesson
  static void lessonCompleted({
    required String uid,
    required String lessonId,
    required String lessonType,
    required int durationSeconds,
  }) {
    logEvent('lesson_completed', {
      'uid': uid,
      'lessonId': lessonId,
      'lessonType': lessonType,
      'durationSeconds': durationSeconds,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }
}

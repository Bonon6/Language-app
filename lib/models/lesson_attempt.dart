import 'package:freezed_annotation/freezed_annotation.dart';
import 'lesson.dart';

part 'lesson_attempt.freezed.dart';
part 'lesson_attempt.g.dart';

@freezed
class LessonAttempt with _$LessonAttempt {
  const factory LessonAttempt({
    required String id,
    required String userId,
    required String lessonId,
    required LessonType lessonType,
    required DateTime startedAt,
    DateTime? completedAt,
    required int durationSeconds,
    double? score,
    Map<String, dynamic>? feedback,
    String? audioRecordingUrl,
    String? transcription,
    @Default(AttemptStatus.inProgress) AttemptStatus status,
    Map<String, dynamic>? metadata,
  }) = _LessonAttempt;

  factory LessonAttempt.fromJson(Map<String, dynamic> json) =>
      _$LessonAttemptFromJson(json);
}

enum AttemptStatus {
  @JsonValue('in_progress')
  inProgress,
  @JsonValue('completed')
  completed,
  @JsonValue('failed')
  failed,
}

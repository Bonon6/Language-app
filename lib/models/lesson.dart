import 'package:freezed_annotation/freezed_annotation.dart';

part 'lesson.freezed.dart';
part 'lesson.g.dart';

@freezed
class Lesson with _$Lesson {
  const factory Lesson({
    required String id,
    required String title,
    required String titleVn,
    required LessonType type,
    required String content,
    required String contentVn,
    String? audioUrl,
    String? audioUrlVn,
    List<String>? imageUrls,
    Map<String, dynamic>? metadata,
    @Default([]) List<LessonSegment> segments,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) = _Lesson;

  factory Lesson.fromJson(Map<String, dynamic> json) => _$LessonFromJson(json);
}

@freezed
class LessonSegment with _$LessonSegment {
  const factory LessonSegment({
    required String textEn,
    required String textVn,
    required int startTime,
    required int endTime,
    String? audioUrl,
  }) = _LessonSegment;

  factory LessonSegment.fromJson(Map<String, dynamic> json) =>
      _$LessonSegmentFromJson(json);
}

enum LessonType {
  @JsonValue('focus')
  focus,
  @JsonValue('speak')
  speak,
  @JsonValue('create')
  create,
}

import 'package:freezed_annotation/freezed_annotation.dart';

part 'artifact.freezed.dart';
part 'artifact.g.dart';

@freezed
class Artifact with _$Artifact {
  const factory Artifact({
    required String id,
    required String userId,
    required String lessonId,
    required ArtifactType type,
    required String title,
    String? description,
    required String storageUrl,
    String? thumbnailUrl,
    Map<String, dynamic>? metadata,
    @Default([]) List<String> tags,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) = _Artifact;

  factory Artifact.fromJson(Map<String, dynamic> json) =>
      _$ArtifactFromJson(json);
}

enum ArtifactType {
  @JsonValue('drawing')
  drawing,
  @JsonValue('audio')
  audio,
  @JsonValue('story')
  story,
  @JsonValue('photo')
  photo,
}

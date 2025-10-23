import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_profile.freezed.dart';
part 'user_profile.g.dart';

@freezed
class UserProfile with _$UserProfile {
  const factory UserProfile({
    required String id,
    required String email,
    String? displayName,
    String? photoUrl,
    required UserRole role,
    String? parentId,
    @Default([]) List<String> childrenIds,
    @Default(0) int totalLessons,
    @Default(0) int totalMinutes,
    @Default(0) int streakDays,
    DateTime? lastActiveAt,
    required DateTime createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? preferences,
  }) = _UserProfile;

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);
}

enum UserRole {
  @JsonValue('student')
  student,
  @JsonValue('parent')
  parent,
  @JsonValue('admin')
  admin,
}

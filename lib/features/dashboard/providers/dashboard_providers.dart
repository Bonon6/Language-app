import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../services/firestore_service.dart';
import '../../../models/user_profile.dart';
import '../../../models/lesson_attempt.dart';
import '../../../models/artifact.dart';

final userProfileProvider = StreamProvider.family<UserProfile?, String>((ref, userId) {
  if (userId.isEmpty) return Stream.value(null);
  return ref.watch(firestoreServiceProvider).watchUserProfile(userId);
});

final recentAttemptsProvider = StreamProvider.family<List<LessonAttempt>, String>((ref, userId) {
  if (userId.isEmpty) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).watchUserLessonAttempts(userId, limit: 10);
});

final userArtifactsProvider = StreamProvider.family<List<Artifact>, String>((ref, userId) {
  if (userId.isEmpty) return Stream.value([]);
  return ref.watch(firestoreServiceProvider).watchUserArtifacts(userId, limit: 20);
});

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/lesson.dart';
import '../models/lesson_attempt.dart';
import '../models/artifact.dart';
import '../models/user_profile.dart';

final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService(firestore: FirebaseFirestore.instance);
});

class FirestoreService {
  final FirebaseFirestore _firestore;

  FirestoreService({required FirebaseFirestore firestore})
      : _firestore = firestore;

  // User Profile
  Future<void> createUserProfile(UserProfile profile) async {
    await _firestore
        .collection('users')
        .doc(profile.id)
        .set(profile.toJson());
  }

  Future<UserProfile?> getUserProfile(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    if (!doc.exists) return null;
    return UserProfile.fromJson(doc.data()!);
  }

  Stream<UserProfile?> watchUserProfile(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      return UserProfile.fromJson(doc.data()!);
    });
  }

  Future<void> updateUserProfile(String userId, Map<String, dynamic> data) async {
    await _firestore.collection('users').doc(userId).update(data);
  }

  // Lessons
  Future<List<Lesson>> getLessons({LessonType? type}) async {
    Query query = _firestore.collection('lessons');

    if (type != null) {
      query = query.where('type', isEqualTo: type.name);
    }

    final snapshot = await query.get();
    return snapshot.docs
        .map((doc) => Lesson.fromJson({...doc.data() as Map<String, dynamic>, 'id': doc.id}))
        .toList();
  }

  Future<Lesson?> getLesson(String lessonId) async {
    final doc = await _firestore.collection('lessons').doc(lessonId).get();
    if (!doc.exists) return null;
    return Lesson.fromJson({...doc.data()!, 'id': doc.id});
  }

  Stream<List<Lesson>> watchLessons({LessonType? type}) {
    Query query = _firestore.collection('lessons');

    if (type != null) {
      query = query.where('type', isEqualTo: type.name);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Lesson.fromJson({...doc.data() as Map<String, dynamic>, 'id': doc.id}))
          .toList();
    });
  }

  // Lesson Attempts
  Future<String> createLessonAttempt(LessonAttempt attempt) async {
    final doc = await _firestore
        .collection('lessonAttempts')
        .add(attempt.toJson());
    return doc.id;
  }

  Future<void> updateLessonAttempt(
    String attemptId,
    Map<String, dynamic> data,
  ) async {
    await _firestore
        .collection('lessonAttempts')
        .doc(attemptId)
        .update(data);
  }

  Future<List<LessonAttempt>> getUserLessonAttempts(
    String userId, {
    int limit = 10,
  }) async {
    final snapshot = await _firestore
        .collection('lessonAttempts')
        .where('userId', isEqualTo: userId)
        .orderBy('startedAt', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs
        .map((doc) => LessonAttempt.fromJson({...doc.data(), 'id': doc.id}))
        .toList();
  }

  Stream<List<LessonAttempt>> watchUserLessonAttempts(
    String userId, {
    int limit = 10,
  }) {
    return _firestore
        .collection('lessonAttempts')
        .where('userId', isEqualTo: userId)
        .orderBy('startedAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => LessonAttempt.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    });
  }

  // Artifacts
  Future<String> createArtifact(Artifact artifact) async {
    final doc = await _firestore.collection('artifacts').add(artifact.toJson());
    return doc.id;
  }

  Future<void> updateArtifact(String artifactId, Map<String, dynamic> data) async {
    await _firestore.collection('artifacts').doc(artifactId).update(data);
  }

  Future<void> deleteArtifact(String artifactId) async {
    await _firestore.collection('artifacts').doc(artifactId).delete();
  }

  Future<List<Artifact>> getUserArtifacts(
    String userId, {
    int limit = 20,
  }) async {
    final snapshot = await _firestore
        .collection('artifacts')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs
        .map((doc) => Artifact.fromJson({...doc.data(), 'id': doc.id}))
        .toList();
  }

  Stream<List<Artifact>> watchUserArtifacts(
    String userId, {
    int limit = 20,
  }) {
    return _firestore
        .collection('artifacts')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Artifact.fromJson({...doc.data(), 'id': doc.id}))
          .toList();
    });
  }

  // Analytics
  Future<Map<String, dynamic>> getUserStats(String userId) async {
    final attempts = await getUserLessonAttempts(userId, limit: 1000);

    final totalLessons = attempts.where((a) => a.status == AttemptStatus.completed).length;
    final totalMinutes = attempts.fold<int>(
      0,
      (sum, attempt) => sum + attempt.durationSeconds,
    ) ~/ 60;

    return {
      'totalLessons': totalLessons,
      'totalMinutes': totalMinutes,
      'averageScore': attempts.isEmpty
          ? 0.0
          : attempts
                  .where((a) => a.score != null)
                  .fold<double>(0, (sum, a) => sum + (a.score ?? 0)) /
              attempts.length,
    };
  }
}

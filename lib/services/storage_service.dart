import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService(storage: FirebaseStorage.instance);
});

class StorageService {
  final FirebaseStorage _storage;

  StorageService({required FirebaseStorage storage}) : _storage = storage;

  Future<String> uploadAudio({
    required String userId,
    required String filePath,
    String? lessonId,
  }) async {
    final file = File(filePath);
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.m4a';
    final path = lessonId != null
        ? 'users/$userId/lessons/$lessonId/audio/$fileName'
        : 'users/$userId/audio/$fileName';

    final ref = _storage.ref().child(path);
    final uploadTask = ref.putFile(file);

    final snapshot = await uploadTask.whenComplete(() {});
    final downloadUrl = await snapshot.ref.getDownloadURL();

    return downloadUrl;
  }

  Future<String> uploadImage({
    required String userId,
    required String filePath,
    String? artifactId,
  }) async {
    final file = File(filePath);
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final path = artifactId != null
        ? 'users/$userId/artifacts/$artifactId/$fileName'
        : 'users/$userId/images/$fileName';

    final ref = _storage.ref().child(path);
    final uploadTask = ref.putFile(file);

    final snapshot = await uploadTask.whenComplete(() {});
    final downloadUrl = await snapshot.ref.getDownloadURL();

    return downloadUrl;
  }

  Future<String> uploadDrawing({
    required String userId,
    required String filePath,
    required String artifactId,
  }) async {
    final file = File(filePath);
    final fileName = 'drawing.png';
    final path = 'users/$userId/artifacts/$artifactId/$fileName';

    final ref = _storage.ref().child(path);
    final uploadTask = ref.putFile(file);

    final snapshot = await uploadTask.whenComplete(() {});
    final downloadUrl = await snapshot.ref.getDownloadURL();

    return downloadUrl;
  }

  Future<void> deleteFile(String url) async {
    try {
      final ref = _storage.refFromURL(url);
      await ref.delete();
    } catch (e) {
      // Handle error or log
      print('Error deleting file: $e');
    }
  }

  Future<List<String>> listUserFiles(String userId, String folder) async {
    final ref = _storage.ref().child('users/$userId/$folder');
    final result = await ref.listAll();

    final urls = await Future.wait(
      result.items.map((item) => item.getDownloadURL()),
    );

    return urls;
  }
}

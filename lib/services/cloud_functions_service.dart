import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final cloudFunctionsServiceProvider = Provider<CloudFunctionsService>((ref) {
  return CloudFunctionsService(functions: FirebaseFunctions.instance);
});

class CloudFunctionsService {
  final FirebaseFunctions _functions;

  CloudFunctionsService({required FirebaseFunctions functions})
      : _functions = functions;

  Future<Map<String, dynamic>> generateLesson({
    required String lessonType,
    required String topic,
    String? difficulty,
  }) async {
    try {
      final callable = _functions.httpsCallable('generateLesson');
      final result = await callable.call({
        'lessonType': lessonType,
        'topic': topic,
        'difficulty': difficulty ?? 'beginner',
      });

      return Map<String, dynamic>.from(result.data);
    } catch (e) {
      throw Exception('Failed to generate lesson: $e');
    }
  }

  Future<Map<String, dynamic>> chatReply({
    required String message,
    required String context,
    List<Map<String, String>>? history,
  }) async {
    try {
      final callable = _functions.httpsCallable('chatReply');
      final result = await callable.call({
        'message': message,
        'context': context,
        'history': history ?? [],
      });

      return Map<String, dynamic>.from(result.data);
    } catch (e) {
      throw Exception('Failed to get chat reply: $e');
    }
  }

  Future<Map<String, dynamic>> transcribeAudio({
    required String audioUrl,
    String? language,
  }) async {
    try {
      final callable = _functions.httpsCallable('transcribeAudio');
      final result = await callable.call({
        'audioUrl': audioUrl,
        'language': language ?? 'en',
      });

      return Map<String, dynamic>.from(result.data);
    } catch (e) {
      throw Exception('Failed to transcribe audio: $e');
    }
  }

  Future<Map<String, dynamic>> gradePronunciation({
    required String audioUrl,
    required String expectedText,
    required String language,
  }) async {
    try {
      final callable = _functions.httpsCallable('gradePronunciation');
      final result = await callable.call({
        'audioUrl': audioUrl,
        'expectedText': expectedText,
        'language': language,
      });

      return Map<String, dynamic>.from(result.data);
    } catch (e) {
      throw Exception('Failed to grade pronunciation: $e');
    }
  }

  Future<Map<String, dynamic>> ttsSynthesize({
    required String text,
    required String language,
    String? voice,
  }) async {
    try {
      final callable = _functions.httpsCallable('ttsSynthesize');
      final result = await callable.call({
        'text': text,
        'language': language,
        'voice': voice,
      });

      return Map<String, dynamic>.from(result.data);
    } catch (e) {
      throw Exception('Failed to synthesize speech: $e');
    }
  }
}

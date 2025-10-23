import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/lesson.dart';

// Mock lesson provider - Replace with actual Firestore data
final currentFocusLessonProvider = FutureProvider<Lesson>((ref) async {
  // Mock data for demonstration
  await Future.delayed(const Duration(seconds: 1));

  return Lesson(
    id: 'lesson_1',
    title: 'The Little Explorer',
    titleVn: 'Nhà Thám Hiểm Nhỏ',
    type: LessonType.focus,
    content: 'Once upon a time, there was a curious little girl named Mai...',
    contentVn: 'Ngày xửa ngày xưa, có một cô bé hiếu kỳ tên Mai...',
    audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
    segments: [
      const LessonSegment(
        textEn: 'Once upon a time, there was a curious little girl named Mai.',
        textVn: 'Ngày xửa ngày xưa, có một cô bé hiếu kỳ tên Mai.',
        startTime: 0,
        endTime: 5000,
      ),
      const LessonSegment(
        textEn: 'She loved to explore the world around her.',
        textVn: 'Cô bé thích khám phá thế giới xung quanh mình.',
        startTime: 5000,
        endTime: 10000,
      ),
      const LessonSegment(
        textEn: 'Every day was a new adventure for Mai.',
        textVn: 'Mỗi ngày là một cuộc phiêu lưu mới cho Mai.',
        startTime: 10000,
        endTime: 15000,
      ),
    ],
    createdAt: DateTime.now(),
  );
});

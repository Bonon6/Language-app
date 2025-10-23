import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/lesson.dart';
import '../../../services/cloud_functions_service.dart';
import '../../../services/firestore_service.dart';
import '../../../services/auth_service.dart';

class FocusScreen extends ConsumerStatefulWidget {
  final String? lessonId;

  const FocusScreen({super.key, this.lessonId});

  @override
  ConsumerState<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends ConsumerState<FocusScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  bool _showTranslation = false;
  int _currentSegmentIndex = 0;
  bool _isGeneratingLesson = false;
  Lesson? _currentLesson;
  String? _error;
  String? _selectedWord;

  @override
  void initState() {
    super.initState();
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
      }
    });
    _loadLesson();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _loadLesson() async {
    if (widget.lessonId != null) {
      try {
        final firestoreService = ref.read(firestoreServiceProvider);
        final lesson = await firestoreService.getLesson(widget.lessonId!);
        if (mounted && lesson != null) {
          setState(() {
            _currentLesson = lesson;
            _error = null;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() => _error = e.toString());
        }
      }
    }
  }

  Future<void> _generateNewLesson() async {
    setState(() {
      _isGeneratingLesson = true;
      _error = null;
    });

    try {
      final functionsService = ref.read(cloudFunctionsServiceProvider);
      final result = await functionsService.generateLesson(
        lessonType: 'focus',
        topic: 'greetings', // TODO: Make this configurable
        difficulty: '7-9',
      );

      if (result['success'] == true && result['lessonId'] != null) {
        // Reload the lesson from Firestore
        final firestoreService = ref.read(firestoreServiceProvider);
        final lesson = await firestoreService.getLesson(result['lessonId']);

        if (mounted && lesson != null) {
          setState(() {
            _currentLesson = lesson;
            _isGeneratingLesson = false;
            _currentSegmentIndex = 0;
          });

          // Log analytics event
          debugPrint('Analytics: lesson_generated - ${lesson.id}');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to generate lesson: $e';
          _isGeneratingLesson = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            action: SnackBarAction(
              label: 'Retry',
              onPressed: _generateNewLesson,
            ),
          ),
        );
      }
    }
  }

  Future<void> _togglePlayPause(String? audioUrl) async {
    if (audioUrl == null) return;

    if (_isPlaying) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play(UrlSource(audioUrl));
    }
  }

  void _showVocabTooltip(String word, BuildContext context) {
    // TODO: Look up word in lesson.vocab
    setState(() => _selectedWord = word);

    // Show modal bottom sheet with vocab details
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              word,
              style: AppTheme.heading2,
            ),
            const SizedBox(height: 16),
            Text(
              'Bilingual definition goes here',
              style: AppTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.focusBlock),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: _isGeneratingLesson ? null : _generateNewLesson,
            tooltip: 'New Lesson',
          ),
        ],
      ),
      body: _buildBody(l10n),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isGeneratingLesson) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text('Generating lesson...', style: AppTheme.bodyLarge),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: AppTheme.errorColor),
            const SizedBox(height: 16),
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _generateNewLesson,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_currentLesson == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.library_books, size: 64, color: AppTheme.focusColor),
            const SizedBox(height: 16),
            Text('No lesson loaded', style: AppTheme.heading3),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _generateNewLesson,
              icon: const Icon(Icons.add),
              label: const Text('Generate New Lesson'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.focusColor,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    return _buildLessonContent(l10n, _currentLesson!);
  }

  Widget _buildLessonContent(AppLocalizations l10n, Lesson lesson) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: AppTheme.focusGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Icon(Icons.headphones, size: 64, color: Colors.white),
                const SizedBox(height: 16),
                Text(
                  lesson.title,
                  style: AppTheme.heading2.copyWith(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  lesson.titleVn,
                  style: AppTheme.heading3.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Audio Controls
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(l10n.listenToStory, style: AppTheme.heading3),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.skip_previous),
                      iconSize: 40,
                      onPressed: _currentSegmentIndex > 0
                          ? () => setState(() => _currentSegmentIndex--)
                          : null,
                    ),
                    const SizedBox(width: 20),
                    Container(
                      decoration: const BoxDecoration(
                        color: AppTheme.focusColor,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                        iconSize: 48,
                        color: Colors.white,
                        onPressed: () => _togglePlayPause(lesson.audioUrl),
                      ),
                    ),
                    const SizedBox(width: 20),
                    IconButton(
                      icon: const Icon(Icons.skip_next),
                      iconSize: 40,
                      onPressed: _currentSegmentIndex < lesson.segments.length - 1
                          ? () => setState(() => _currentSegmentIndex++)
                          : null,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Story Content with Language Toggle
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Segment ${_currentSegmentIndex + 1}/${lesson.segments.length}',
                      style: AppTheme.bodySmall,
                    ),
                    Row(
                      children: [
                        Text('EN', style: AppTheme.bodySmall),
                        Switch(
                          value: _showTranslation,
                          onChanged: (value) => setState(() => _showTranslation = value),
                        ),
                        Text('VI', style: AppTheme.bodySmall),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (lesson.segments.isNotEmpty) ...[
                  _buildClickableText(
                    lesson.segments[_currentSegmentIndex].textEn,
                    AppTheme.bodyLarge.copyWith(height: 1.6),
                  ),
                  if (_showTranslation) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.focusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        lesson.segments[_currentSegmentIndex].textVn,
                        style: AppTheme.bodyLarge.copyWith(
                          height: 1.6,
                          color: AppTheme.focusColor,
                        ),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Complete Button
          ElevatedButton(
            onPressed: () {
              // Mark lesson as complete
              debugPrint('Analytics: lesson_completed - ${lesson.id}');
              context.pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.successColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(l10n.completed),
          ),
        ],
      ),
    );
  }

  Widget _buildClickableText(String text, TextStyle style) {
    final words = text.split(' ');
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: words.map((word) {
        return GestureDetector(
          onTap: () => _showVocabTooltip(word, context),
          child: Text(
            '$word ',
            style: style.copyWith(
              decoration: TextDecoration.underline,
              decorationStyle: TextDecorationStyle.dotted,
            ),
          ),
        );
      }).toList(),
    );
  }
}

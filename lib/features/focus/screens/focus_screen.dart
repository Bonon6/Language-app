import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/lesson.dart';
import '../providers/focus_providers.dart';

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
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _togglePlayPause(String? audioUrl) async {
    if (audioUrl == null) return;

    if (_isPlaying) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play(UrlSource(audioUrl));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final lessonAsync = ref.watch(currentFocusLessonProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.focusBlock),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: lessonAsync.when(
        data: (lesson) => _buildLessonContent(context, l10n, lesson),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: AppTheme.errorColor),
              const SizedBox(height: 16),
              Text('${l10n.error}: $error'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLessonContent(BuildContext context, AppLocalizations l10n, Lesson lesson) {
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
                          ? () {
                              setState(() => _currentSegmentIndex--);
                            }
                          : null,
                    ),
                    const SizedBox(width: 20),
                    Container(
                      decoration: BoxDecoration(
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
                          ? () {
                              setState(() => _currentSegmentIndex++);
                            }
                          : null,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Story Content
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
                    Switch(
                      value: _showTranslation,
                      onChanged: (value) {
                        setState(() => _showTranslation = value);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (lesson.segments.isNotEmpty) ...[
                  Text(
                    lesson.segments[_currentSegmentIndex].textEn,
                    style: AppTheme.bodyLarge.copyWith(height: 1.6),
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
                ] else ...[
                  Text(lesson.content, style: AppTheme.bodyLarge.copyWith(height: 1.6)),
                  if (_showTranslation) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.focusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        lesson.contentVn,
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
}

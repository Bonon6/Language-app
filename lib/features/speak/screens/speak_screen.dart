import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../services/storage_service.dart';
import '../../../services/cloud_functions_service.dart';
import '../../../services/auth_service.dart';

class SpeakScreen extends ConsumerStatefulWidget {
  final String? lessonId;

  const SpeakScreen({super.key, this.lessonId});

  @override
  ConsumerState<SpeakScreen> createState() => _SpeakScreenState();
}

class _SpeakScreenState extends ConsumerState<SpeakScreen> {
  final AudioRecorder _recorder = AudioRecorder();
  bool _isRecording = false;
  bool _isProcessing = false;
  String? _recordingPath;
  Map<String, dynamic>? _feedback;

  @override
  void dispose() {
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _requestPermission() async {
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.microphonePermissionRequired),
            action: SnackBarAction(
              label: AppLocalizations.of(context)!.grantPermission,
              onPressed: () => openAppSettings(),
            ),
          ),
        );
      }
    }
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      await _stopRecording();
    } else {
      await _startRecording();
    }
  }

  Future<void> _startRecording() async {
    final hasPermission = await Permission.microphone.isGranted;
    if (!hasPermission) {
      await _requestPermission();
      return;
    }

    final dir = await getApplicationDocumentsDirectory();
    final path = '${dir.path}/recording_${DateTime.now().millisecondsSinceEpoch}.m4a';

    await _recorder.start(
      const RecordConfig(encoder: AudioEncoder.aacLc),
      path: path,
    );

    setState(() {
      _isRecording = true;
      _recordingPath = path;
      _feedback = null;
    });
  }

  Future<void> _stopRecording() async {
    await _recorder.stop();
    setState(() => _isRecording = false);
  }

  Future<void> _submitRecording() async {
    if (_recordingPath == null) return;

    setState(() => _isProcessing = true);

    try {
      final user = ref.read(authStateProvider).value;
      if (user == null) throw Exception('User not authenticated');

      // Upload to Firebase Storage
      final storageService = ref.read(storageServiceProvider);
      final audioUrl = await storageService.uploadAudio(
        userId: user.uid,
        filePath: _recordingPath!,
        lessonId: widget.lessonId,
      );

      // Call Cloud Function to grade pronunciation
      final functionsService = ref.read(cloudFunctionsServiceProvider);
      final result = await functionsService.gradePronunciation(
        audioUrl: audioUrl,
        expectedText: 'Hello, my name is Mai. I am learning English.',
        language: 'en',
      );

      setState(() {
        _feedback = result;
        _isProcessing = false;
      });

      // Clean up local file
      final file = File(_recordingPath!);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      setState(() => _isProcessing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.synthesisBlock),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppTheme.synthesisGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const Icon(Icons.mic, size: 64, color: Colors.white),
                  const SizedBox(height: 16),
                  Text(
                    l10n.yourTurn,
                    style: AppTheme.heading2.copyWith(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Practice Prompt
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.recordYourVoice, style: AppTheme.heading3),
                  const SizedBox(height: 16),
                  const Text(
                    'Try saying: "Hello, my name is Mai. I am learning English."',
                    style: AppTheme.bodyLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Hãy nói: "Xin chào, tên tôi là Mai. Tôi đang học tiếng Anh."',
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.synthesisColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Recording Controls
            Center(
              child: Column(
                children: [
                  // Record Button
                  GestureDetector(
                    onTap: _isProcessing ? null : _toggleRecording,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: _isRecording
                            ? AppTheme.errorColor
                            : AppTheme.synthesisColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          if (_isRecording)
                            BoxShadow(
                              color: AppTheme.errorColor.withOpacity(0.5),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                        ],
                      ),
                      child: Icon(
                        _isRecording ? Icons.stop : Icons.mic,
                        size: 60,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _isRecording ? l10n.stopRecording : l10n.tapToRecord,
                    style: AppTheme.bodyLarge,
                  ),
                  if (_isRecording) ...[
                    const SizedBox(height: 8),
                    const Icon(Icons.graphic_eq, color: AppTheme.errorColor),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Submit Button
            if (_recordingPath != null && !_isRecording) ...[
              ElevatedButton(
                onPressed: _isProcessing ? null : _submitRecording,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.synthesisColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isProcessing
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(l10n.processing),
                        ],
                      )
                    : Text(l10n.submit),
              ),
              const SizedBox(height: 16),
            ],

            // Feedback
            if (_feedback != null) ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.successColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.successColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.check_circle, color: AppTheme.successColor),
                        const SizedBox(width: 8),
                        Text(l10n.greatJob, style: AppTheme.heading3),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text('${l10n.score}: ${_feedback!['score'] ?? 'N/A'}'),
                    const SizedBox(height: 8),
                    Text('${l10n.feedback}: ${_feedback!['feedback'] ?? 'Good job!'}'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _feedback = null;
                          _recordingPath = null;
                        });
                      },
                      child: Text(l10n.tryAgain),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

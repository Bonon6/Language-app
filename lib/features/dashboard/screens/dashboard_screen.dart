import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../services/auth_service.dart';
import '../../../services/firestore_service.dart';
import '../providers/dashboard_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(authStateProvider).value;
    final userProfile = ref.watch(userProfileProvider(user?.uid ?? ''));
    final recentAttempts = ref.watch(recentAttemptsProvider(user?.uid ?? ''));
    final userArtifacts = ref.watch(userArtifactsProvider(user?.uid ?? ''));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.parentDashboard),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Profile Card
            userProfile.when(
              data: (profile) => profile != null
                  ? _buildProfileCard(context, l10n, profile.displayName ?? 'Student')
                  : const SizedBox(),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => const SizedBox(),
            ),
            const SizedBox(height: 24),

            // Progress Overview
            Text(l10n.progressOverview, style: AppTheme.heading2),
            const SizedBox(height: 16),
            _buildStatsGrid(context, l10n, userProfile),
            const SizedBox(height: 24),

            // Recent Activity
            Text(l10n.recentActivity, style: AppTheme.heading2),
            const SizedBox(height: 16),
            recentAttempts.when(
              data: (attempts) => attempts.isEmpty
                  ? _buildEmptyState(l10n.noDataAvailable)
                  : Column(
                      children: attempts
                          .take(5)
                          .map((attempt) => _buildActivityCard(context, l10n, attempt))
                          .toList(),
                    ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Text('${l10n.error}: $error'),
            ),
            const SizedBox(height: 24),

            // Artifacts Gallery
            Text(l10n.artifacts, style: AppTheme.heading2),
            const SizedBox(height: 16),
            userArtifacts.when(
              data: (artifacts) => artifacts.isEmpty
                  ? _buildEmptyState(l10n.noDataAvailable)
                  : GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: artifacts.length,
                      itemBuilder: (context, index) {
                        final artifact = artifacts[index];
                        return _buildArtifactCard(context, artifact);
                      },
                    ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Text('${l10n.error}: $error'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context, AppLocalizations l10n, String name) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 40,
            backgroundColor: Colors.white,
            child: Icon(Icons.person, size: 40, color: AppTheme.primaryColor),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppTheme.heading2.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.welcome,
                  style: AppTheme.bodyMedium.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, AppLocalizations l10n, AsyncValue userProfile) {
    return userProfile.when(
      data: (profile) {
        final totalLessons = profile?.totalLessons ?? 0;
        final totalMinutes = profile?.totalMinutes ?? 0;
        final streakDays = profile?.streakDays ?? 0;

        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                l10n.totalLessons,
                totalLessons.toString(),
                Icons.school,
                AppTheme.focusColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                l10n.totalMinutes,
                totalMinutes.toString(),
                Icons.access_time,
                AppTheme.synthesisColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                l10n.streakDays,
                streakDays.toString(),
                Icons.local_fire_department,
                AppTheme.creativeColor,
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => const SizedBox(),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppTheme.heading2.copyWith(color: color),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTheme.bodySmall,
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
        ],
      ),
    );
  }

  Widget _buildActivityCard(BuildContext context, AppLocalizations l10n, dynamic attempt) {
    IconData icon;
    Color color;

    switch (attempt.lessonType.name) {
      case 'focus':
        icon = Icons.headphones;
        color = AppTheme.focusColor;
        break;
      case 'speak':
        icon = Icons.mic;
        color = AppTheme.synthesisColor;
        break;
      case 'create':
        icon = Icons.brush;
        color = AppTheme.creativeColor;
        break;
      default:
        icon = Icons.school;
        color = AppTheme.primaryColor;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attempt.lessonType.name.toUpperCase(),
                  style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  '${(attempt.durationSeconds / 60).toStringAsFixed(0)} ${l10n.minutes}',
                  style: AppTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (attempt.score != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.successColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${(attempt.score * 100).toStringAsFixed(0)}%',
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.successColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildArtifactCard(BuildContext context, dynamic artifact) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.creativeColor.withOpacity(0.1),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Icon(
                artifact.type == ArtifactType.drawing ? Icons.brush : Icons.mic,
                size: 48,
                color: AppTheme.creativeColor,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              artifact.title,
              style: AppTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.inbox, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              message,
              style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondaryColor),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../services/auth_service.dart';
import '../widgets/mission_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(authStateProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.dashboard),
            onPressed: () => context.push('/dashboard'),
            tooltip: l10n.parentDashboard,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authServiceProvider).signOut();
            },
            tooltip: l10n.signOut,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Section
              Text(
                '${l10n.welcome}, ${user?.displayName?.split(' ').first ?? 'Student'}!',
                style: AppTheme.heading1,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.todaysMission,
                style: AppTheme.heading2.copyWith(
                  color: AppTheme.textSecondaryColor,
                ),
              ),
              const SizedBox(height: 32),

              // Today's Timer
              _buildTimerCard(l10n),
              const SizedBox(height: 32),

              // Mission Cards
              MissionCard(
                title: l10n.focusBlock,
                description: l10n.focusBlockDescription,
                icon: Icons.headphones,
                gradient: AppTheme.focusGradient,
                onTap: () => context.push('/focus'),
              ),
              const SizedBox(height: 16),

              MissionCard(
                title: l10n.synthesisBlock,
                description: l10n.synthesisBlockDescription,
                icon: Icons.mic,
                gradient: AppTheme.synthesisGradient,
                onTap: () => context.push('/speak'),
              ),
              const SizedBox(height: 16),

              MissionCard(
                title: l10n.creativeLoop,
                description: l10n.creativeLoopDescription,
                icon: Icons.brush,
                gradient: AppTheme.creativeGradient,
                onTap: () => context.push('/create'),
              ),
              const SizedBox(height: 32),

              // Quick Stats
              _buildQuickStats(l10n),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimerCard(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            l10n.todaysProgress,
            style: AppTheme.heading3.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildTimeStat('0', '40', '${l10n.minutes}\n${l10n.completed}'),
              Container(
                height: 60,
                width: 1,
                color: Colors.white.withOpacity(0.3),
              ),
              _buildTimeStat('120', '120', '${l10n.minutes}\n${l10n.todaysMission}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeStat(String value, String total, String label) {
    return Column(
      children: [
        Text(
          '$value/$total',
          style: AppTheme.heading1.copyWith(
            color: Colors.white,
            fontSize: 28,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTheme.bodySmall.copyWith(
            color: Colors.white.withOpacity(0.9),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildQuickStats(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(Icons.school, '0', l10n.totalLessons),
          _buildStatItem(Icons.local_fire_department, '0', l10n.streakDays),
          _buildStatItem(Icons.emoji_events, '0', l10n.artifacts),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.primaryColor, size: 32),
        const SizedBox(height: 8),
        Text(value, style: AppTheme.heading2),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

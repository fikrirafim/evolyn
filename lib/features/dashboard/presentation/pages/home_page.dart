
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/cloud_functions_services.dart';

import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../activities/presentation/providers/activity_providers.dart';

import '../providers/dashboard_providers.dart';
import '../widgets/welcome_header.dart';
import '../widgets/progression_card.dart';
import '../widgets/stats_card.dart';
import '../widgets/daily_progress_card.dart';
import '../widgets/upcoming_activities.dart';

String _getTodayDateKey() {
  final now = DateTime.now();

  final year = now.year.toString().padLeft(4, '0');
  final month = now.month.toString().padLeft(2, '0');
  final day = now.day.toString().padLeft(2, '0');

  return '$year-$month-$day';
}

class HomePage extends ConsumerStatefulWidget {
  final VoidCallback? onProfileTap;
  final VoidCallback? onActivityTap;

  const HomePage({
    super.key,
    this.onProfileTap,
    this.onActivityTap,
  });

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  bool _isEvaluating = false;

  Future<void> _evaluateDiscipline() async {
    if (_isEvaluating) return;

    setState(() {
      _isEvaluating = true;
    });

    try {
      final service = CloudFunctionsService();

      final result = await service.evaluateUserDiscipline();

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Discipline Evaluation Result'),
            content: SingleChildScrollView(
              child: SelectableText(result.toString()),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Close'),
              ),
            ],
          );
        },
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengevaluasi Discipline Score: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isEvaluating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).value;
    final progressionAsync = ref.watch(progressionProvider);
    final activityOccurrencesAsync = ref.watch(activityOccurrencesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Evolyn'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WelcomeHeader(
              displayName: user?.displayName ?? 'Player',
              onProfileTap: widget.onProfileTap ?? () {},
            ),

            const SizedBox(height: 20),

            progressionAsync.when(
              data: (progression) {
                if (progression == null) {
                  return const Text(
                    'Progression data belum tersedia.',
                    style: TextStyle(color: Colors.white),
                  );
                }

                return Column(
                  children: [
                    ProgressionCard(
                      level: progression.level,
                      totalExp: progression.totalExp,
                    ),
                    const SizedBox(height: 20),
                    StatsCard(
                      rank: progression.rank ?? 'Unranked',
                      disciplineScore: progression.disciplineScore,
                      currentStreak: progression.currentStreak,
                    ),
                  ],
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (error, stackTrace) => Text(
                'Gagal memuat progression: $error',
                style: const TextStyle(color: Colors.redAccent),
              ),
            ),

            const SizedBox(height: 16),

            // Tombol sementara untuk pengujian Discipline Score.
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _isEvaluating ? null : _evaluateDiscipline,
                icon: _isEvaluating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.analytics_outlined),
                label: Text(
                  _isEvaluating
                      ? 'Evaluating...'
                      : 'Test Evaluate Discipline Score',
                ),
              ),
            ),

            const SizedBox(height: 24),

            activityOccurrencesAsync.when(
              data: (occurrences) {
                final todayKey = _getTodayDateKey();

                final todayOccurrences = occurrences
                    .where(
                      (occurrence) =>
                          occurrence.scheduledDate == todayKey,
                    )
                    .toList();

                final completedCount = todayOccurrences
                    .where((occurrence) => occurrence.isCompleted)
                    .length;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DailyProgressCard(
                      completedCount: completedCount,
                      totalCount: todayOccurrences.length,
                    ),

                    const SizedBox(height: 24),

                    UpcomingActivities(
                      occurrences: occurrences,
                      onSeeAll: widget.onActivityTap,
                    ),
                  ],
                );
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, stackTrace) => Text(
                'Failed to load activities: $error',
                style: const TextStyle(color: Colors.redAccent),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

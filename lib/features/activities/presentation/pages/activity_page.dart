import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:evolyn/core/services/cloud_functions_services.dart';

import '../../domain/models/activity.dart';
import '../../domain/models/activity_occurrence.dart';
import '../providers/activity_providers.dart';
import 'add_activity_page.dart';
import 'activity_detail_page.dart';

class ActivityPage extends ConsumerStatefulWidget {
  const ActivityPage({super.key});

  @override
  ConsumerState<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends ConsumerState<ActivityPage> {
  final Set<String> _completingIds = {};

  String _todayDateKey() {
    final now = DateTime.now();

    return '${now.year}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  String _difficultyLabel(ActivityDifficulty difficulty) {
    switch (difficulty) {
      case ActivityDifficulty.easy:
        return 'Easy';
      case ActivityDifficulty.medium:
        return 'Medium';
      case ActivityDifficulty.hard:
        return 'Hard';
    }
  }

  Color _difficultyColor(ActivityDifficulty difficulty) {
    switch (difficulty) {
      case ActivityDifficulty.easy:
        return Colors.greenAccent;
      case ActivityDifficulty.medium:
        return Colors.orangeAccent;
      case ActivityDifficulty.hard:
        return Colors.redAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final activitiesAsync = ref.watch(activitiesProvider);
    final occurrencesAsync = ref.watch(activityOccurrencesProvider);

    final today = _todayDateKey();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Activities'),
        automaticallyImplyLeading: false,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddActivityPage()),
          );
        },
        backgroundColor: const Color(0xFFA68AF0),
        icon: const Icon(Icons.add),
        label: const Text('Add Activity'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(activityOccurrencesProvider);
          ref.invalidate(activitiesProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TODAY'S ACTIVITIES
              const Text(
                "Today's Activities",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Aktivitas yang perlu kamu selesaikan hari ini.',
                style: TextStyle(color: Colors.white60),
              ),
              const SizedBox(height: 16),

              occurrencesAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (error, stackTrace) =>
                    _buildErrorMessage('Gagal memuat jadwal: $error'),
                data: (occurrences) {
                  final todayOccurrences = occurrences
                      .where((item) => item.scheduledDate == today)
                      .toList();

                  if (todayOccurrences.isEmpty) {
                    return _buildEmptyMessage(
                      icon: Icons.event_available,
                      message: 'Tidak ada aktivitas untuk hari ini.',
                      subtitle: 'Nikmati waktu istirahatmu!',
                    );
                  }

                  return Column(
                    children: todayOccurrences.map((occurrence) {
                      return _buildOccurrenceCard(occurrence);
                    }).toList(),
                  );
                },
              ),

              const SizedBox(height: 32),

              // MY ACTIVITIES
              const Text(
                'My Activities',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Kelola aktivitas yang sudah kamu buat.',
                style: TextStyle(color: Colors.white60),
              ),
              const SizedBox(height: 16),

              activitiesAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (error, stackTrace) =>
                    _buildErrorMessage('Gagal memuat aktivitas: $error'),
                data: (activities) {
                  if (activities.isEmpty) {
                    return _buildEmptyMessage(
                      icon: Icons.event_note,
                      message: 'Belum ada aktivitas.',
                      subtitle: 'Buat aktivitas pertamamu!',
                    );
                  }

                  return Column(
                    children: activities.map((activity) {
                      return _buildActivityCard(activity);
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // OCCURRENCE CARD
  Widget _buildOccurrenceCard(ActivityOccurrence occurrence) {
    final isCompleting = _completingIds.contains(occurrence.id);
    final isCompleted = occurrence.isCompleted;

    return Card(
      color: const Color(0xFF252A3B),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isCompleted
              ? Colors.greenAccent.withValues(alpha: 0.3)
              : Colors.white10,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    occurrence.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Icon(Icons.bolt, color: Color(0xFFE5B85C)),
                Text(
                  '+${occurrence.expReward} EXP',
                  style: const TextStyle(
                    color: Color(0xFFE5B85C),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildTag(occurrence.category),
                _buildTag(
                  occurrence.difficulty.toUpperCase(),
                  color: occurrence.difficulty == 'hard'
                      ? Colors.redAccent
                      : occurrence.difficulty == 'medium'
                      ? Colors.orangeAccent
                      : Colors.greenAccent,
                ),
                _buildTag(
                  isCompleted ? 'Completed' : 'Pending',
                  color: isCompleted ? Colors.greenAccent : Colors.orangeAccent,
                ),
              ],
            ),
            if (occurrence.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                occurrence.description,
                style: const TextStyle(color: Colors.white70, height: 1.4),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isCompleted || isCompleting
                    ? null
                    : () => _completeActivity(occurrence),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isCompleted
                      ? Colors.green.withValues(alpha: 0.2)
                      : const Color(0xFFA68AF0),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: isCompleted
                      ? Colors.green.withValues(alpha: 0.2)
                      : Colors.white12,
                ),
                icon: isCompleting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        isCompleted
                            ? Icons.check_circle
                            : Icons.check_circle_outline,
                      ),
                label: Text(
                  isCompleting
                      ? 'Processing...'
                      : isCompleted
                      ? 'Completed'
                      : 'Complete Activity',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // COMPLETE ACTIVITY
  Future<void> _completeActivity(ActivityOccurrence occurrence) async {
    if (_completingIds.contains(occurrence.id) || occurrence.isCompleted) {
      return;
    }

    setState(() {
      _completingIds.add(occurrence.id);
    });

    try {
      final result = await CloudFunctionsService().completeActivity(
        occurrence.id,
      );

      if (!mounted) return;

      final alreadyCompleted = result['alreadyCompleted'] == true;

      final expEarned = (result['expEarned'] as num?)?.toInt() ?? 0;

      final message = alreadyCompleted
          ? 'Aktivitas ini sudah pernah diselesaikan.'
          : 'Aktivitas selesai! Kamu mendapatkan $expEarned EXP.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: alreadyCompleted
              ? Colors.orange.shade800
              : Colors.green.shade700,
        ),
      );

      // Provider akan menerima perubahan status secara realtime.
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyelesaikan aktivitas: $error'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _completingIds.remove(occurrence.id);
        });
      }
    }
  }

  // ACTIVITY CARD
  Widget _buildActivityCard(Activity activity) {
    return Card(
      color: const Color(0xFF252A3B),
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ActivityDetailPage(activity: activity),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      activity.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Icon(
                    activity.isActive ? Icons.check_circle : Icons.pause_circle,
                    color: activity.isActive
                        ? Colors.greenAccent
                        : Colors.white38,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildTag(activity.category),
                  _buildTag(
                    _difficultyLabel(activity.difficulty),
                    color: _difficultyColor(activity.difficulty),
                  ),
                  _buildTag(
                    activity.scheduleType == ActivityScheduleType.once
                        ? 'Once'
                        : 'Weekly',
                  ),
                ],
              ),
              if (activity.description.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  activity.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, height: 1.4),
                ),
              ],
              const SizedBox(height: 8),
              const Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'View Details →',
                  style: TextStyle(
                    color: Color(0xFFA68AF0),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTag(String label, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: (color ?? Colors.white70).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: color ?? Colors.white70, fontSize: 12),
      ),
    );
  }

  Widget _buildEmptyMessage({
    required IconData icon,
    required String message,
    required String subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF252A3B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, size: 42, color: Colors.white38),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white60),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorMessage(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF252A3B),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(message, style: const TextStyle(color: Colors.redAccent)),
    );
  }
}

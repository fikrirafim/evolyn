import 'package:flutter/material.dart';

import '../../domain/models/activity.dart';
import 'edit_activity_page.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/activity_providers.dart';

class ActivityDetailPage extends ConsumerWidget {
  final Activity activity;

  const ActivityDetailPage({super.key, required this.activity});

  String get _difficultyLabel {
    switch (activity.difficulty) {
      case ActivityDifficulty.easy:
        return 'Easy';
      case ActivityDifficulty.medium:
        return 'Medium';
      case ActivityDifficulty.hard:
        return 'Hard';
    }
  }

  int get _expReward {
    switch (activity.difficulty) {
      case ActivityDifficulty.easy:
        return 10;
      case ActivityDifficulty.medium:
        return 20;
      case ActivityDifficulty.hard:
        return 30;
    }
  }

  Color get _difficultyColor {
    switch (activity.difficulty) {
      case ActivityDifficulty.easy:
        return Colors.greenAccent;
      case ActivityDifficulty.medium:
        return Colors.orangeAccent;
      case ActivityDifficulty.hard:
        return Colors.redAccent;
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '-';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String get _scheduleLabel {
    if (activity.scheduleType == ActivityScheduleType.once) {
      return 'Once';
    }

    return 'Weekly';
  }

  String get _weekdaysLabel {
    const dayNames = {
      1: 'Monday',
      2: 'Tuesday',
      3: 'Wednesday',
      4: 'Thursday',
      5: 'Friday',
      6: 'Saturday',
      7: 'Sunday',
    };

    if (activity.weekdays.isEmpty) return '-';

    return activity.weekdays
        .map((day) => dayNames[day] ?? 'Unknown')
        .join(', ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity Detail'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit Activity',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditActivityPage(activity: activity),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.archive_outlined, color: Colors.redAccent),
            tooltip: 'Deactivate Activity',
            onPressed: () {
              _deactivateActivity(context, ref);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Activity Header
            Text(
              activity.title,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 12),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildTag(activity.category),
                _buildTag(_difficultyLabel, color: _difficultyColor),
                _buildTag(
                  activity.isActive ? 'Active' : 'Inactive',
                  color: activity.isActive
                      ? Colors.greenAccent
                      : Colors.white38,
                ),
              ],
            ),

            const SizedBox(height: 28),

            // EXP Information
            _buildSection(
              title: 'EXP Reward',
              child: Row(
                children: [
                  const Icon(Icons.bolt, color: Color(0xFFE5B85C), size: 32),
                  const SizedBox(width: 12),
                  Text(
                    '$_expReward EXP',
                    style: const TextStyle(
                      color: Color(0xFFE5B85C),
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Description
            _buildSection(
              title: 'Description',
              child: Text(
                activity.description.isEmpty
                    ? 'No description provided.'
                    : activity.description,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Schedule Information
            _buildSection(
              title: 'Schedule Information',
              child: Column(
                children: [
                  _buildInfoRow('Schedule Type', _scheduleLabel),
                  if (activity.scheduleType == ActivityScheduleType.once)
                    _buildInfoRow(
                      'Activity Date',
                      _formatDate(activity.scheduledDate),
                    ),
                  if (activity.scheduleType == ActivityScheduleType.weekly)
                    _buildInfoRow('Activity Days', _weekdaysLabel),
                  _buildInfoRow('Start Date', _formatDate(activity.startDate)),
                  _buildInfoRow('End Date', _formatDate(activity.endDate)),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Linked Goals
            _buildSection(
              title: 'Linked Goals',
              child: Text(
                activity.linkedGoalIds.isEmpty
                    ? 'No goals linked yet.'
                    : '${activity.linkedGoalIds.length} goal(s) linked',
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF252A3B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(color: Colors.white54)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String label, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: (color ?? Colors.white70).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color ?? Colors.white70,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Future<void> _deactivateActivity(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Deactivate Activity?'),
        content: const Text(
          'Aktivitas ini akan dinonaktifkan. '
          'Data tetap tersimpan dan tidak dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: const Text('Deactivate'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ref
          .read(activityRepositoryProvider)
          .deactivateActivity(activity.id);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Activity berhasil dinonaktifkan.')),
      );

      Navigator.pop(context);
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menonaktifkan Activity: $error')),
      );
    }
  }
}

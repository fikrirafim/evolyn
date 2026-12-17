import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/goal.dart';
import '../../domain/models/goal_milestone.dart';
import '../providers/goal_providers.dart';
import '../../../activities/domain/models/activity.dart';
import '../../../activities/presentation/providers/activity_providers.dart';
import 'edit_goal_page.dart';

class GoalDetailPage extends ConsumerWidget {
  final String goalId;

  const GoalDetailPage({super.key, required this.goalId});

  static const Color _background = Color(0xFF171927);
  static const Color _surface = Color(0xFF252A3B);
  static const Color _primary = Color(0xFFA68AF0);
  static const Color _accent = Color(0xFFE5B85C);

  String _formatDate(DateTime? date) {
    if (date == null) return 'No deadline';

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  Color _statusColor(GoalStatus status) {
    switch (status) {
      case GoalStatus.active:
        return Colors.blueAccent;
      case GoalStatus.completed:
        return Colors.green;
      case GoalStatus.archived:
        return Colors.grey;
    }
  }

  String _statusLabel(GoalStatus status) {
    switch (status) {
      case GoalStatus.active:
        return 'Active';
      case GoalStatus.completed:
        return 'Completed';
      case GoalStatus.archived:
        return 'Archived';
    }
  }

  // @override
  Widget _buildLinkedActivitiesSection(
    AsyncValue<List<Activity>> activitiesAsync,
    Goal goal,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Linked Activities',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Activities contributing to this goal.',
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
          const SizedBox(height: 20),
          activitiesAsync.when(
            loading: () =>
                const Center(child: CircularProgressIndicator(color: _primary)),
            error: (error, stackTrace) => Text(
              'Failed to load activities:\n$error',
              style: const TextStyle(color: Colors.redAccent),
            ),
            data: (activities) {
              // Activity tetap ditampilkan meskipun sudah nonaktif.
              final linkedActivities = activities.where((activity) {
                return activity.linkedGoalIds.contains(goal.id) ||
                    activity.goalContributions.containsKey(goal.id);
              }).toList();

              if (linkedActivities.isEmpty) {
                return const Text(
                  'No activities linked to this goal yet.',
                  style: TextStyle(color: Colors.white54),
                );
              }

              return Column(
                children: linkedActivities.map((activity) {
                  final contribution = activity.goalContributions[goal.id] ?? 0;

                  return _buildLinkedActivityItem(activity, contribution);
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLinkedActivityItem(Activity activity, int contribution) {
    final difficultyLabel = switch (activity.difficulty) {
      ActivityDifficulty.easy => 'Easy',
      ActivityDifficulty.medium => 'Medium',
      ActivityDifficulty.hard => 'Hard',
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.bolt, color: _primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${activity.category} • $difficultyLabel',
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                ),
                const SizedBox(height: 5),
                Text(
                  activity.isActive ? 'Active' : 'Inactive',
                  style: TextStyle(
                    color: activity.isActive ? Colors.greenAccent : Colors.grey,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '+$contribution',
                style: const TextStyle(
                  color: _primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              Text(
                activity.isActive ? 'Contribution' : 'Historical',
                style: const TextStyle(color: Colors.white38, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalAsync = ref.watch(goalDetailProvider(goalId));
    final milestonesAsync = ref.watch(goalMilestonesProvider(goalId));
    final activitiesAsync = ref.watch(activitiesProvider);

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: const Text('Goal Detail'),
        backgroundColor: _surface,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (goalAsync.hasValue && goalAsync.value != null)
            IconButton(
              tooltip: 'Edit Goal',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                final goal = goalAsync.value!;

                if (goal.status == GoalStatus.archived) return;

                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditGoalPage(goal: goal),
                  ),
                );

                ref.invalidate(goalDetailProvider(goalId));
              },
            ),

          if (goalAsync.hasValue && goalAsync.value != null)
            if (goalAsync.value!.status != GoalStatus.archived)
              IconButton(
                tooltip: 'Archive Goal',
                icon: const Icon(
                  Icons.archive_outlined,
                  color: Colors.orangeAccent,
                ),
                onPressed: () async {
                  final goal = goalAsync.value!;

                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      backgroundColor: _surface,
                      title: const Text(
                        'Archive Goal?',
                        style: TextStyle(color: Colors.white),
                      ),
                      content: Text(
                        'Are you sure you want to archive "${goal.title}"? '
                        'This goal will no longer be active.',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(dialogContext, false);
                          },
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(dialogContext, true);
                          },
                          child: const Text(
                            'Archive',
                            style: TextStyle(color: Colors.orangeAccent),
                          ),
                        ),
                      ],
                    ),
                  );

                  if (confirmed != true) return;

                  try {
                    await ref.read(goalRepositoryProvider).archiveGoal(goalId);

                    ref.invalidate(goalDetailProvider(goalId));

                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Goal archived successfully.'),
                      ),
                    );
                  } catch (e) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to archive Goal: $e')),
                    );
                  }
                },
              ),

          if (goalAsync.hasValue && goalAsync.value != null)
            if (goalAsync.value!.status == GoalStatus.archived)
              IconButton(
                tooltip: 'Unarchive Goal',
                icon: const Icon(
                  Icons.unarchive_outlined,
                  color: Colors.greenAccent,
                ),
                onPressed: () async {
                  try {
                    await ref
                        .read(goalRepositoryProvider)
                        .unarchiveGoal(goalId);

                    ref.invalidate(goalDetailProvider(goalId));

                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Goal restored successfully.'),
                      ),
                    );
                  } catch (e) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to restore Goal: $e')),
                    );
                  }
                },
              ),
        ],
      ),
      body: goalAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: _primary)),
        error: (error, stackTrace) => _buildError(error),
        data: (goal) {
          if (goal == null) {
            return const Center(
              child: Text(
                'Goal not found.',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          return RefreshIndicator(
            color: _primary,
            onRefresh: () async {
              ref.invalidate(goalDetailProvider(goalId));
              ref.invalidate(goalMilestonesProvider(goalId));
              await ref.read(goalDetailProvider(goalId).future);
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildGoalOverview(goal),
                const SizedBox(height: 16),
                _buildProgressCard(goal),
                const SizedBox(height: 16),
                _buildMilestoneSection(milestonesAsync),
                const SizedBox(height: 16),
                _buildLinkedActivitiesSection(activitiesAsync, goal),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildError(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'Failed to load goal:\n$error',
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.redAccent),
        ),
      ),
    );
  }

  Widget _buildGoalOverview(Goal goal) {
    final statusColor = _statusColor(goal.status);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  goal.category,
                  style: const TextStyle(
                    color: _primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _statusLabel(goal.status),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            goal.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (goal.description.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              goal.description,
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: 20),
          const Divider(color: Colors.white12),
          const SizedBox(height: 12),
          _buildInfoRow(
            Icons.calendar_today_outlined,
            'Start Date',
            _formatDate(goal.startDate),
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            Icons.flag_outlined,
            'Deadline',
            _formatDate(goal.deadline),
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            Icons.emoji_events_outlined,
            'Milestones',
            '${goal.milestoneCount} milestones',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.white54, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(label, style: const TextStyle(color: Colors.white60)),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressCard(Goal goal) {
    final progress = goal.progressPercentage / 100;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Overall Progress',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${goal.progressPercentage.toStringAsFixed(0)}%',
                style: const TextStyle(
                  color: _primary,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${goal.currentValue} / ${goal.targetValue} ${goal.unit}',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: Colors.white12,
              valueColor: const AlwaysStoppedAnimation<Color>(_primary),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            goal.isCompleted
                ? 'You have reached your goal!'
                : '${goal.remainingValue} ${goal.unit} remaining',
            style: const TextStyle(color: Colors.white60, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildMilestoneSection(
    AsyncValue<List<GoalMilestone>> milestonesAsync,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Milestones',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Track your progress through each milestone.',
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
          const SizedBox(height: 20),
          milestonesAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(color: _primary),
              ),
            ),
            error: (error, stackTrace) => Text(
              'Failed to load milestones:\n$error',
              style: const TextStyle(color: Colors.redAccent),
            ),
            data: (milestones) {
              if (milestones.isEmpty) {
                return const Text(
                  'No milestones found.',
                  style: TextStyle(color: Colors.white54),
                );
              }

              return Column(
                children: [
                  for (int i = 0; i < milestones.length; i++)
                    _buildMilestoneItem(
                      milestones[i],
                      isLast: i == milestones.length - 1,
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMilestoneItem(GoalMilestone milestone, {required bool isLast}) {
    final completed = milestone.isCompleted;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Icon(
                  completed ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: completed ? Colors.greenAccent : Colors.white38,
                  size: 24,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: completed ? Colors.green : Colors.white12,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: completed
                      ? Colors.green.withValues(alpha: 0.3)
                      : Colors.white12,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    milestone.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Target: ${milestone.targetValue}',
                    style: const TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                  if (milestone.description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      milestone.description,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (completed) ...[
                        const Icon(
                          Icons.check_circle,
                          color: Colors.greenAccent,
                          size: 15,
                        ),
                        const SizedBox(width: 5),
                        const Text(
                          'Completed',
                          style: TextStyle(
                            color: Colors.greenAccent,
                            fontSize: 11,
                          ),
                        ),
                      ] else
                        const Text(
                          'In progress',
                          style: TextStyle(color: Colors.white54, fontSize: 11),
                        ),
                      const Spacer(),
                      if (milestone.bonusExpClaimed) ...[
                        const Icon(Icons.bolt, color: _accent, size: 16),
                        const SizedBox(width: 3),
                        const Text(
                          '+40 EXP',
                          style: TextStyle(
                            color: _accent,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (milestone.completedAt != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Completed on ${_formatDate(milestone.completedAt)}',
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

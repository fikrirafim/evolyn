import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/goal.dart';
import '../providers/goal_providers.dart';
import 'add_goal_page.dart';
import 'goal_detail_page.dart';

class GoalPage extends ConsumerWidget {
  const GoalPage({super.key});

  static const Color _background = Color(0xFF171927);
  static const Color _surface = Color(0xFF252A3B);
  static const Color _primary = Color(0xFFA68AF0);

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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsAsync = ref.watch(goalsProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: _background,
        appBar: AppBar(
          title: const Text('My Goals'),
          backgroundColor: _surface,
          foregroundColor: Colors.white,
          elevation: 0,
          automaticallyImplyLeading: false,
          bottom: const TabBar(
            indicatorColor: _primary,
            indicatorWeight: 3,
            labelColor: _primary,
            unselectedLabelColor: Colors.white54,
            tabs: [
              Tab(text: 'Active'),
              Tab(text: 'Completed'),
              Tab(text: 'Archived'),
            ],
          ),
        ),
        body: goalsAsync.when(
          loading: () =>
              const Center(child: CircularProgressIndicator(color: _primary)),
          error: (error, stackTrace) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Failed to load goals:\n$error',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.redAccent),
              ),
            ),
          ),
          data: (goals) {
            final activeGoals = goals
                .where((goal) => goal.status == GoalStatus.active)
                .toList();

            final completedGoals = goals
                .where((goal) => goal.status == GoalStatus.completed)
                .toList();

            final archivedGoals = goals
                .where((goal) => goal.status == GoalStatus.archived)
                .toList();

            return TabBarView(
              children: [
                _buildGoalList(
                  context,
                  activeGoals,
                  emptyTitle: 'No Active Goals',
                  emptyMessage: 'Start working on a new goal!',
                  emptyIcon: Icons.flag_outlined,
                ),
                _buildGoalList(
                  context,
                  completedGoals,
                  emptyTitle: 'No Completed Goals',
                  emptyMessage: 'Your completed goals will appear here.',
                  emptyIcon: Icons.emoji_events_outlined,
                ),
                _buildGoalList(
                  context,
                  archivedGoals,
                  emptyTitle: 'No Archived Goals',
                  emptyMessage: 'Archived goals will appear here.',
                  emptyIcon: Icons.archive_outlined,
                ),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: _primary,
          foregroundColor: Colors.white,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddGoalPage()),
            );
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  Widget _buildGoalList(
    BuildContext context,
    List<Goal> goals, {
    required String emptyTitle,
    required String emptyMessage,
    required IconData emptyIcon,
  }) {
    if (goals.isEmpty) {
      return _buildEmptyState(
        title: emptyTitle,
        message: emptyMessage,
        icon: emptyIcon,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: goals.length,
      itemBuilder: (context, index) {
        final goal = goals[index];

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => GoalDetailPage(goalId: goal.id),
              ),
            );
          },
          child: _buildGoalCard(goal),
        );
      },
    );
  }

  Widget _buildEmptyState({
    required String title,
    required String message,
    required IconData icon,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Colors.white38),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white54),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalCard(Goal goal) {
    final progress = goal.progressPercentage / 100;

    return Card(
      color: _surface,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    goal.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _statusColor(goal.status).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _statusLabel(goal.status),
                    style: TextStyle(
                      color: _statusColor(goal.status),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              goal.description.isEmpty ? goal.category : goal.description,
              style: const TextStyle(color: Colors.white60, fontSize: 13),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Progress', style: TextStyle(color: Colors.white70)),
                Text(
                  '${goal.progressPercentage.toStringAsFixed(0)}%',
                  style: const TextStyle(
                    color: _primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: Colors.white12,
                valueColor: const AlwaysStoppedAnimation<Color>(_primary),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${goal.currentValue} / ${goal.targetValue} ${goal.unit}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Text(
                  'Due: ${_formatDate(goal.deadline)}',
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

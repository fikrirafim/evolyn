import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/goal_repository.dart';
import '../../domain/models/goal.dart';
import '../../domain/models/goal_milestone.dart';

// Repository provider.
final goalRepositoryProvider = Provider<GoalRepository>((ref) {
  return GoalRepository();
});

final goalMilestonesProvider =
    StreamProvider.family<List<GoalMilestone>, String>((ref, goalId) {
      final repository = ref.watch(goalRepositoryProvider);
      return repository.watchMilestones(goalId);
    });

// Mengambil dan memantau seluruh Goal secara realtime.
final goalsProvider = StreamProvider<List<Goal>>((ref) {
  final repository = ref.watch(goalRepositoryProvider);
  return repository.watchGoals();
});

// Mengambil detail Goal berdasarkan ID.
final goalDetailProvider = FutureProvider.family<Goal?, String>((ref, goalId) {
  final repository = ref.watch(goalRepositoryProvider);
  return repository.getGoal(goalId);
});

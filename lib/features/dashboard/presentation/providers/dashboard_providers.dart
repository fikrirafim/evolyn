
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/dashboard_repositories.dart';
import '../../domain/models/progression.dart';

// Menyediakan DashboardRepository.
final dashboardRepositoryProvider =
    Provider<DashboardRepository>((ref) {
  return DashboardRepository();
});

// Memantau data progression pengguna secara realtime.
final progressionProvider = StreamProvider<Progression?>((ref) {
  final repository = ref.watch(dashboardRepositoryProvider);

  return repository.watchProgression();
});

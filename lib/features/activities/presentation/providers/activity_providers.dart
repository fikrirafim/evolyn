import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../data/repositories/activity_repository.dart';
import '../../domain/models/activity.dart';
import '../../data/repositories/activity_occurrence_repository.dart';
import '../../domain/models/activity_occurrence.dart';

// Menyediakan Activity Repository
final activityRepositoryProvider = Provider<ActivityRepository>((ref) {
  return ActivityRepository();
});

// Mengambil dan memantau daftar Activity
final activitiesProvider = StreamProvider<List<Activity>>((ref) {
  final authState = ref.watch(authStateProvider);

  return authState.when(
    data: (user) {
      if (user == null) {
        return Stream.value(<Activity>[]);
      }

      final repository = ref.watch(activityRepositoryProvider);

      return repository.watchActivities();
    },
    loading: () => Stream.value(<Activity>[]),
    error: (error, stackTrace) => Stream.error(error, stackTrace),
  );
});
// Menyediakan Activity Occurrence Repository.
final activityOccurrenceRepositoryProvider =
    Provider<ActivityOccurrenceRepository>((ref) {
  return ActivityOccurrenceRepository();
});

// Memantau seluruh Activity Occurrence.
final activityOccurrencesProvider =
    StreamProvider<List<ActivityOccurrence>>((ref) {
  final authState = ref.watch(authStateProvider);

  return authState.when(
    data: (user) {
      if (user == null) {
        return Stream.value(<ActivityOccurrence>[]);
      }

      final repository =
          ref.watch(activityOccurrenceRepositoryProvider);

      return repository.watchOccurrences();
    },
    loading: () => Stream.value(<ActivityOccurrence>[]),
    error: (error, stackTrace) => Stream.error(error, stackTrace),
  );
});

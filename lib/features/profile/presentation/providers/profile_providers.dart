import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../data/repositories/profile_repository.dart';
import '../../domain/models/user_profile.dart';

// Repository Provider
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository();
});

// Profile Stream Provider
final profileProvider = StreamProvider<UserProfile?>((ref) {
  final authState = ref.watch(authStateProvider);

  return authState.when(
    data: (user) {
      if (user == null) {
        return Stream.value(null);
      }

      final repository = ref.watch(profileRepositoryProvider);

      return repository.watchProfile();
    },
    loading: () => const Stream.empty(),
    error: (error, stackTrace) {
      return Stream.error(error, stackTrace);
    },
  );
});
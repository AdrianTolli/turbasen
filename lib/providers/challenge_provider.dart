import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/challenge_model.dart';
import 'auth_provider.dart';
import 'destination_provider.dart';

final activeChallengesProvider = Provider<List<Challenge>>((ref) {
  final challenges = ref.watch(challengesProvider).valueOrNull ?? [];
  final now = DateTime.now();
  return challenges
      .where((c) => !now.isBefore(c.startDate) && !now.isAfter(c.endDate))
      .toList();
});

final challengesProvider = StreamProvider<List<Challenge>>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value([]);
      return ref.watch(firestoreServiceProvider).challengesStream();
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

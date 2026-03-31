import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/checkin_model.dart';
import 'auth_provider.dart';
import 'destination_provider.dart';

final checkinsForDestinationProvider =
    StreamProvider.family<List<CheckIn>, String>((ref, destinationId) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value([]);
      return ref.watch(firestoreServiceProvider).checkinsForDestination(destinationId);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

final userCheckinsProvider = StreamProvider<List<CheckIn>>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value([]);
      return ref.watch(firestoreServiceProvider).userCheckins(user.uid);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

final userVisitedDestinationIdsProvider = StreamProvider<Set<String>>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value({});
      return ref.watch(firestoreServiceProvider).userVisitedDestinationIds(user.uid);
    },
    loading: () => Stream.value({}),
    error: (_, __) => Stream.value({}),
  );
});

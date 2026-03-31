import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/note_model.dart';
import 'auth_provider.dart';
import 'destination_provider.dart';

final notesForDestinationProvider =
    StreamProvider.family<List<Note>, String>((ref, destinationId) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value([]);
      return ref
          .watch(firestoreServiceProvider)
          .notesForDestination(destinationId);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

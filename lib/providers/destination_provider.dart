import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/destination_model.dart';
import '../services/firestore_service.dart';
import 'auth_provider.dart';

final firestoreServiceProvider = Provider<FirestoreService>((ref) => FirestoreService());

final destinationsProvider = StreamProvider<List<Destination>>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value([]);
      return ref.watch(firestoreServiceProvider).destinationsStream();
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

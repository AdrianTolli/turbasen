import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/checkin_model.dart';
import '../models/friend_request_model.dart';
import 'auth_provider.dart';
import 'destination_provider.dart';

final pendingFriendRequestsProvider = StreamProvider<List<FriendRequest>>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) {
      if (user == null) return Stream.value([]);
      return ref.watch(firestoreServiceProvider).pendingRequestsStream(user.uid);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

final friendsCheckinsProvider = StreamProvider<List<CheckIn>>((ref) {
  final userAsync = ref.watch(currentUserProvider);
  return userAsync.when(
    data: (user) {
      if (user == null || user.friendIds.isEmpty) return Stream.value([]);
      return ref.watch(firestoreServiceProvider).friendsCheckinsStream(user.friendIds);
    },
    loading: () => Stream.value([]),
    error: (_, __) => Stream.value([]),
  );
});

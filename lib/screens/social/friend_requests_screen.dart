import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/user_model.dart';
import '../../providers/destination_provider.dart';
import '../../providers/friend_provider.dart';

class FriendRequestsScreen extends ConsumerWidget {
  const FriendRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(pendingFriendRequestsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Venneforesp\u00f8rsler'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/social'),
        ),
      ),
      body: requestsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Feil: $e')),
        data: (requests) {
          if (requests.isEmpty) {
            return const Center(
              child: Text(
                'Ingen ventende venneforesp\u00f8rsler',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            );
          }
          final fromUserIds = requests.map((r) => r.fromUserId).toList();
          return FutureBuilder<List<AppUser>>(
            future: ref.read(firestoreServiceProvider).getUsersByIds(fromUserIds),
            builder: (context, usersSnapshot) {
              final usersMap = <String, AppUser>{};
              if (usersSnapshot.hasData) {
                for (final u in usersSnapshot.data!) {
                  usersMap[u.uid] = u;
                }
              }
              return ListView.builder(
                itemCount: requests.length,
                itemBuilder: (_, index) {
                  final request = requests[index];
                  final user = usersMap[request.fromUserId];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundImage: user?.photoUrl != null
                          ? CachedNetworkImageProvider(user!.photoUrl!)
                          : null,
                      child: user?.photoUrl == null
                          ? const Icon(Icons.person)
                          : null,
                    ),
                    title: Text(user?.displayName ?? 'Laster...'),
                    subtitle: Text(user?.email ?? ''),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () async {
                            await ref.read(firestoreServiceProvider).acceptFriendRequest(
                              request.id,
                              request.fromUserId,
                              request.toUserId,
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('${user?.displayName ?? 'Bruker'} er n\u00e5 din venn!'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.check_circle, color: Colors.green),
                          tooltip: 'Godta',
                        ),
                        IconButton(
                          onPressed: () async {
                            await ref.read(firestoreServiceProvider).declineFriendRequest(
                              request.id,
                            );
                          },
                          icon: const Icon(Icons.cancel, color: Colors.red),
                          tooltip: 'Avsl\u00e5',
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/destination_provider.dart';

class FriendsListScreen extends ConsumerWidget {
  const FriendsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider).valueOrNull;
    final friendIds = currentUser?.friendIds ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Venner'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/social'),
        ),
      ),
      body: friendIds.isEmpty
          ? const Center(
              child: Text(
                'Ingen venner enda',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            )
          : FutureBuilder<List<AppUser>>(
              future: ref.read(firestoreServiceProvider).getUsersByIds(friendIds),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final friends = snapshot.data!;
                return ListView.builder(
                  itemCount: friends.length,
                  itemBuilder: (_, index) {
                    final friend = friends[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: friend.photoUrl != null
                            ? CachedNetworkImageProvider(friend.photoUrl!)
                            : null,
                        child: friend.photoUrl == null
                            ? const Icon(Icons.person)
                            : null,
                      ),
                      title: Text(friend.displayName),
                      subtitle: Text(friend.email),
                      trailing: IconButton(
                        icon: const Icon(Icons.person_remove, color: Colors.red),
                        tooltip: 'Fjern venn',
                        onPressed: () => _confirmRemove(context, ref, friend, friend.uid),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  void _confirmRemove(BuildContext context, WidgetRef ref, AppUser friend, String friendId) {
    final name = friend.displayName;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Fjern venn'),
        content: Text('Er du sikker p\u00e5 at du vil fjerne $name?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Avbryt'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final authState = ref.read(authStateProvider).valueOrNull;
              if (authState == null) return;
              await ref.read(firestoreServiceProvider).removeFriend(
                authState.uid,
                friendId,
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$name fjernet')),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Fjern'),
          ),
        ],
      ),
    );
  }
}

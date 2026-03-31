import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../providers/friend_provider.dart';
import '../../widgets/checkin_list_tile.dart';

class SocialScreen extends ConsumerWidget {
  const SocialScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final friendCheckinsAsync = ref.watch(friendsCheckinsProvider);
    final pendingRequests = ref.watch(pendingFriendRequestsProvider);
    final pendingCount = pendingRequests.valueOrNull?.length ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Feed'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => context.go('/social/friends'),
            icon: const Icon(Icons.group),
            tooltip: 'Venner',
          ),
          IconButton(
            onPressed: () => context.go('/social/find'),
            icon: const Icon(Icons.person_search),
            tooltip: 'Finn venn',
          ),
          if (pendingCount > 0)
            Stack(
              children: [
                IconButton(
                  onPressed: () => context.go('/social/requests'),
                  icon: const Icon(Icons.person_add),
                  tooltip: 'Venneforesp\u00f8rsler',
                ),
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$pendingCount',
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
      body: friendCheckinsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Feil: $e')),
        data: (checkins) {
          if (checkins.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Legg til venner for \u00e5 se deres innsjekkinger her!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ),
            );
          }
          return ListView.builder(
            itemCount: checkins.length,
            itemBuilder: (_, index) => CheckinListTile(checkin: checkins[index], showDestination: true),
          );
        },
      ),
    );
  }
}

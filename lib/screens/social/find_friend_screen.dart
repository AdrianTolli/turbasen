import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/destination_provider.dart';

class FindFriendScreen extends ConsumerStatefulWidget {
  const FindFriendScreen({super.key});

  @override
  ConsumerState<FindFriendScreen> createState() => _FindFriendScreenState();
}

class _FindFriendScreenState extends ConsumerState<FindFriendScreen> {
  String _query = '';
  List<AppUser> _results = [];
  bool _isSearching = false;
  final _sentRequests = <String>{};

  Future<void> _search(String query) async {
    setState(() {
      _query = query;
      _isSearching = true;
    });

    final results = await ref.read(firestoreServiceProvider).searchUsers(query);

    // Filter out current user and users who hide from search
    final authState = ref.read(authStateProvider).valueOrNull;
    final filtered = results
        .where((u) => u.uid != authState?.uid && !u.hideFromSearch)
        .toList();

    if (mounted) {
      setState(() {
        _results = filtered;
        _isSearching = false;
      });
    }
  }

  Future<void> _sendRequest(String toUserId) async {
    final authState = ref.read(authStateProvider).valueOrNull;
    if (authState == null) return;

    await ref.read(firestoreServiceProvider).sendFriendRequest(
      authState.uid,
      toUserId,
    );

    if (mounted) {
      setState(() => _sentRequests.add(toUserId));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Venneforesp\u00f8rsel sendt!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider).valueOrNull;
    final friendIds = currentUser?.friendIds ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Finn venn'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/social'),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: _search,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'S\u00f8k etter navn...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
          Expanded(
            child: _isSearching
                ? const Center(child: CircularProgressIndicator())
                : _query.isEmpty
                    ? const Center(
                        child: Text(
                          'Skriv et navn for \u00e5 s\u00f8ke',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : _results.isEmpty
                        ? Center(
                            child: Text('Ingen brukere funnet for "$_query"'),
                          )
                        : ListView.builder(
                            itemCount: _results.length,
                            itemBuilder: (_, index) {
                              final user = _results[index];
                              final isFriend = friendIds.contains(user.uid);
                              final isPending = _sentRequests.contains(user.uid);

                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundImage: user.photoUrl != null
                                      ? CachedNetworkImageProvider(user.photoUrl!)
                                      : null,
                                  child: user.photoUrl == null
                                      ? const Icon(Icons.person)
                                      : null,
                                ),
                                title: Text(user.displayName),
                                subtitle: Text(user.email),
                                trailing: isFriend
                                    ? const Chip(label: Text('Venner'))
                                    : isPending
                                        ? const Chip(label: Text('Venter'))
                                        : TextButton(
                                            onPressed: () => _sendRequest(user.uid),
                                            child: const Text('Legg til venn'),
                                          ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}

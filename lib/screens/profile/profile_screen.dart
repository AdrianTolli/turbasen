import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../models/checkin_model.dart';
import '../../models/destination_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/checkin_provider.dart';
import '../../providers/destination_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/checkin_list_tile.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);
    final isAdmin = ref.watch(isAdminProvider).valueOrNull ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'settings') {
                context.go('/profile/settings');
              } else if (value == 'delete') {
                _confirmDeleteAccount(context, ref);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'settings',
                child: Text('Innstillinger'),
              ),
              const PopupMenuItem(
                value: 'delete',
                child:
                    Text('Slett konto', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(text: 'Profil'),
            Tab(text: 'Statistikk'),
          ],
        ),
      ),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Feil: $e')),
        data: (user) {
          if (user == null) {
            return const Center(child: Text('Ikke logget inn'));
          }
          return TabBarView(
            controller: _tabController,
            children: [
              _buildProfileTab(context, ref, user, isAdmin),
              _buildStatistikkTab(context),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProfileTab(
      BuildContext context, WidgetRef ref, dynamic user, bool isAdmin) {
    final checkinsAsync = ref.watch(userCheckinsProvider);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 50,
              backgroundImage: user.photoUrl != null
                  ? CachedNetworkImageProvider(user.photoUrl!)
                  : null,
              child: user.photoUrl == null
                  ? const Icon(Icons.person, size: 50)
                  : null,
            ),
            const SizedBox(height: 16),
            Text(
              user.displayName,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              user.email,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () {
                final checkins = checkinsAsync.valueOrNull;
                if (checkins != null) _showCheckinsDialog(checkins);
              },
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      checkinsAsync.when(
                        data: (checkins) => Text(
                          '${checkins.length}',
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                        ),
                        loading: () => const CircularProgressIndicator(),
                        error: (e, __) => Text('Feil: $e'),
                      ),
                      const SizedBox(height: 4),
                      const Text('Totale innsjekkinger'),
                      const SizedBox(height: 4),
                      Text('Trykk for \u00e5 se alle',
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey[500])),
                    ],
                  ),
                ),
              ),
            ),
            if (isAdmin) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => context.go('/admin'),
                  icon: const Icon(Icons.admin_panel_settings),
                  label: const Text('Admin'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await ref.read(authServiceProvider).signOut();
                },
                icon: const Icon(Icons.logout),
                label: const Text('Logg ut'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatistikkTab(BuildContext context) {
    final checkinsAsync = ref.watch(userCheckinsProvider);
    final destinationsAsync = ref.watch(destinationsProvider);
    final visitedAsync = ref.watch(userVisitedDestinationIdsProvider);

    return checkinsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Feil: $e')),
      data: (checkins) {
        final destinations = destinationsAsync.valueOrNull ?? [];
        final visitedIds = visitedAsync.valueOrNull ?? {};

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildMainStat(context, visitedIds.length, destinations.length),
              const SizedBox(height: 24),
              _buildFylkeProgression(
                  context, destinations, visitedIds),
              const SizedBox(height: 24),
              _buildTopDestinations(context, checkins, destinations),
              const SizedBox(height: 24),
              _buildYearlyOverview(context, checkins),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMainStat(BuildContext context, int visited, int total) {
    final pct = total > 0 ? visited / total : 0.0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              '$visited / $total',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
            ),
            const SizedBox(height: 4),
            const Text('destinasjoner bes\u00f8kt'),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: pct,
                minHeight: 10,
                backgroundColor: Colors.grey[200],
                valueColor: const AlwaysStoppedAnimation(Colors.green),
              ),
            ),
            const SizedBox(height: 4),
            Text('${(pct * 100).toStringAsFixed(1)}%',
                style: TextStyle(color: Colors.grey[600], fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _buildFylkeProgression(
    BuildContext context,
    List<Destination> destinations,
    Set<String> visitedIds,
  ) {
    // Group destinations by fylke
    final fylkeMap = <String, List<Destination>>{};
    for (final dest in destinations) {
      for (final tag in dest.tags) {
        if (kFylkeTags.contains(tag.toLowerCase())) {
          final key = tag.toLowerCase();
          fylkeMap.putIfAbsent(key, () => []).add(dest);
          break; // one fylke per destination
        }
      }
    }

    if (fylkeMap.isEmpty) return const SizedBox.shrink();

    final sortedFylker = fylkeMap.keys.toList()..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Fremgang per fylke',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...sortedFylker.map((fylke) {
          final dests = fylkeMap[fylke]!;
          final total = dests.length;
          final visited =
              dests.where((d) => visitedIds.contains(d.id)).length;
          final pct = total > 0 ? visited / total : 0.0;
          final displayName =
              fylke[0].toUpperCase() + fylke.substring(1);

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                        child: Text(displayName,
                            style: const TextStyle(fontSize: 14))),
                    Text('$visited/$total  ${(pct * 100).toStringAsFixed(0)}%',
                        style: TextStyle(
                            fontSize: 13, color: Colors.grey[600])),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: pct,
                    minHeight: 6,
                    backgroundColor: Colors.grey[200],
                    valueColor:
                        const AlwaysStoppedAnimation(Colors.green),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildTopDestinations(
    BuildContext context,
    List<CheckIn> checkins,
    List<Destination> destinations,
  ) {
    // Count visits per destination
    final counts = <String, int>{};
    for (final c in checkins) {
      counts[c.destinationId] = (counts[c.destinationId] ?? 0) + 1;
    }

    if (counts.isEmpty) return const SizedBox.shrink();

    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.take(5);

    final destMap = {for (final d in destinations) d.id: d};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Mest bes\u00f8kte destinasjoner',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...top.map((entry) {
          final dest = destMap[entry.key];
          final name = dest?.name ?? 'Ukjent';
          return ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              radius: 16,
              child: Text('${entry.value}',
                  style: const TextStyle(fontSize: 13)),
            ),
            title: Text(name),
            subtitle: Text(
                '${entry.value} ${entry.value == 1 ? 'bes\u00f8k' : 'bes\u00f8k'}'),
          );
        }),
      ],
    );
  }

  Widget _buildYearlyOverview(
      BuildContext context, List<CheckIn> checkins) {
    final now = DateTime.now();
    final thisYear = checkins
        .where((c) => c.timestamp.year == now.year)
        .toList();

    final totalThisYear = thisYear.length;
    final uniqueThisYear =
        thisYear.map((c) => c.destinationId).toSet().length;
    final currentMonth = now.month;
    final avgPerMonth =
        currentMonth > 0 ? (totalThisYear / currentMonth) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('\u00c5rsoversikt ${now.year}',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _statColumn(
                      context, '$totalThisYear', 'Innsjekkinger'),
                ),
                Expanded(
                  child:
                      _statColumn(context, '$uniqueThisYear', 'Unike'),
                ),
                Expanded(
                  child: _statColumn(context,
                      avgPerMonth.toStringAsFixed(1), 'Snitt/m\u00e5ned'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _statColumn(BuildContext context, String value, String label) {
    return Column(
      children: [
        Text(value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold, color: Colors.green)),
        const SizedBox(height: 4),
        Text(label,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            textAlign: TextAlign.center),
      ],
    );
  }

  void _showCheckinsDialog(List<CheckIn> checkins) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Alle innsjekkinger (${checkins.length})',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: checkins.isEmpty
                  ? const Center(child: Text('Ingen innsjekkinger enda'))
                  : ListView.builder(
                      controller: scrollController,
                      itemCount: checkins.length,
                      itemBuilder: (_, i) => CheckinListTile(
                        checkin: checkins[i],
                        showDestination: true,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteAccount(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Slett konto'),
        content: const Text(
          'Er du sikker p\u00e5 at du vil slette kontoen din? '
          'Alle innsjekkinger, bilder, venneskap og notater vil bli '
          'permanent slettet. Denne handlingen kan ikke angres.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Avbryt'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              final authState = ref.read(authStateProvider).valueOrNull;
              if (authState == null) return;

              try {
                try {
                  final storageRef = FirebaseStorage.instance
                      .ref()
                      .child('checkins/${authState.uid}');
                  final listResult = await storageRef.listAll();
                  for (final item in listResult.items) {
                    await item.delete();
                  }
                } catch (_) {}

                await ref
                    .read(firestoreServiceProvider)
                    .deleteAllUserData(authState.uid);

                // Sign out of Google to clear cached credentials
                try {
                  await GoogleSignIn().signOut();
                } catch (_) {}

                // Clear Firestore cache
                await firestore.FirebaseFirestore.instance.clearPersistence();

                // Delete Firebase Auth account
                await authState.delete();
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Feil ved sletting: $e')),
                  );
                }
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Slett permanent'),
          ),
        ],
      ),
    );
  }
}

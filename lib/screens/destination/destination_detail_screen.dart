import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/checkin_model.dart';
import '../../models/destination_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/checkin_provider.dart';
import '../../providers/destination_provider.dart';
import '../../providers/location_provider.dart';
import '../../utils/constants.dart';
import '../../utils/distance_utils.dart';
import '../../providers/note_provider.dart';
import '../../widgets/checkin_list_tile.dart';
import '../checkin/checkin_dialog.dart';
import 'add_note_dialog.dart';

class DestinationDetailScreen extends ConsumerStatefulWidget {
  final String destinationId;

  const DestinationDetailScreen({super.key, required this.destinationId});

  @override
  ConsumerState<DestinationDetailScreen> createState() =>
      _DestinationDetailScreenState();
}

class _DestinationDetailScreenState
    extends ConsumerState<DestinationDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final destinationsAsync = ref.watch(destinationsProvider);
    final checkinsAsync =
        ref.watch(checkinsForDestinationProvider(widget.destinationId));
    final locationAsync = ref.watch(userLocationProvider);
    final notesAsync =
        ref.watch(notesForDestinationProvider(widget.destinationId));
    final hasRecentNotes =
        (notesAsync.valueOrNull ?? []).isNotEmpty;

    return destinationsAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Feil: $e'))),
      data: (destinations) {
        final destination = destinations
            .where((d) => d.id == widget.destinationId)
            .firstOrNull;
        if (destination == null) {
          return const Scaffold(
              body: Center(child: Text('Destinasjon ikke funnet')));
        }

        final isNearby = locationAsync.whenOrNull(
              data: (pos) =>
                  distanceBetween(
                    startLat: pos.latitude,
                    startLng: pos.longitude,
                    endLat: destination.latitude,
                    endLng: destination.longitude,
                  ) <=
                  kCheckinDistanceThreshold,
            ) ??
            false;

        return Scaffold(
          appBar: AppBar(
            title: Text(destination.name),
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (destination.imageUrl.isNotEmpty)
                  CachedNetworkImage(
                    imageUrl: destination.imageUrl,
                    height: 220,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      height: 220,
                      color: Colors.grey[300],
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        destination.name,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.terrain,
                              size: 18, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text('${destination.elevation.toInt()} m'),
                          const SizedBox(width: 16),
                          const Icon(Icons.location_on,
                              size: 18, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            '${destination.latitude.toStringAsFixed(4)}, ${destination.longitude.toStringAsFixed(4)}',
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      locationAsync.when(
                        data: (pos) {
                          final dist = distanceBetween(
                            startLat: pos.latitude,
                            startLng: pos.longitude,
                            endLat: destination.latitude,
                            endLng: destination.longitude,
                          );
                          final distStr = dist >= 1000
                              ? '${(dist / 1000).toStringAsFixed(1)} km'
                              : '${dist.toInt()} m';
                          return Row(
                            children: [
                              Icon(
                                Icons.near_me,
                                size: 18,
                                color: isNearby ? Colors.green : Colors.orange,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '$distStr unna${isNearby ? ' - N\u00e6r nok til \u00e5 sjekke inn!' : ''}',
                                style: TextStyle(
                                  color:
                                      isNearby ? Colors.green : Colors.orange,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          );
                        },
                        loading: () => const Text('Henter posisjon...'),
                        error: (_, __) => const Text('Posisjon utilgjengelig'),
                      ),
                      if (destination.tags.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: destination.tags
                              .map((tag) => Chip(
                                    label: Text(tag,
                                        style: const TextStyle(fontSize: 12)),
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    visualDensity: VisualDensity.compact,
                                  ))
                              .toList(),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Text(
                        destination.description,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      if (hasRecentNotes) ...[
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: () => _showNotesDialog(),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.red.shade200),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.warning_amber_rounded,
                                    size: 20, color: Colors.red.shade700),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${notesAsync.valueOrNull?.length ?? 0} notat(er) fra brukere',
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.red.shade700,
                                        fontWeight: FontWeight.w500),
                                  ),
                                ),
                                Icon(Icons.chevron_right,
                                    size: 18, color: Colors.red.shade700),
                              ],
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      TabBar(
                        controller: _tabController,
                        labelColor: Colors.green,
                        unselectedLabelColor: Colors.grey,
                        indicatorColor: Colors.green,
                        tabs: const [
                          Tab(text: 'Siste'),
                          Tab(text: 'Toppliste'),
                          Tab(text: 'Mine'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      checkinsAsync.when(
                        data: (checkins) =>
                            _buildTabContent(checkins),
                        loading: () => const Center(
                            child: CircularProgressIndicator()),
                        error: (e, _) =>
                            Text('Feil ved lasting av innsjekkinger: $e'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: isNearby
                ? () => _showCheckinDialog(context, destination)
                : null,
            backgroundColor: isNearby ? Colors.green : Colors.grey,
            icon: const Icon(Icons.check_circle),
            label: Text(isNearby ? 'Sjekk inn' : 'For langt unna'),
          ),
        );
      },
    );
  }

  Widget _buildTabContent(List<CheckIn> checkins) {
    switch (_tabController.index) {
      case 0:
        return _buildLatestTab(checkins);
      case 1:
        return _buildLeaderboardTab();
      case 2:
        return _buildMineTab(checkins);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildLatestTab(List<CheckIn> checkins) {
    final currentUser = ref.read(currentUserProvider).valueOrNull;
    if (currentUser == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text('Logg inn for \u00e5 se venners innsjekkinger.'),
      );
    }

    final friendIds = currentUser.friendIds.toSet();
    final filtered =
        checkins.where((c) => friendIds.contains(c.userId)).toList();

    if (filtered.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text('Ingen innsjekkinger fra venner enda.'),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: filtered.length,
      itemBuilder: (_, i) => CheckinListTile(checkin: filtered[i]),
    );
  }

  Widget _buildLeaderboardTab() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: ref
          .read(firestoreServiceProvider)
          .getLeaderboard(widget.destinationId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final rankings = snapshot.data ?? [];
        if (rankings.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('Ingen innsjekkinger enda.'),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: rankings.length,
          itemBuilder: (_, i) {
            final entry = rankings[i];
            final position = i + 1;
            final isHidden = entry['hidden'] == true;
            final userName = isHidden
                ? 'Anonym'
                : (entry['userName'] as String? ?? 'Ukjent');
            final visitCount = entry['visitCount'] as int? ?? 0;
            final userId = entry['userId'] as String? ?? '';

            return ListTile(
              leading: CircleAvatar(
                backgroundColor:
                    position <= 3 ? Colors.green : Colors.grey[300],
                foregroundColor:
                    position <= 3 ? Colors.white : Colors.black87,
                child: isHidden
                    ? const Icon(Icons.visibility_off, size: 18)
                    : Text('$position'),
              ),
              title: Text(userName),
              trailing: Text(
                '$visitCount ${visitCount == 1 ? 'bes\u00f8k' : 'bes\u00f8k'}',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              onTap: () {
                final checkins = ref
                        .read(
                            checkinsForDestinationProvider(widget.destinationId))
                        .valueOrNull ??
                    [];
                _showUserCheckins(context, userId, userName, checkins);
              },
            );
          },
        );
      },
    );
  }

  Widget _buildMineTab(List<CheckIn> checkins) {
    final currentUid = ref.read(authStateProvider).valueOrNull?.uid;
    if (currentUid == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text('Logg inn for \u00e5 se dine innsjekkinger.'),
      );
    }

    final mine = checkins.where((c) => c.userId == currentUid).toList();

    if (mine.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text('Du har ikke sjekket inn her enda.'),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: mine.length,
      itemBuilder: (_, i) => CheckinListTile(checkin: mine[i]),
    );
  }

  void _showNotesDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Notater'),
        content: SizedBox(
          width: double.maxFinite,
          child: _buildNotesContent(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Lukk'),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesContent() {
    final notesAsync =
        ref.watch(notesForDestinationProvider(widget.destinationId));
    final locationAsync = ref.watch(userLocationProvider);
    final currentUid = ref.read(authStateProvider).valueOrNull?.uid;

    final destinationsAsync = ref.watch(destinationsProvider);
    final destination = destinationsAsync.valueOrNull
        ?.where((d) => d.id == widget.destinationId)
        .firstOrNull;

    final isNearby = destination != null &&
        (locationAsync.whenOrNull(
              data: (pos) =>
                  distanceBetween(
                    startLat: pos.latitude,
                    startLng: pos.longitude,
                    endLat: destination.latitude,
                    endLng: destination.longitude,
                  ) <=
                  kCheckinDistanceThreshold,
            ) ??
            false);

    return notesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) {
        if (e.toString().contains('failed-precondition')) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return Text('Feil: $e');
      },
      data: (notes) {
        return SingleChildScrollView(
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isNearby)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: OutlinedButton.icon(
                  onPressed: () => showDialog(
                    context: context,
                    builder: (_) =>
                        AddNoteDialog(destinationId: widget.destinationId),
                  ),
                  icon: const Icon(Icons.edit_note),
                  label: const Text('Legg til notat'),
                ),
              ),
            if (notes.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('Ingen notater enda.'),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: notes.length,
                itemBuilder: (_, i) {
                  final note = notes[i];
                  final hasUpvoted =
                      currentUid != null && note.upvotedBy.contains(currentUid);
                  final hasDownvoted = currentUid != null &&
                      note.downvotedBy.contains(currentUid);
                  final ago = _timeAgo(note.timestamp);

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(note.text,
                              style: const TextStyle(fontSize: 14)),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Text(
                                '${note.userName} \u00b7 $ago',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey[600]),
                              ),
                              const Spacer(),
                              IconButton(
                                onPressed: currentUid == null || hasUpvoted
                                    ? null
                                    : () => ref
                                        .read(firestoreServiceProvider)
                                        .upvoteNote(note.id, currentUid),
                                icon: Icon(
                                  Icons.thumb_up,
                                  size: 18,
                                  color:
                                      hasUpvoted ? Colors.green : Colors.grey,
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                              Text('${note.upvotes}',
                                  style: const TextStyle(fontSize: 12)),
                              const SizedBox(width: 8),
                              IconButton(
                                onPressed: currentUid == null || hasDownvoted
                                    ? null
                                    : () => ref
                                        .read(firestoreServiceProvider)
                                        .downvoteNote(note.id, currentUid),
                                icon: Icon(
                                  Icons.thumb_down,
                                  size: 18,
                                  color:
                                      hasDownvoted ? Colors.red : Colors.grey,
                                ),
                                visualDensity: VisualDensity.compact,
                              ),
                              Text('${note.downvotes}',
                                  style: const TextStyle(fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
        );
      },
    );
  }

  String _timeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 60) return '${diff.inMinutes} min siden';
    if (diff.inHours < 24) return '${diff.inHours} timer siden';
    return '${diff.inDays} dager siden';
  }

  void _showUserCheckins(
    BuildContext context,
    String userId,
    String userName,
    List<CheckIn> allCheckins,
  ) {
    final userCheckins =
        allCheckins.where((c) => c.userId == userId).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.3,
        maxChildSize: 0.85,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                '$userName sine bes\u00f8k',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: userCheckins.length,
                itemBuilder: (_, i) =>
                    CheckinListTile(checkin: userCheckins[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCheckinDialog(BuildContext context, Destination destination) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => CheckinDialog(destination: destination),
    );
  }
}

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/destination_model.dart';
import '../../providers/location_provider.dart';
import '../../providers/note_provider.dart';
import '../../utils/constants.dart';
import '../../utils/distance_utils.dart';
import '../destination/add_note_dialog.dart';

class DestinationBottomSheet extends ConsumerWidget {
  final Destination destination;

  const DestinationBottomSheet({super.key, required this.destination});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationAsync = ref.watch(userLocationProvider);
    final notesAsync =
        ref.watch(notesForDestinationProvider(destination.id));
    final hasRecentNotes = (notesAsync.valueOrNull ?? []).isNotEmpty;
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

    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 16, 16, 16 + MediaQuery.of(context).viewPadding.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (destination.imageUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(
                imageUrl: destination.imageUrl,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  height: 160,
                  color: Colors.grey[300],
                  child: const Center(child: CircularProgressIndicator()),
                ),
              ),
            ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
              context.push('/destination/${destination.id}');
            },
            child: Text(
              destination.name,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.green[800],
                    decoration: TextDecoration.underline,
                  ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.terrain, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text('${destination.elevation.toInt()} m'),
              const SizedBox(width: 16),
              const Icon(Icons.location_on, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              locationAsync.when(
                data: (position) {
                  final dist = distanceBetween(
                    startLat: position.latitude,
                    startLng: position.longitude,
                    endLat: destination.latitude,
                    endLng: destination.longitude,
                  );
                  if (dist >= 1000) {
                    return Text('${(dist / 1000).toStringAsFixed(1)} km unna');
                  }
                  return Text('${dist.toInt()} m unna');
                },
                loading: () => const Text('Beregner...'),
                error: (_, __) => const Text('Posisjon utilgjengelig'),
              ),
            ],
          ),
          if (hasRecentNotes) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.info_outline,
                    size: 16, color: Colors.orange),
                const SizedBox(width: 4),
                Text(
                  'Nye notater',
                  style: TextStyle(
                      fontSize: 12, color: Colors.orange[700]),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    context.push('/destination/${destination.id}');
                  },
                  child: const Text('Vis detaljer'),
                ),
              ),
              if (isNearby) ...[
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => showDialog(
                    context: context,
                    builder: (_) =>
                        AddNoteDialog(destinationId: destination.id),
                  ),
                  icon: const Icon(Icons.edit_note, color: Colors.green),
                  tooltip: 'Legg til notat',
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

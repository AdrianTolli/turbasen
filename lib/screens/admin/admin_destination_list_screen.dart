import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/destination_model.dart';
import '../../providers/destination_provider.dart';
import '../../services/firestore_service.dart';

class AdminDestinationListScreen extends ConsumerStatefulWidget {
  const AdminDestinationListScreen({super.key});

  @override
  ConsumerState<AdminDestinationListScreen> createState() =>
      _AdminDestinationListScreenState();
}

class _AdminDestinationListScreenState
    extends ConsumerState<AdminDestinationListScreen> {
  String _searchQuery = '';

  List<Destination> _filterDestinations(List<Destination> destinations) {
    if (_searchQuery.isEmpty) return destinations;
    final query = _searchQuery.toLowerCase();
    return destinations.where((dest) {
      return dest.name.toLowerCase().contains(query) ||
          dest.description.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final destinationsAsync = ref.watch(destinationsProvider);

    return Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'S\u00f8k destinasjoner...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() => _searchQuery = ''),
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
          Expanded(
            child: destinationsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Feil: $e')),
              data: (destinations) {
                final filtered = _filterDestinations(destinations);
                if (filtered.isEmpty) {
                  return Center(
                    child: Text(
                      _searchQuery.isEmpty
                          ? 'Ingen destinasjoner enda'
                          : 'Ingen resultater for "$_searchQuery"',
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final dest = filtered[index];
                    return ListTile(
                      title: Text(dest.name),
                      subtitle: Text('${dest.elevation.toInt()}m'),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'edit') {
                            context.go('/admin/destination', extra: dest);
                          } else if (value == 'delete') {
                            _confirmDelete(context, dest);
                          }
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(value: 'edit', child: Text('Rediger')),
                          const PopupMenuItem(value: 'delete', child: Text('Slett')),
                        ],
                      ),
                      onTap: () => context.go('/admin/destination', extra: dest),
                    );
                  },
                );
              },
            ),
          ),
        ],
      );
  }

  void _confirmDelete(BuildContext context, Destination dest) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Slett destinasjon'),
        content: Text('Er du sikker p\u00e5 at du vil slette "${dest.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Avbryt'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await FirestoreService().deleteDestination(dest.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${dest.name} slettet')),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Slett'),
          ),
        ],
      ),
    );
  }
}

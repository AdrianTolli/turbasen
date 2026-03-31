import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../models/challenge_model.dart';
import '../../providers/challenge_provider.dart';
import '../../services/firestore_service.dart';

class AdminChallengeListScreen extends ConsumerStatefulWidget {
  const AdminChallengeListScreen({super.key});

  @override
  ConsumerState<AdminChallengeListScreen> createState() =>
      _AdminChallengeListScreenState();
}

class _AdminChallengeListScreenState
    extends ConsumerState<AdminChallengeListScreen> {
  String _searchQuery = '';

  List<Challenge> _filterChallenges(List<Challenge> challenges) {
    if (_searchQuery.isEmpty) return challenges;
    final query = _searchQuery.toLowerCase();
    return challenges.where((c) {
      return c.name.toLowerCase().contains(query) ||
          c.description.toLowerCase().contains(query);
    }).toList();
  }

  String _statusLabel(Challenge challenge) {
    final now = DateTime.now();
    if (now.isBefore(challenge.startDate)) return 'Kommende';
    if (now.isAfter(challenge.endDate)) return 'Utl\u00f8pt';
    return 'Aktiv';
  }

  Color _statusColor(Challenge challenge) {
    final now = DateTime.now();
    if (now.isBefore(challenge.startDate)) return Colors.orange;
    if (now.isAfter(challenge.endDate)) return Colors.grey;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    final challengesAsync = ref.watch(challengesProvider);
    final dateFormat = DateFormat('dd.MM.yyyy');

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            onChanged: (value) => setState(() => _searchQuery = value),
            decoration: InputDecoration(
              hintText: 'S\u00f8k utfordringer...',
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
          child: challengesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Feil: $e')),
            data: (challenges) {
              final filtered = _filterChallenges(challenges);
              if (filtered.isEmpty) {
                return Center(
                  child: Text(
                    _searchQuery.isEmpty
                        ? 'Ingen utfordringer enda'
                        : 'Ingen resultater for "$_searchQuery"',
                  ),
                );
              }
              return ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final challenge = filtered[index];
                  final status = _statusLabel(challenge);
                  final color = _statusColor(challenge);
                  final typeLabel = challenge.type == ChallengeType.countBased
                      ? 'Antallbasert'
                      : 'Destinasjon';

                  return ListTile(
                    title: Text(challenge.name),
                    subtitle: Text(
                      '$typeLabel  ·  ${dateFormat.format(challenge.startDate)} - ${dateFormat.format(challenge.endDate)}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(
                              color: color,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'edit') {
                              context.go('/admin/challenge',
                                  extra: challenge);
                            } else if (value == 'delete') {
                              _confirmDelete(challenge);
                            }
                          },
                          itemBuilder: (_) => [
                            const PopupMenuItem(
                                value: 'edit', child: Text('Rediger')),
                            const PopupMenuItem(
                                value: 'delete', child: Text('Slett')),
                          ],
                        ),
                      ],
                    ),
                    onTap: () =>
                        context.go('/admin/challenge', extra: challenge),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  void _confirmDelete(Challenge challenge) {
    final parentContext = context;
    showDialog(
      context: parentContext,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Slett utfordring'),
        content:
            Text('Er du sikker p\u00e5 at du vil slette "${challenge.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Avbryt'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await FirestoreService().deleteChallenge(challenge.id);
              if (parentContext.mounted) {
                ScaffoldMessenger.of(parentContext).showSnackBar(
                  SnackBar(content: Text('${challenge.name} slettet')),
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

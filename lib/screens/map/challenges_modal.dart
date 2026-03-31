import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../models/challenge_model.dart';
import '../../models/destination_model.dart';
import '../../providers/challenge_provider.dart';
import '../../providers/destination_provider.dart';

class ChallengesModal extends ConsumerStatefulWidget {
  final void Function(Destination destination) onFlyToDestination;

  const ChallengesModal({super.key, required this.onFlyToDestination});

  @override
  ConsumerState<ChallengesModal> createState() => _ChallengesModalState();
}

class _ChallengesModalState extends ConsumerState<ChallengesModal> {
  Challenge? _selectedChallenge;
  final _dateFormat = DateFormat('dd.MM.yyyy');

  @override
  Widget build(BuildContext context) {
    if (_selectedChallenge != null) {
      return _buildDetailView(_selectedChallenge!);
    }
    return _buildListView();
  }

  Widget _buildListView() {
    final challenges = ref.watch(activeChallengesProvider);

    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 16, 16, 16 + MediaQuery.of(context).viewPadding.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Aktive utfordringer',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (challenges.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: Text('Ingen aktive utfordringer')),
            )
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: challenges.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final challenge = challenges[index];
                  final typeLabel =
                      challenge.type == ChallengeType.countBased
                          ? 'Antallbasert'
                          : 'Destinasjon';

                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(challenge.name),
                    subtitle: Text(
                      '$typeLabel  ·  ${_dateFormat.format(challenge.startDate)} - ${_dateFormat.format(challenge.endDate)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        setState(() => _selectedChallenge = challenge),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailView(Challenge challenge) {
    final destinations = ref.watch(destinationsProvider).valueOrNull ?? [];

    Destination? destination;
    if (challenge.type == ChallengeType.destinationSpecific &&
        challenge.destinationId != null) {
      destination = destinations
          .where((d) => d.id == challenge.destinationId)
          .firstOrNull;
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 16, 16, 16 + MediaQuery.of(context).viewPadding.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => setState(() => _selectedChallenge = null),
                child: const Icon(Icons.arrow_back),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  challenge.name,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(challenge.description),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
              const SizedBox(width: 6),
              Text(
                '${_dateFormat.format(challenge.startDate)} - ${_dateFormat.format(challenge.endDate)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (challenge.type == ChallengeType.countBased) ...[
            Row(
              children: [
                const Icon(Icons.hiking, size: 16, color: Colors.grey),
                const SizedBox(width: 6),
                Text(
                  'Sjekk inn ${challenge.requiredCount} ganger innen ${challenge.windowDays} dager',
                ),
              ],
            ),
          ],
          if (challenge.type == ChallengeType.destinationSpecific &&
              destination != null) ...[
            Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: Colors.grey),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    widget.onFlyToDestination(destination!);
                  },
                  child: Text(
                    destination.name,
                    style: TextStyle(
                      color: Colors.green[800],
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

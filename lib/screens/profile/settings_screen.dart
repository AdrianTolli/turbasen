import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../providers/destination_provider.dart';
import '../../providers/theme_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Innstillinger'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/profile'),
        ),
      ),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Feil: $e')),
        data: (user) {
          if (user == null) {
            return const Center(child: Text('Ikke logget inn'));
          }

          final themeMode = ref.watch(themeModeProvider);

          return ListView(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Text('Utseende',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[600])),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      icon: Icon(Icons.brightness_auto),
                      label: Text('System'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      icon: Icon(Icons.light_mode),
                      label: Text('Lys'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      icon: Icon(Icons.dark_mode),
                      label: Text('M\u00f8rk'),
                    ),
                  ],
                  selected: {themeMode},
                  onSelectionChanged: (selected) {
                    ref
                        .read(themeModeProvider.notifier)
                        .setThemeMode(selected.first);
                  },
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Skjul meg p\u00e5 topplistene'),
                subtitle: const Text(
                    'Navnet og bildet ditt vises som "Anonym" p\u00e5 topplistene'),
                value: user.hideOnLeaderboards,
                activeTrackColor: Colors.green.shade200,
                activeThumbColor: Colors.green,
                onChanged: (value) async {
                  final authState = ref.read(authStateProvider).valueOrNull;
                  if (authState == null) return;
                  await ref
                      .read(firestoreServiceProvider)
                      .updateHideOnLeaderboards(authState.uid, value);
                },
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Skjul profilen min fra s\u00f8k'),
                subtitle: const Text(
                    'Andre brukere kan ikke finne deg n\u00e5r de s\u00f8ker etter venner'),
                value: user.hideFromSearch,
                activeTrackColor: Colors.green.shade200,
                activeThumbColor: Colors.green,
                onChanged: (value) async {
                  final authState = ref.read(authStateProvider).valueOrNull;
                  if (authState == null) return;
                  await ref
                      .read(firestoreServiceProvider)
                      .updateUserPrivacy(
                          authState.uid, {'hideFromSearch': value});
                },
              ),
            ],
          );
        },
      ),
    );
  }

}

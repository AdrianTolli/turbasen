import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'models/challenge_model.dart';
import 'models/destination_model.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/admin/admin_challenge_form_screen.dart';
import 'screens/admin/admin_destination_form_screen.dart';
import 'screens/admin/admin_screen.dart';
import 'screens/auth/consent_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/destination/destination_detail_screen.dart';
import 'screens/map/map_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/profile/settings_screen.dart';
import 'screens/social/find_friend_screen.dart';
import 'screens/social/friend_requests_screen.dart';
import 'screens/social/friends_list_screen.dart';
import 'screens/social/social_screen.dart';

final _shellNavigatorKey = GlobalKey<NavigatorState>();
final _shellScreenKey = GlobalKey<_ShellScreenState>();

class _RouterNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

final _routerNotifier = _RouterNotifier();

final routerProvider = Provider<GoRouter>((ref) {
  // Listen to auth/consent/admin changes and notify the router to re-evaluate
  ref.listen(authStateProvider, (_, __) => _routerNotifier.notify());
  ref.listen(isAdminProvider, (_, __) => _routerNotifier.notify());
  ref.listen(
    currentUserProvider.select((v) {
      final user = v.valueOrNull;
      return user?.hasConsented;
    }),
    (_, __) => _routerNotifier.notify(),
  );

  return GoRouter(
    refreshListenable: _routerNotifier,
    redirect: (context, state) {
      final authState = ref.read(authStateProvider);
      final isAdmin = ref.read(isAdminProvider).valueOrNull ?? false;
      final currentUser = ref.read(currentUserProvider).valueOrNull;
      final hasConsented = currentUser?.hasConsented ?? false;

      final isLoggedIn = authState.valueOrNull != null;
      final isOnLogin = state.matchedLocation == '/login';
      final isOnConsent = state.matchedLocation == '/consent';

      if (!isLoggedIn && !isOnLogin) return '/login';
      if (isLoggedIn && isOnLogin) return '/consent';

      // If logged in, user doc exists, but hasn't consented, force consent screen
      if (isLoggedIn && currentUser != null && !hasConsented && !isOnConsent) {
        return '/consent';
      }
      // If consented and on consent screen, go to map
      if (isLoggedIn && hasConsented && isOnConsent) {
        return '/map';
      }

      if (state.matchedLocation.startsWith('/admin') && !isAdmin) return '/map';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/consent',
        builder: (_, __) => const ConsentScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (_, state, child) => _ShellScreen(key: _shellScreenKey, child: child),
        routes: [
          GoRoute(
            path: '/map',
            builder: (_, __) => const MapScreen(),
          ),
          GoRoute(
            path: '/social',
            builder: (_, __) => const SocialScreen(),
            routes: [
              GoRoute(
                path: 'find',
                builder: (_, __) => const FindFriendScreen(),
              ),
              GoRoute(
                path: 'requests',
                builder: (_, __) => const FriendRequestsScreen(),
              ),
              GoRoute(
                path: 'friends',
                builder: (_, __) => const FriendsListScreen(),
              ),
            ],
          ),
          GoRoute(
            path: '/profile',
            builder: (_, __) => const ProfileScreen(),
            routes: [
              GoRoute(
                path: 'settings',
                builder: (_, __) => const SettingsScreen(),
              ),
            ],
          ),
          GoRoute(
            path: '/admin',
            builder: (_, __) => const AdminScreen(),
            routes: [
              GoRoute(
                path: 'destination',
                builder: (_, state) => AdminDestinationFormScreen(
                  destination: state.extra as Destination?,
                ),
              ),
              GoRoute(
                path: 'challenge',
                builder: (_, state) => AdminChallengeFormScreen(
                  challenge: state.extra as Challenge?,
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/destination/:id',
        builder: (_, state) => DestinationDetailScreen(
          destinationId: state.pathParameters['id']!,
        ),
      ),
    ],
    initialLocation: '/map',
  );
});

class _ShellScreen extends ConsumerStatefulWidget {
  final Widget child;

  const _ShellScreen({super.key, required this.child});

  @override
  ConsumerState<_ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends ConsumerState<_ShellScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    MapScreen(),
    SocialScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;

    // If navigating to sub-routes, show the child from GoRouter
    if (location.startsWith('/admin') ||
        location.startsWith('/social/') ||
        location.startsWith('/profile/')) {
      return Scaffold(body: widget.child);
    }

    // Sync index from route
    if (location.startsWith('/profile')) {
      _currentIndex = 2;
    } else if (location == '/social') {
      _currentIndex = 1;
    } else {
      _currentIndex = 0;
    }

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
          switch (index) {
            case 0:
              context.go('/map');
              break;
            case 1:
              context.go('/social');
              break;
            case 2:
              context.go('/profile');
              break;
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map),
            label: 'Kart',
          ),
          NavigationDestination(
            icon: Icon(Icons.people),
            label: 'Feed',
          ),
          NavigationDestination(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class TurbasenApp extends ConsumerWidget {
  const TurbasenApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Turbasen',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.green,
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.green,
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}

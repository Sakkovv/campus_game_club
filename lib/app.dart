import 'package:flutter/material.dart';

import 'core/storage/prefs_storage.dart';
import 'core/theme/app_theme.dart';
import 'features/games/state/games_notifier.dart';
import 'features/games/ui/games_catalog_screen.dart';
import 'features/games/ui/onboarding_screen.dart';
import 'features/lobbies/state/lobbies_notifier.dart';
import 'features/lobbies/state/lobbies_scope.dart';
import 'features/lobbies/ui/lobbies_list_screen.dart';
import 'features/profile/state/auth_notifier.dart';
import 'features/profile/state/profile_scope.dart';
import 'features/profile/state/settings_notifier.dart';
import 'features/profile/ui/login_screen.dart';
import 'features/profile/ui/profile_settings_screen.dart';

/// Корневой виджет: темы, DI-скоупы и AuthGate.
class CampusGameClubApp extends StatelessWidget {
  const CampusGameClubApp({
    super.key,
    required this.prefs,
    required this.auth,
    required this.settings,
    required this.lobbies,
    required this.games,
  });

  final PrefsStorage prefs;
  final AuthNotifier auth;
  final SettingsNotifier settings;
  final LobbiesNotifier lobbies;
  final GamesNotifier games;

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      notifier: auth,
      child: SettingsScope(
        notifier: settings,
        child: LobbiesScope(
          notifier: lobbies,
          child: ListenableBuilder(
            listenable: settings,
            builder: (context, _) => MaterialApp(
              title: 'Campus Game Club',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: settings.themeMode,
              home: AuthGate(prefs: prefs, games: games),
            ),
          ),
        ),
      ),
    );
  }
}

/// Переключает Onboarding / LoginScreen / HomeShell по статусу авторизации.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key, required this.prefs, required this.games});

  final PrefsStorage prefs;
  final GamesNotifier games;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool? _wasAuthenticated;

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    _handleAuthChange(auth);
    final Widget child;
    if (!auth.isRestored) {
      child = const Scaffold(body: Center(child: CircularProgressIndicator()));
    } else if (!widget.prefs.seenOnboarding) {
      child = OnboardingScreen(onGetStarted: _completeOnboarding);
    } else if (!auth.isAuthenticated) {
      child = const LoginScreen();
    } else {
      child = HomeShell(games: widget.games);
    }
    return AuthGateMarker(child: child);
  }

  /// Точка стыковки 1: Onboarding -> Login.
  Future<void> _completeOnboarding() async {
    await widget.prefs.setBool(PrefsStorage.seenOnboardingKey, true);
    if (mounted) setState(() {});
  }

  /// После выхода/401 закрываем открытые поверх маршруты и
  /// после входа подтягиваем ник в настройки.
  void _handleAuthChange(AuthNotifier auth) {
    final was = _wasAuthenticated;
    _wasAuthenticated = auth.isAuthenticated;
    if (was == null || was == auth.isAuthenticated) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (auth.isAuthenticated) {
        SettingsScope.of(context).reload();
      } else {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    });
  }
}

/// Нижняя навигация по трём корневым разделам.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.games});

  final GamesNotifier games;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          GamesCatalogScreen(notifier: widget.games),
          const LobbiesListScreen(),
          const ProfileSettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.videogame_asset_outlined),
            selectedIcon: Icon(Icons.videogame_asset),
            label: 'Игры',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Лобби',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Профиль',
          ),
        ],
      ),
    );
  }
}

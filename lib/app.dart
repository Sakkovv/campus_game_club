import 'package:flutter/material.dart';

import 'core/storage/prefs_storage.dart';
import 'core/theme/app_theme.dart';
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
    this.gamesTab,
    this.onboardingBuilder,
  });

  final PrefsStorage prefs;
  final AuthNotifier auth;
  final SettingsNotifier settings;
  final LobbiesNotifier lobbies;

  /// Вкладка 0 (GamesCatalogScreen Участника А).
  final Widget? gamesTab;

  /// OnboardingScreen Участника А; показывается, пока seen_onboarding=false.
  final WidgetBuilder? onboardingBuilder;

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
              home: AuthGate(
                prefs: prefs,
                gamesTab: gamesTab,
                onboardingBuilder: onboardingBuilder,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Переключает Onboarding / LoginScreen / HomeShell по статусу авторизации.
class AuthGate extends StatefulWidget {
  const AuthGate({
    super.key,
    required this.prefs,
    this.gamesTab,
    this.onboardingBuilder,
  });

  final PrefsStorage prefs;
  final Widget? gamesTab;
  final WidgetBuilder? onboardingBuilder;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool? _wasAuthenticated;

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    _handleAuthChange(auth);
    final onboarding = widget.onboardingBuilder;
    final Widget child;
    if (!auth.isRestored) {
      child = const Scaffold(body: Center(child: CircularProgressIndicator()));
    } else if (onboarding != null && !widget.prefs.seenOnboarding) {
      child = onboarding(context);
    } else if (!auth.isAuthenticated) {
      child = const LoginScreen();
    } else {
      child = HomeShell(gamesTab: widget.gamesTab);
    }
    return AuthGateMarker(child: child);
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
  const HomeShell({super.key, this.gamesTab});

  final Widget? gamesTab;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          widget.gamesTab ?? const _GamesPlaceholder(),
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

/// Временная заглушка, пока не подключён GamesCatalogScreen Участника А.
class _GamesPlaceholder extends StatelessWidget {
  const _GamesPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Игры')),
      body: const Center(child: Text('Каталог игр подключается Участником А')),
    );
  }
}

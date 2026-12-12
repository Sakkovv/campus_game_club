import 'package:flutter/widgets.dart';

import 'auth_notifier.dart';
import 'settings_notifier.dart';

/// Делает [AuthNotifier] доступным всем маршрутам.
class AuthScope extends InheritedNotifier<AuthNotifier> {
  const AuthScope({
    super.key,
    required AuthNotifier super.notifier,
    required super.child,
  });

  static AuthNotifier of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AuthScope>();
    assert(scope != null, 'AuthScope не найден в дереве виджетов');
    // Notifier обязателен в конструкторе, поэтому при наличии scope он не null.
    return scope!.notifier!;
  }
}

/// Делает [SettingsNotifier] доступным всем маршрутам.
class SettingsScope extends InheritedNotifier<SettingsNotifier> {
  const SettingsScope({
    super.key,
    required SettingsNotifier super.notifier,
    required super.child,
  });

  static SettingsNotifier of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SettingsScope>();
    assert(scope != null, 'SettingsScope не найден в дереве виджетов');
    // Notifier обязателен в конструкторе, поэтому при наличии scope он не null.
    return scope!.notifier!;
  }
}

/// Метка: виджет находится внутри AuthGate (используется LoginScreen).
class AuthGateMarker extends InheritedWidget {
  const AuthGateMarker({super.key, required super.child});

  static bool isInside(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AuthGateMarker>() != null;

  @override
  bool updateShouldNotify(AuthGateMarker oldWidget) => false;
}

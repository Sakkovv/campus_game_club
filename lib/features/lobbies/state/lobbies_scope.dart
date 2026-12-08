import 'package:flutter/widgets.dart';

import 'lobbies_notifier.dart';

/// Делает [LobbiesNotifier] доступным всем маршрутам приложения.
class LobbiesScope extends InheritedNotifier<LobbiesNotifier> {
  const LobbiesScope({
    super.key,
    required LobbiesNotifier super.notifier,
    required super.child,
  });

  static LobbiesNotifier of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LobbiesScope>();
    assert(scope != null, 'LobbiesScope не найден в дереве виджетов');
    // Notifier обязателен в конструкторе, поэтому при наличии scope он не null.
    return scope!.notifier!;
  }
}

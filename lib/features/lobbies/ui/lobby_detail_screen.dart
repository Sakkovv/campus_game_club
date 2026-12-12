import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/lobby_with_game.dart';
import '../state/lobbies_notifier.dart';
import '../state/lobbies_scope.dart';
import 'lobby_form_screen.dart';
import 'lobby_widgets.dart';

/// Карточка комнаты: детали, копирование кода, редактирование и удаление.
class LobbyDetailScreen extends StatelessWidget {
  const LobbyDetailScreen({super.key, required this.lobbyId});

  final String lobbyId;

  Future<void> _copyCode(BuildContext context, String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Код $code скопирован')));
  }

  Future<void> _confirmDelete(
    BuildContext context,
    LobbiesNotifier notifier,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Удалить лобби?'),
        content: const Text('Комната будет удалена для всех участников.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final ok = await notifier.deleteLobby(lobbyId);
    if (ok) {
      navigator.pop();
      messenger.showSnackBar(const SnackBar(content: Text('Лобби удалено')));
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text(notifier.errorMessage ?? 'Ошибка удаления')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifier = LobbiesScope.of(context);
    final item = notifier.findById(lobbyId);
    if (item == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const StatusMessage(
          icon: Icons.search_off,
          title: 'Лобби не найдено',
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(item.gameTitle),
        actions: _buildActions(context, notifier, item),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(item: item),
            const SizedBox(height: 16),
            _CodeCard(
              code: item.lobby.lobbyCode,
              onCopy: () => _copyCode(context, item.lobby.lobbyCode),
            ),
            const SizedBox(height: 16),
            _DetailsCard(item: item),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildActions(
    BuildContext context,
    LobbiesNotifier notifier,
    LobbyWithGame item,
  ) {
    if (notifier.isMutating) {
      return const [
        Padding(
          padding: EdgeInsets.all(16),
          child: SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ];
    }
    return [
      IconButton(
        tooltip: 'Редактировать',
        icon: const Icon(Icons.edit_outlined),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => LobbyFormScreen(lobby: item.lobby),
          ),
        ),
      ),
      IconButton(
        tooltip: 'Удалить',
        icon: const Icon(Icons.delete_outline),
        onPressed: () => _confirmDelete(context, notifier),
      ),
    ];
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.item});

  final LobbyWithGame item;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GameThumb(url: item.gameThumb, size: 72),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.gameTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text('Формат: ${item.lobby.format}'),
            ],
          ),
        ),
      ],
    );
  }
}

class _CodeCard extends StatelessWidget {
  const _CodeCard({required this.code, required this.onCopy});

  final String code;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.primaryContainer,
      child: ListTile(
        leading: Icon(Icons.vpn_key, color: scheme.onPrimaryContainer),
        title: Text(
          code,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: scheme.onPrimaryContainer,
            letterSpacing: 2,
          ),
        ),
        subtitle: Text(
          'Код подключения',
          style: TextStyle(color: scheme.onPrimaryContainer),
        ),
        trailing: IconButton(
          tooltip: 'Скопировать код',
          icon: Icon(Icons.copy, color: scheme.onPrimaryContainer),
          onPressed: onCopy,
        ),
      ),
    );
  }
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.item});

  final LobbyWithGame item;

  @override
  Widget build(BuildContext context) {
    final lobby = item.lobby;
    final note = lobby.note;
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Хост'),
            subtitle: Text(lobby.hostNickname),
          ),
          ListTile(
            leading: const Icon(Icons.schedule),
            title: const Text('Начало'),
            subtitle: Text(formatLobbyTime(lobby.startTime)),
          ),
          ListTile(
            leading: const Icon(Icons.group_add_outlined),
            title: const Text('Нужно игроков'),
            subtitle: Text('${lobby.playersNeeded}'),
          ),
          if (note != null && note.isNotEmpty)
            ListTile(
              leading: const Icon(Icons.notes),
              title: const Text('Заметка'),
              subtitle: Text(note),
            ),
        ],
      ),
    );
  }
}

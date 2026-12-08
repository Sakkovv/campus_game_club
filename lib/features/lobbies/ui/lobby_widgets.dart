import 'package:flutter/material.dart';

import '../models/lobby_with_game.dart';

String formatLobbyTime(DateTime time) {
  String two(int v) => v.toString().padLeft(2, '0');
  final t = time.toLocal();
  return '${two(t.day)}.${two(t.month)}.${t.year} ${two(t.hour)}:${two(t.minute)}';
}

/// Миниатюра игры или заглушка, если картинки нет / она не загрузилась.
class GameThumb extends StatelessWidget {
  const GameThumb({super.key, required this.url, this.size = 56});

  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final placeholder = Container(
      width: size,
      height: size,
      color: scheme.secondaryContainer,
      child: Icon(Icons.sports_esports, color: scheme.onSecondaryContainer),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: url.isEmpty
          ? placeholder
          : Image.network(
              url,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
  }
}

/// Карточка лобби в списке / сетке.
class LobbyTile extends StatelessWidget {
  const LobbyTile({super.key, required this.item, required this.onTap});

  final LobbyWithGame item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final lobby = item.lobby;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GameThumb(url: item.gameThumb),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.gameTitle, style: text.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      '${lobby.format} · ${formatLobbyTime(lobby.startTime)}',
                    ),
                    Text(
                      'Хост: ${lobby.hostNickname} · нужно игроков: '
                      '${lobby.playersNeeded}',
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

/// Заглушка состояния: иконка, текст и необязательная кнопка «Повторить».
class StatusMessage extends StatelessWidget {
  const StatusMessage({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onRetry,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final retry = onRetry;
    final sub = subtitle;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (sub != null) ...[
              const SizedBox(height: 8),
              Text(sub, textAlign: TextAlign.center),
            ],
            if (retry != null) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: retry,
                icon: const Icon(Icons.refresh),
                label: const Text('Повторить попытку'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

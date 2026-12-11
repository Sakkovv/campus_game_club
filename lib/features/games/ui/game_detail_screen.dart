import 'package:flutter/material.dart';

import '../models/game.dart';
import '../models/game_detail.dart';
import '../state/games_notifier.dart';

class GameDetailScreen extends StatefulWidget {
  const GameDetailScreen({
    required this.game,
    required this.notifier,
    this.onCreateLobby,
    super.key,
  });

  final Game game;
  final GamesNotifier notifier;
  final ValueChanged<Game>? onCreateLobby;

  @override
  State<GameDetailScreen> createState() => _GameDetailScreenState();
}

class _GameDetailScreenState extends State<GameDetailScreen> {
  late Future<GameDetail> _detailFuture;

  @override
  void initState() {
    super.initState();
    _detailFuture = widget.notifier.fetchGameDetail(widget.game.gameId);
  }

  void _reload() {
    setState(() {
      _detailFuture = widget.notifier.fetchGameDetail(widget.game.gameId);
    });
  }

  void _handleCreateLobby() {
    final callback = widget.onCreateLobby;
    if (callback != null) {
      callback(widget.game);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Create lobby selected for ${widget.game.title}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final game = widget.game;
    final isFree = game.salePrice == '0.00';

    return Scaffold(
      appBar: AppBar(title: Text(game.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: game.thumb.isNotEmpty
                  ? Image.network(
                      game.thumb,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: theme.colorScheme.surfaceContainerHighest,
                        child: const Icon(Icons.videogame_asset, size: 48),
                      ),
                    )
                  : Container(
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: const Icon(Icons.videogame_asset, size: 48),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            game.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              Chip(
                avatar: const Icon(Icons.sell_outlined, size: 18),
                label: Text(isFree ? 'Free' : '\$${game.salePrice}'),
              ),
              if (game.metacriticScore > 0)
                Chip(
                  avatar: const Icon(Icons.star_outline, size: 18),
                  label: Text('Metacritic ${game.metacriticScore}'),
                ),
              if (game.steamRatingText != null &&
                  game.steamRatingText!.isNotEmpty)
                Chip(
                  avatar: const Icon(Icons.thumb_up_outlined, size: 18),
                  label: Text(game.steamRatingText!),
                ),
            ],
          ),
          const SizedBox(height: 20),
          FutureBuilder<GameDetail>(
            future: _detailFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              if (snapshot.hasError) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: <Widget>[
                        const Text('Could not load live store details'),
                        const SizedBox(height: 8),
                        OutlinedButton(
                          onPressed: _reload,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final detail = snapshot.data!;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Store Summary',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          const Text('Cheapest price ever'),
                          Text(
                            '\$${detail.cheapestPriceEver}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          const Text('Active store deals'),
                          Text(
                            '${detail.dealsCount}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _handleCreateLobby,
            icon: const Icon(Icons.group_add),
            label: const Text('Create Lobby for This Game'),
          ),
        ],
      ),
    );
  }
}

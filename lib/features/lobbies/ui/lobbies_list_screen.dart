import 'package:flutter/material.dart';

import '../../../core/state/load_status.dart';
import '../models/lobby.dart';
import '../models/lobby_with_game.dart';
import '../state/lobbies_notifier.dart';
import '../state/lobbies_scope.dart';
import 'lobby_detail_screen.dart';
import 'lobby_form_screen.dart';
import 'lobby_widgets.dart';

/// Список активных лобби кампуса с фильтром по формату.
class LobbiesListScreen extends StatefulWidget {
  const LobbiesListScreen({super.key});

  static const double gridBreakpoint = 600;

  @override
  State<LobbiesListScreen> createState() => _LobbiesListScreenState();
}

class _LobbiesListScreenState extends State<LobbiesListScreen> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final notifier = LobbiesScope.of(context);
    if (notifier.status == LoadStatus.initial) {
      WidgetsBinding.instance.addPostFrameCallback((_) => notifier.load());
    }
  }

  void _openDetail(LobbyWithGame item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LobbyDetailScreen(lobbyId: item.lobby.id),
      ),
    );
  }

  void _openCreate() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const LobbyFormScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final notifier = LobbiesScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Лобби'),
        actions: [
          IconButton(
            tooltip: 'Обновить',
            onPressed: notifier.status == LoadStatus.loading
                ? null
                : notifier.load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreate,
        icon: const Icon(Icons.add),
        label: const Text('Создать'),
      ),
      body: Column(
        children: [
          _FormatFilter(notifier: notifier),
          Expanded(child: _buildBody(notifier)),
        ],
      ),
    );
  }

  Widget _buildBody(LobbiesNotifier notifier) {
    switch (notifier.status) {
      case LoadStatus.initial:
      case LoadStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case LoadStatus.error:
        return _ErrorView(notifier: notifier);
      case LoadStatus.empty:
        return StatusMessage(
          icon: Icons.groups_outlined,
          title: 'Пока нет ни одного лобби',
          subtitle: 'Создайте первую комнату и соберите команду',
          onRetry: notifier.load,
        );
      case LoadStatus.data:
        final items = notifier.items;
        if (items.isEmpty) {
          return const StatusMessage(
            icon: Icons.filter_alt_off_outlined,
            title: 'Нет лобби с таким форматом',
          );
        }
        return RefreshIndicator(
          onRefresh: notifier.load,
          child: _AdaptiveLobbyList(items: items, onTap: _openDetail),
        );
    }
  }
}

class _FormatFilter extends StatelessWidget {
  const _FormatFilter({required this.notifier});

  final LobbiesNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final selected = notifier.formatFilter;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          for (final format in <String?>[null, ...Lobby.formats])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(format ?? 'Все'),
                selected: selected == format,
                onSelected: (_) => notifier.setFormatFilter(format),
              ),
            ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.notifier});

  final LobbiesNotifier notifier;

  @override
  Widget build(BuildContext context) {
    return switch (notifier.errorKind) {
      LobbiesErrorKind.offline => StatusMessage(
        icon: Icons.wifi_off,
        title: 'Нет подключения к сети',
        subtitle: 'Лобби недоступны офлайн. Проверьте интернет.',
        onRetry: notifier.load,
      ),
      LobbiesErrorKind.server => StatusMessage(
        icon: Icons.cloud_off,
        title: 'Ошибка сервера ${notifier.errorCode ?? ''}'.trim(),
        subtitle: notifier.errorMessage,
        onRetry: notifier.load,
      ),
      _ => StatusMessage(
        icon: Icons.error_outline,
        title: 'Не удалось загрузить лобби',
        subtitle: notifier.errorMessage,
        onRetry: notifier.load,
      ),
    };
  }
}

/// Список на телефоне, две колонки при ширине >= 600 px.
class _AdaptiveLobbyList extends StatelessWidget {
  const _AdaptiveLobbyList({required this.items, required this.onTap});

  final List<LobbyWithGame> items;
  final ValueChanged<LobbyWithGame> onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= LobbiesListScreen.gridBreakpoint
            ? 2
            : 1;
        final rows = (items.length / columns).ceil();
        return ListView.builder(
          key: ValueKey('lobbies-columns-$columns'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
          itemCount: rows,
          itemBuilder: (context, row) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildRow(row, columns),
          ),
        );
      },
    );
  }

  Widget _buildRow(int row, int columns) {
    final cells = <Widget>[];
    for (var c = 0; c < columns; c++) {
      final index = row * columns + c;
      if (c > 0) cells.add(const SizedBox(width: 12));
      cells.add(
        Expanded(
          child: index < items.length
              ? LobbyTile(item: items[index], onTap: () => onTap(items[index]))
              : const SizedBox.shrink(),
        ),
      );
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: cells);
  }
}

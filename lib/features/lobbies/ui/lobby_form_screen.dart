import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../profile/state/profile_scope.dart';
import '../models/lobby.dart';
import '../state/lobbies_scope.dart';
import 'lobby_widgets.dart';

/// Форма создания (lobby == null) и редактирования лобби.
class LobbyFormScreen extends StatefulWidget {
  const LobbyFormScreen({super.key, this.initialGameId, this.lobby});

  /// Предзаполнение из GameDetailScreen («Собрать команду»).
  final String? initialGameId;
  final Lobby? lobby;

  bool get isEdit => lobby != null;

  @override
  State<LobbyFormScreen> createState() => _LobbyFormScreenState();
}

class _LobbyFormScreenState extends State<LobbyFormScreen> {
  static final RegExp _codePattern = RegExp(r'^[A-Z0-9]{2,8}-[0-9]{3,6}$');

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _gameIdController;
  late final TextEditingController _hostController;
  late final TextEditingController _playersController;
  late final TextEditingController _codeController;
  late final TextEditingController _noteController;
  late String _format;
  late DateTime _startTime;
  bool _hostPrefilled = false;

  @override
  void initState() {
    super.initState();
    final lobby = widget.lobby;
    _gameIdController = TextEditingController(
      text: lobby?.gameId ?? widget.initialGameId ?? '',
    );
    _hostController = TextEditingController(text: lobby?.hostNickname ?? '');
    _playersController = TextEditingController(
      text: '${lobby?.playersNeeded ?? 4}',
    );
    _codeController = TextEditingController(
      text: lobby?.lobbyCode ?? 'KBTU-${100 + Random().nextInt(900)}',
    );
    _noteController = TextEditingController(text: lobby?.note ?? '');
    _format = lobby?.format ?? Lobby.formats.first;
    _startTime =
        lobby?.startTime ?? DateTime.now().add(const Duration(hours: 1));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hostPrefilled && _hostController.text.isEmpty) {
      _hostController.text = SettingsScope.of(context).nickname;
    }
    _hostPrefilled = true;
  }

  @override
  void dispose() {
    _gameIdController.dispose();
    _hostController.dispose();
    _playersController.dispose();
    _codeController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickStartTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _startTime.isBefore(now) ? now : _startTime,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_startTime),
    );
    if (time == null) return;
    setState(() {
      _startTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Lobby _buildLobby() {
    final note = _noteController.text.trim();
    return Lobby(
      id: widget.lobby?.id ?? '',
      gameId: _gameIdController.text.trim(),
      hostNickname: _hostController.text.trim(),
      format: _format,
      startTime: _startTime,
      playersNeeded: int.parse(_playersController.text.trim()),
      lobbyCode: _codeController.text.trim().toUpperCase(),
      note: note.isEmpty ? null : note,
    );
  }

  Future<void> _submit() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    final notifier = LobbiesScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final lobby = _buildLobby();
    final ok = widget.isEdit
        ? await notifier.updateLobby(lobby)
        : await notifier.createLobby(lobby);
    if (ok) {
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(widget.isEdit ? 'Лобби обновлено' : 'Лобби создано'),
        ),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text(notifier.errorMessage ?? 'Ошибка сохранения')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = LobbiesScope.of(context).isMutating;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEdit ? 'Редактировать лобби' : 'Новое лобби'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ..._buildFields(),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: isLoading ? null : _submit,
                  child: isLoading
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(widget.isEdit ? 'Сохранить' : 'Создать лобби'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildFields() {
    const gap = SizedBox(height: 16);
    return [
      TextFormField(
        controller: _gameIdController,
        decoration: const InputDecoration(
          labelText: 'ID игры (CheapShark)',
          prefixIcon: Icon(Icons.sports_esports),
        ),
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (v) =>
            (v == null || v.trim().isEmpty) ? 'Укажите ID игры' : null,
      ),
      gap,
      TextFormField(
        controller: _hostController,
        decoration: const InputDecoration(
          labelText: 'Ник хоста',
          prefixIcon: Icon(Icons.person_outline),
        ),
        textInputAction: TextInputAction.next,
        validator: _validateNickname,
      ),
      gap,
      DropdownButtonFormField<String>(
        initialValue: _format,
        decoration: const InputDecoration(labelText: 'Формат'),
        items: [
          for (final f in Lobby.formats)
            DropdownMenuItem(value: f, child: Text(f)),
        ],
        onChanged: (v) => setState(() => _format = v ?? _format),
      ),
      gap,
      _StartTimeField(value: _startTime, onTap: _pickStartTime),
      gap,
      TextFormField(
        controller: _playersController,
        decoration: const InputDecoration(
          labelText: 'Сколько игроков нужно',
          prefixIcon: Icon(Icons.group_add_outlined),
        ),
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: _validatePlayers,
      ),
      gap,
      TextFormField(
        controller: _codeController,
        decoration: const InputDecoration(
          labelText: 'Код подключения',
          helperText: 'Например, KBTU-123',
          prefixIcon: Icon(Icons.vpn_key_outlined),
        ),
        textCapitalization: TextCapitalization.characters,
        validator: (v) => _codePattern.hasMatch((v ?? '').trim().toUpperCase())
            ? null
            : 'Формат кода: KBTU-123',
      ),
      gap,
      TextFormField(
        controller: _noteController,
        decoration: const InputDecoration(
          labelText: 'Заметка (необязательно)',
          prefixIcon: Icon(Icons.notes),
        ),
        maxLength: 200,
        maxLines: 3,
        minLines: 1,
      ),
    ];
  }

  String? _validateNickname(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Укажите ник';
    if (v.length < 3) return 'Минимум 3 символа';
    return null;
  }

  String? _validatePlayers(String? value) {
    final n = int.tryParse(value?.trim() ?? '');
    if (n == null) return 'Введите число';
    if (n < 1 || n > 20) return 'От 1 до 20 игроков';
    return null;
  }
}

class _StartTimeField extends StatelessWidget {
  const _StartTimeField({required this.value, required this.onTap});

  final DateTime value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Время начала',
          prefixIcon: Icon(Icons.schedule),
          suffixIcon: Icon(Icons.edit_calendar_outlined),
        ),
        child: Text(formatLobbyTime(value)),
      ),
    );
  }
}

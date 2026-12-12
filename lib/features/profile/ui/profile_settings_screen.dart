import 'dart:io';

import 'package:flutter/material.dart';

import '../state/profile_scope.dart';
import '../state/settings_notifier.dart';
import 'about_screen.dart';

/// Настройки профиля: аватар, никнейм, тема, выход.
class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final auth = AuthScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Выйти из аккаунта?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Выйти'),
          ),
        ],
      ),
    );
    if (confirmed == true) await auth.logout();
  }

  @override
  Widget build(BuildContext context) {
    final settings = SettingsScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _AvatarSection(settings: settings),
          const SizedBox(height: 24),
          _NicknameForm(settings: settings),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Тёмная тема'),
                  value: settings.isDarkMode,
                  onChanged: settings.setDarkMode,
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('О приложении'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AboutScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => _confirmLogout(context),
            icon: const Icon(Icons.logout),
            label: const Text('Выйти'),
          ),
        ],
      ),
    );
  }
}

class _AvatarSection extends StatelessWidget {
  const _AvatarSection({required this.settings});

  final SettingsNotifier settings;

  Future<void> _pick(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await settings.pickAvatar();
    if (!ok) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Не удалось выбрать изображение')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final path = settings.avatarPath;
    final file = path == null ? null : File(path);
    final hasImage = file != null && file.existsSync();
    final nick = settings.nickname;
    return Column(
      children: [
        CircleAvatar(
          radius: 48,
          backgroundImage: hasImage ? FileImage(file) : null,
          child: hasImage
              ? null
              : Text(
                  nick.isEmpty ? '?' : nick.characters.first.toUpperCase(),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: settings.canPickAvatar && !settings.isPickingAvatar
              ? () => _pick(context)
              : null,
          icon: const Icon(Icons.photo_library_outlined),
          label: const Text('Сменить аватар'),
        ),
      ],
    );
  }
}

class _NicknameForm extends StatefulWidget {
  const _NicknameForm({required this.settings});

  final SettingsNotifier settings;

  @override
  State<_NicknameForm> createState() => _NicknameFormState();
}

class _NicknameFormState extends State<_NicknameForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller = TextEditingController(
    text: widget.settings.nickname,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    FocusScope.of(context).unfocus();
    final messenger = ScaffoldMessenger.of(context);
    await widget.settings.setNickname(_controller.text);
    messenger.showSnackBar(const SnackBar(content: Text('Никнейм сохранён')));
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: TextFormField(
        controller: _controller,
        decoration: InputDecoration(
          labelText: 'Никнейм',
          prefixIcon: const Icon(Icons.badge_outlined),
          suffixIcon: IconButton(
            tooltip: 'Сохранить',
            icon: const Icon(Icons.check),
            onPressed: _save,
          ),
        ),
        onFieldSubmitted: (_) => _save(),
        validator: (v) {
          final value = v?.trim() ?? '';
          if (value.length < 3) return 'Минимум 3 символа';
          if (value.length > 20) return 'Максимум 20 символов';
          return null;
        },
      ),
    );
  }
}

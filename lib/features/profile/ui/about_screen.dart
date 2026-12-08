import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/config/app_env.dart';

/// Сведения о разработчиках, версии, сборке и коммите.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  static const _developers = [
    ('Участник А', '@Sakkovv', 'Каталог игр, кэш, сеть'),
    ('Участник Б', '@r4spb3rr1', 'Лобби, авторизация, профиль'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('О приложении')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _AboutHeader(),
          const SizedBox(height: 16),
          Card(
            child: FutureBuilder<PackageInfo>(
              future: _info,
              builder: (context, snapshot) => _BuildInfo(info: snapshot.data),
            ),
          ),
          const SizedBox(height: 16),
          Text('Команда', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (final (role, handle, area) in _developers)
                  ListTile(
                    leading: const Icon(Icons.person),
                    title: Text('$role · $handle'),
                    subtitle: Text(area),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutHeader extends StatelessWidget {
  const _AboutHeader();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Icon(
          Icons.sports_esports,
          size: 64,
          color: Theme.of(context).colorScheme.primary,
        ),
        Text('Campus Game Club', style: text.headlineSmall),
        Text(
          'Каталог игр и лобби для студентов КБТУ',
          textAlign: TextAlign.center,
          style: text.bodyMedium,
        ),
      ],
    );
  }
}

class _BuildInfo extends StatelessWidget {
  const _BuildInfo({required this.info});

  final PackageInfo? info;

  @override
  Widget build(BuildContext context) {
    final data = info;
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.tag),
          title: const Text('Версия'),
          subtitle: Text(
            data == null ? '…' : '${data.version} (build ${data.buildNumber})',
          ),
        ),
        const ListTile(
          leading: Icon(Icons.commit),
          title: Text('Коммит'),
          subtitle: Text(AppEnv.gitCommit),
        ),
        const ListTile(
          leading: Icon(Icons.cloud_outlined),
          title: Text('Источник данных'),
          subtitle: Text(
            AppEnv.useFakes ? 'Офлайн (USE_FAKES=true)' : 'REST API',
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/settings_provider.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/menu_tile.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const version = '1.0.0';

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          const SectionHeader('Обучение'),
          MenuTile(
            title: 'Язык и уровень',
            subtitle: 'Меняются в профиле и сохраняются в аккаунте',
            icon: Icons.school_outlined,
            onTap: () => Navigator.pushNamed(context, '/profile'),
          ),
          const SectionHeader('Внешний вид'),
          MenuTile(
            key: const Key('text-size'),
            title: 'Размер текста',
            subtitle: settings.textSize.label,
            icon: Icons.text_fields_rounded,
            onTap: () => _chooseTextSize(context, settings),
          ),
          const SectionHeader('Приложение'),
          MenuTile(
            title: 'О приложении',
            subtitle: 'Версия $version',
            icon: Icons.info_outline_rounded,
            onTap: () => _showAbout(context),
          ),
          MenuTile(
            title: 'Сбросить настройки',
            subtitle: 'Вернуть размер текста по умолчанию',
            icon: Icons.restart_alt_rounded,
            onTap: () async {
              await settings.reset();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Настройки сброшены')),
              );
            },
          ),
          MenuTile(
            title: 'Выйти из аккаунта',
            subtitle: 'Вход понадобится снова',
            icon: Icons.logout_rounded,
            color: Colors.red,
            onTap: () => confirmLogout(context),
          ),
        ],
      ),
    );
  }

  Future<void> _chooseTextSize(
    BuildContext context,
    SettingsProvider settings,
  ) async {
    final size = await showChoiceSheet<TextSize>(
      context,
      title: 'Размер текста',
      options: TextSize.values,
      selected: settings.textSize,
      label: (size) => size.label,
    );
    if (size != null) await settings.setTextSize(size);
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'PolyglotJoy',
      applicationVersion: version,
      applicationIcon: const Icon(Icons.translate, color: Color(0xFF6366F1)),
      children: const [
        Text(
          'Уроки и тесты по английскому языку. '
          'Flutter-приложение и Django REST API, командный проект.',
        ),
      ],
    );
  }
}

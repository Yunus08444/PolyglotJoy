import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/profile_provider.dart';
import '../../widgets/dialogs.dart';
import '../../widgets/menu_tile.dart';
import 'widgets/edit_name_dialog.dart';
import 'widgets/profile_header.dart';
import 'widgets/stats_section.dart';

const _languages = [
  'Английский',
  'Испанский',
  'Французский',
  'Немецкий',
  'Китайский',
  'Японский',
  'Корейский',
];

const _levels = [
  'Начинающий (A1)',
  'Элементарный (A2)',
  'Средний (B1)',
  'Выше среднего (B2)',
  'Продвинутый (C1)',
  'Профессиональный (C2)',
];

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Points may have changed while the app was in the background
    if (state == AppLifecycleState.resumed) _reload();
  }

  Future<void> _reload() => context.read<ProfileProvider>().loadStats();

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final profile = context.watch<ProfileProvider>();

    if (user == null) {
      return const Scaffold(body: Center(child: Text('Войдите в аккаунт')));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 260,
              pinned: true,
              backgroundColor: const Color(0xFF6366F1),
              flexibleSpace: FlexibleSpaceBar(
                background: ProfileHeader(
                  user: user,
                  isSaving: profile.isSaving,
                  onEditName: () => _editName(user),
                  onPickPhoto: _pickPhoto,
                ),
              ),
            ),
            SliverToBoxAdapter(child: _content(profile)),
          ],
        ),
      ),
    );
  }

  Widget _content(ProfileProvider profile) {
    final stats = profile.stats;
    final achieved = stats.achievements.where((a) => a.achieved).length;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          if (profile.isLoading)
            const LinearProgressIndicator(minHeight: 2)
          else if (profile.error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                profile.error!,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: StatsRow(stats: stats),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ProgressCard(stats: stats),
          ),
          const SectionHeader('Обучение'),
          MenuTile(
            title: 'Изучаемый язык',
            subtitle: stats.language,
            icon: Icons.language,
            color: const Color(0xFF06B6D4),
            onTap: () => _choose(
              title: 'Выберите язык для изучения',
              options: _languages,
              selected: stats.language,
              save: profile.setLanguage,
              success: 'Язык сохранён',
            ),
          ),
          MenuTile(
            title: 'Уровень владения',
            subtitle: stats.level,
            icon: Icons.school,
            color: const Color(0xFF10B981),
            onTap: () => _choose(
              title: 'Ваш уровень владения',
              options: _levels,
              selected: stats.level,
              save: profile.setLevel,
              success: 'Уровень сохранён',
            ),
          ),
          MenuTile(
            title: 'Достижения',
            subtitle: '$achieved/${stats.achievements.length} получено',
            icon: Icons.emoji_events,
            color: const Color(0xFFF59E0B),
            onTap: () => showDialog<void>(
              context: context,
              builder: (_) => AchievementsDialog(stats: stats),
            ),
          ),
          const SectionHeader('Аккаунт'),
          MenuTile(
            title: 'Настройки',
            subtitle: 'Размер текста, о приложении',
            icon: Icons.settings,
            color: const Color(0xFF8B5CF6),
            onTap: () => Navigator.pushNamed(context, '/settings'),
          ),
          MenuTile(
            title: 'Выйти из аккаунта',
            subtitle: 'Вход понадобится снова',
            icon: Icons.logout,
            color: Colors.red,
            onTap: () => confirmLogout(context),
          ),
          const SizedBox(height: 20),
          Text(
            'PolyglotJoy © 2026',
            style: TextStyle(color: Colors.grey[400], fontSize: 12),
          ),
        ],
      ),
    );
  }

  Future<void> _choose({
    required String title,
    required List<String> options,
    required String selected,
    required Future<bool> Function(String) save,
    required String success,
  }) async {
    final choice = await showChoiceSheet<String>(
      context,
      title: title,
      options: options,
      selected: selected,
      label: (option) => option,
    );
    if (choice == null || choice == selected) return;
    final ok = await save(choice);
    if (mounted) showResult(context, ok, success);
  }

  Future<void> _editName(User user) async {
    final name = await showEditNameDialog(
      context,
      firstName: user.firstName ?? '',
      lastName: user.lastName ?? '',
    );
    if (name == null || !mounted) return;
    final (first, last) = name;
    if (first.isEmpty && last.isEmpty) return;

    final ok = await context.read<ProfileProvider>().updateName(
      firstName: first.isEmpty ? null : first,
      lastName: last.isEmpty ? null : last,
    );
    if (!mounted) return;
    if (ok) await context.read<AuthProvider>().tryAutoLogin();
    if (mounted) showResult(context, ok, 'Имя обновлено');
  }

  Future<void> _pickPhoto() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1024,
    );
    if (picked == null || !mounted) return;

    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    final ok = await context.read<ProfileProvider>().uploadPhoto(
      bytes,
      picked.name.isEmpty ? 'profile_photo.jpg' : picked.name,
    );
    if (!mounted) return;
    if (ok) await context.read<AuthProvider>().tryAutoLogin();
    if (mounted) showResult(context, ok, 'Фото обновлено');
  }
}

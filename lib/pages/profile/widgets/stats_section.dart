import 'package:flutter/material.dart';

import '../../../models/user_stats.dart';

const _accent = Color(0xFF6366F1);

BoxDecoration _card({double radius = 20, double alpha = 0.05}) => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(radius),
  boxShadow: [
    BoxShadow(
      color: Colors.black.withValues(alpha: alpha),
      blurRadius: 10,
      offset: const Offset(0, 2),
    ),
  ],
);

/// Three counters in a row: lessons, streak and points.
class StatsRow extends StatelessWidget {
  const StatsRow({super.key, required this.stats});

  final UserStats stats;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatCard(Icons.menu_book, stats.completedLessons, 'уроков'),
        _StatCard(Icons.local_fire_department, stats.streakDays, 'дней подряд'),
        _StatCard(Icons.stars, stats.totalPoints, 'очков'),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(this.icon, this.value, this.caption);

  final IconData icon;
  final int value;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: _card(radius: 16, alpha: 0.03),
        child: Column(
          children: [
            Icon(icon, color: _accent, size: 24),
            const SizedBox(height: 8),
            Text(
              '$value',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(
              caption,
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}

/// Course progress bar: completed lessons out of [totalLessons].
class ProgressCard extends StatelessWidget {
  const ProgressCard({super.key, required this.stats});

  final UserStats stats;

  @override
  Widget build(BuildContext context) {
    final grey = TextStyle(color: Colors.grey[600]);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.trending_up, color: _accent),
              SizedBox(width: 8),
              Text(
                'Прогресс обучения',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: stats.courseProgress,
            backgroundColor: Colors.grey[200],
            color: _accent,
            borderRadius: BorderRadius.circular(10),
            minHeight: 8,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${(stats.courseProgress * 100).round()}% завершено',
                style: grey,
              ),
              Text(
                '${stats.completedLessons}/$totalLessons уроков',
                style: grey,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// List of achievements with progress towards each goal.
class AchievementsDialog extends StatelessWidget {
  const AchievementsDialog({super.key, required this.stats});

  final UserStats stats;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Достижения', textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final achievement in stats.achievements)
            _AchievementRow(achievement),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Закрыть'),
        ),
      ],
    );
  }
}

class _AchievementRow extends StatelessWidget {
  const _AchievementRow(this.achievement);

  final Achievement achievement;

  @override
  Widget build(BuildContext context) {
    final done = achievement.achieved;
    final color = done ? achievement.color : Colors.grey;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(achievement.icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(achievement.title, style: TextStyle(color: color)),
          ),
          Text(
            '${achievement.value.clamp(0, achievement.goal)}/${achievement.goal}',
            style: TextStyle(color: color, fontSize: 12),
          ),
          const SizedBox(width: 8),
          Icon(
            done ? Icons.check_circle : Icons.lock_outline,
            color: done ? Colors.green : Colors.grey,
            size: 20,
          ),
        ],
      ),
    );
  }
}

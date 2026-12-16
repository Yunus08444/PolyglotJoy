import 'package:flutter/material.dart';

/// Number of lessons in the course; the progress bar and an achievement use it.
const totalLessons = 8;

/// Learning statistics from `GET /api/users/me/stats/`.
class UserStats {
  const UserStats({
    this.completedTests = 0,
    this.completedLessons = 0,
    this.totalPoints = 0,
    this.streakDays = 0,
    this.language = 'Английский',
    this.level = 'Средний (B1)',
  });

  final int completedTests;
  final int completedLessons;
  final int totalPoints;
  final int streakDays;
  final String language;
  final String level;

  factory UserStats.fromJson(Map<String, dynamic> json) => UserStats(
    completedTests: json['completed_tests'] as int? ?? 0,
    completedLessons: json['completed_lessons'] as int? ?? 0,
    totalPoints: json['total_points'] as int? ?? 0,
    streakDays: json['streak_days'] as int? ?? 0,
    language: json['current_language'] as String? ?? 'Английский',
    level: json['level'] as String? ?? 'Средний (B1)',
  );

  UserStats copyWith({String? language, String? level}) => UserStats(
    completedTests: completedTests,
    completedLessons: completedLessons,
    totalPoints: totalPoints,
    streakDays: streakDays,
    language: language ?? this.language,
    level: level ?? this.level,
  );

  /// Share of the course completed, 0..1.
  double get courseProgress => (completedLessons / totalLessons).clamp(0, 1);

  List<Achievement> get achievements => [
    Achievement(
      icon: Icons.local_fire_department,
      title: '7 дней подряд',
      color: Colors.orange,
      value: streakDays,
      goal: 7,
    ),
    Achievement(
      icon: Icons.school,
      title: 'Все $totalLessons уроков',
      color: Colors.blue,
      value: completedLessons,
      goal: totalLessons,
    ),
    Achievement(
      icon: Icons.emoji_events,
      title: '1000 очков',
      color: Colors.amber,
      value: totalPoints,
      goal: 1000,
    ),
    Achievement(
      icon: Icons.quiz,
      title: '5 тестов',
      color: Colors.green,
      value: completedTests,
      goal: 5,
    ),
  ];
}

class Achievement {
  const Achievement({
    required this.icon,
    required this.title,
    required this.color,
    required this.value,
    required this.goal,
  });

  final IconData icon;
  final String title;
  final Color color;
  final int value;
  final int goal;

  bool get achieved => value >= goal;
}

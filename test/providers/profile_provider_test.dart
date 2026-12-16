import 'package:flutter_test/flutter_test.dart';
import 'package:polyglot/models/user_stats.dart';
import 'package:polyglot/providers/profile_provider.dart';
import 'package:polyglot/services/api/profile_api.dart';

class FakeProfileApi implements ProfileApi {
  bool fail = false;
  final saved = <String, String?>{};

  void _check() {
    if (fail) throw Exception('offline');
  }

  @override
  Future<Map<String, dynamic>> getStats() async {
    _check();
    return {
      'completed_tests': 5,
      'completed_lessons': 3,
      'total_points': 140,
      'streak_days': 2,
      'current_language': 'Английский',
      'level': 'Начинающий (A1)',
    };
  }

  @override
  Future<void> updatePreferences({String? language, String? level}) async {
    _check();
    saved['language'] = language;
    saved['level'] = level;
  }

  @override
  Future<void> updateName({String? firstName, String? lastName}) async {
    _check();
    saved['first'] = firstName;
  }

  @override
  Future<void> uploadPhoto(List<int> bytes, String filename) async {
    _check();
    saved['photo'] = filename;
  }
}

void main() {
  late FakeProfileApi api;
  late ProfileProvider provider;

  setUp(() {
    api = FakeProfileApi();
    provider = ProfileProvider(api: api);
  });

  test('loads the stats', () async {
    await provider.loadStats();

    expect(provider.stats.totalPoints, 140);
    expect(provider.stats.level, 'Начинающий (A1)');
    expect(provider.error, isNull);
  });

  test('keeps the old stats and shows an error when offline', () async {
    api.fail = true;

    await provider.loadStats();

    expect(provider.stats.totalPoints, 0);
    expect(provider.error, isNotNull);
  });

  test('saves the level and updates it locally', () async {
    await provider.loadStats();

    final ok = await provider.setLevel('Продвинутый (C1)');

    expect(ok, isTrue);
    expect(api.saved['level'], 'Продвинутый (C1)');
    expect(provider.stats.level, 'Продвинутый (C1)');
    expect(provider.stats.totalPoints, 140);
  });

  test('a failed save reports false and changes nothing', () async {
    await provider.loadStats();
    api.fail = true;

    final ok = await provider.setLanguage('Испанский');

    expect(ok, isFalse);
    expect(provider.stats.language, 'Английский');
    expect(provider.isSaving, isFalse);
  });

  group('UserStats', () {
    test('achievements follow the goals', () {
      const stats = UserStats(completedTests: 5, totalPoints: 999);
      final achieved = {
        for (final a in stats.achievements) a.title: a.achieved,
      };

      expect(achieved['5 тестов'], isTrue);
      expect(achieved['1000 очков'], isFalse);
    });

    test('the lessons achievement can be earned', () {
      const stats = UserStats(completedLessons: totalLessons);

      final lessons = stats.achievements.firstWhere(
        (a) => a.title.contains('уроков'),
      );

      expect(lessons.achieved, isTrue);
      expect(stats.courseProgress, 1);
    });
  });
}

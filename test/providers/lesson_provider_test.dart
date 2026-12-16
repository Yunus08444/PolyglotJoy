import 'package:flutter_test/flutter_test.dart';
import 'package:polyglot/models/lesson.dart';
import 'package:polyglot/providers/lesson_provider.dart';

import '../fakes/fake_lesson_api.dart';

void main() {
  group('LessonProvider', () {
    test('loads lessons into models', () async {
      final provider = LessonProvider(api: FakeLessonApi());

      await provider.loadLessons();

      expect(provider.lessons.map((l) => l.id), [1, 2]);
      expect(provider.lessons.first.subtitle, 'Приветствия');
      expect(provider.isLoading, isFalse);
      expect(provider.error, isNull);
    });

    test('shows a readable error when offline', () async {
      final provider = LessonProvider(api: FakeLessonApi(fail: true));

      await provider.loadLessons();

      expect(provider.lessons, isEmpty);
      expect(provider.error, contains('Проверьте интернет'));
    });
  });

  group('LessonSession', () {
    const lesson = Lesson(id: 1, title: 'Урок 1: Основы');

    Future<LessonSession> started(FakeLessonApi api) async {
      final session = LessonSession(lesson: lesson, api: api);
      await session.load();
      return session;
    }

    test('shuffles options but keeps every one of them', () async {
      final session = await started(FakeLessonApi());

      expect(session.exercises, hasLength(2));
      expect(
        session.exercises.first.options,
        unorderedEquals(['Привет', 'Пока', 'Спасибо']),
      );
    });

    test('counts right and wrong answers', () async {
      final session = await started(FakeLessonApi());

      session.answer('Привет');
      expect(session.currentIndex, 1);
      expect(session.isFinished, isFalse);

      session.answer('Собака');

      expect(session.isFinished, isTrue);
      expect(session.correctAnswers, 1);
      expect(session.wrongIndexes, [1]);
      expect(session.scorePercent, 50);
      expect(session.passed, isFalse);
    });

    test('all right answers pass the lesson', () async {
      final session = await started(FakeLessonApi());

      session.answer('Привет');
      session.answer('Кошка');

      expect(session.scorePercent, 100);
      expect(session.passed, isTrue);
    });

    test('answers after the end are ignored', () async {
      final session = await started(FakeLessonApi());
      session.answer('Привет');
      session.answer('Кошка');

      session.answer('Привет');

      expect(session.correctAnswers, 2);
      expect(session.currentIndex, 2);
    });

    test('marks the lesson as completed on the server', () async {
      final api = FakeLessonApi();
      final session = await started(api);

      await session.complete();

      expect(api.completed, [1]);
      expect(session.isCompleting, isFalse);
    });

    test('a failed completion does not throw', () async {
      final api = FakeLessonApi();
      final session = await started(api);
      api.fail = true;

      await session.complete();

      expect(session.isCompleting, isFalse);
    });
  });
}

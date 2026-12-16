import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polyglot/pages/lessons/lesson_detail_page.dart';
import 'package:polyglot/pages/lessons/lessons_list_page.dart';
import 'package:polyglot/providers/lesson_provider.dart';
import 'package:provider/provider.dart';

import '../fakes/fake_lesson_api.dart';

Widget app(FakeLessonApi api) => ChangeNotifierProvider(
  create: (_) => LessonProvider(api: api),
  child: MaterialApp(
    home: const LessonListPage(),
    routes: {'/lesson_detail': (_) => const LessonDetailPage()},
  ),
);

/// A tall phone, so the whole lesson fits without scrolling.
void useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1000, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('shows lessons from the server', (tester) async {
    useTallScreen(tester);
    await tester.pumpWidget(app(FakeLessonApi()));
    await tester.pumpAndSettle();

    expect(find.text('Урок 1: Основы'), findsOneWidget);
    expect(find.text('Урок 2: Грамматика'), findsOneWidget);
    expect(find.text('Пройден'), findsNothing);
  });

  testWidgets('offline list offers a retry', (tester) async {
    useTallScreen(tester);
    final api = FakeLessonApi(fail: true);
    await tester.pumpWidget(app(api));
    await tester.pumpAndSettle();
    expect(find.text('Повторить'), findsOneWidget);

    api.fail = false;
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();

    expect(find.text('Урок 1: Основы'), findsOneWidget);
  });

  testWidgets('a lesson can be taken and marked as completed', (tester) async {
    useTallScreen(tester);
    final api = FakeLessonApi();
    await tester.pumpWidget(app(api));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Урок 1: Основы'));
    await tester.pumpAndSettle();
    expect(find.text('Вопрос 1/2'), findsOneWidget);

    await tester.tap(find.text('Привет'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Собака'));
    await tester.pumpAndSettle();

    expect(find.text('Правильных ответов: 1 из 2'), findsOneWidget);
    expect(find.text('Разбор ошибок'), findsOneWidget);
    expect(find.text('Правильный ответ: Кошка'), findsOneWidget);

    await tester.tap(find.text('Вернуться к урокам'));
    await tester.pumpAndSettle();

    expect(api.completed, [1]);
    expect(find.text('Пройден'), findsOneWidget);
  });
}

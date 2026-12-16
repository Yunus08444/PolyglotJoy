import 'package:polyglot/services/api/lesson_api.dart';

/// In-memory [LessonApi]: two lessons, the first one with two exercises.
class FakeLessonApi implements LessonApi {
  FakeLessonApi({this.fail = false});

  bool fail;
  final completed = <int>[];

  @override
  Future<List<Map<String, dynamic>>> getLessons() async {
    if (fail) throw Exception('offline');
    return [
      {
        'id': 1,
        'title': 'Урок 1: Основы',
        'subtitle': 'Приветствия',
        'is_completed': completed.contains(1),
      },
      {'id': 2, 'title': 'Урок 2: Грамматика', 'subtitle': 'Глаголы'},
    ];
  }

  @override
  Future<List<Map<String, dynamic>>> getLessonExercises(int lessonId) async {
    if (fail) throw Exception('offline');
    return [
      {
        'question': 'Hello — это…',
        'options': ['Привет', 'Пока', 'Спасибо'],
        'answer': 'Привет',
      },
      {
        'question': 'Cat — это…',
        'options': ['Собака', 'Кошка', 'Птица'],
        'answer': 'Кошка',
      },
    ];
  }

  @override
  Future<void> completeLesson(int lessonId) async {
    if (fail) throw Exception('offline');
    completed.add(lessonId);
  }
}

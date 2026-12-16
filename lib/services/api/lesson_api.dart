import 'auth_service.dart';

/// What the lesson screens need from the server; faked in tests.
abstract class LessonApi {
  Future<List<Map<String, dynamic>>> getLessons();
  Future<List<Map<String, dynamic>>> getLessonExercises(int lessonId);
  Future<void> completeLesson(int lessonId);
}

/// [LessonApi] backed by the REST API.
class RestLessonApi implements LessonApi {
  RestLessonApi([AuthService? service]) : _service = service ?? AuthService();

  final AuthService _service;

  @override
  Future<List<Map<String, dynamic>>> getLessons() => _service.getLessons();

  @override
  Future<List<Map<String, dynamic>>> getLessonExercises(int lessonId) =>
      _service.getLessonExercises(lessonId);

  @override
  Future<void> completeLesson(int lessonId) =>
      _service.completeLesson(lessonId);
}

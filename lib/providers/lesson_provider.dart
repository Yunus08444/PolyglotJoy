import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/lesson.dart';
import '../services/api/lesson_api.dart';

const _networkError =
    'Не удалось загрузить данные. Проверьте интернет и попробуйте снова.';

/// The list of lessons with their completion state.
class LessonProvider extends ChangeNotifier {
  LessonProvider({LessonApi? api}) : api = api ?? RestLessonApi();

  final LessonApi api;

  List<Lesson> _lessons = [];
  bool _isLoading = false;
  String? _error;

  List<Lesson> get lessons => _lessons;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadLessons() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await api.getLessons();
      _lessons = data.map(Lesson.fromJson).toList();
    } catch (e) {
      debugPrint('Could not load lessons: $e');
      _error = _networkError;
    }
    _isLoading = false;
    notifyListeners();
  }
}

/// Progress through the exercises of one opened lesson.
class LessonSession extends ChangeNotifier {
  LessonSession({required this.lesson, required this.api, Random? random})
    : _random = random ?? Random();

  final Lesson lesson;
  final LessonApi api;
  final Random _random;

  List<Exercise> _exercises = [];
  int _currentIndex = 0;
  int _correctAnswers = 0;
  final List<int> _wrongIndexes = [];
  bool _isLoading = false;
  bool _isCompleting = false;
  String? _error;

  List<Exercise> get exercises => _exercises;
  int get currentIndex => _currentIndex;
  int get correctAnswers => _correctAnswers;
  List<int> get wrongIndexes => List.unmodifiable(_wrongIndexes);
  bool get isLoading => _isLoading;
  bool get isCompleting => _isCompleting;
  String? get error => _error;

  bool get isFinished =>
      _exercises.isNotEmpty && _currentIndex >= _exercises.length;
  Exercise? get current =>
      _currentIndex < _exercises.length ? _exercises[_currentIndex] : null;

  /// Share of answered questions including the current one, 0..1.
  double get progress =>
      _exercises.isEmpty ? 0 : (_currentIndex + 1) / _exercises.length;

  int get scorePercent => _exercises.isEmpty
      ? 0
      : (_correctAnswers / _exercises.length * 100).round();

  /// 70% or more counts as a passed lesson.
  bool get passed => scorePercent >= 70;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    _currentIndex = 0;
    _correctAnswers = 0;
    _wrongIndexes.clear();
    notifyListeners();
    try {
      final data = await api.getLessonExercises(lesson.id);
      // Shuffle the options so the right answer is not always in one place
      _exercises = data.map((json) {
        final exercise = Exercise.fromJson(json);
        return exercise.withOptions([...exercise.options]..shuffle(_random));
      }).toList();
    } catch (e) {
      debugPrint('Could not load exercises: $e');
      _error = _networkError;
    }
    _isLoading = false;
    notifyListeners();
  }

  void answer(String option) {
    final exercise = current;
    if (exercise == null) return;
    if (option == exercise.answer) {
      _correctAnswers++;
    } else {
      _wrongIndexes.add(_currentIndex);
    }
    _currentIndex++;
    notifyListeners();
  }

  /// Marks the lesson as completed on the server; failures are not fatal.
  Future<void> complete() async {
    _isCompleting = true;
    notifyListeners();
    try {
      await api.completeLesson(lesson.id);
    } catch (e) {
      debugPrint('Could not mark the lesson as completed: $e');
    }
    _isCompleting = false;
    notifyListeners();
  }
}

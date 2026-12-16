/// A lesson from `GET /api/lessons/`.
class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    this.subtitle = '',
    this.description = '',
    this.isCompleted = false,
  });

  final int id;
  final String title;
  final String subtitle;
  final String description;
  final bool isCompleted;

  factory Lesson.fromJson(Map<String, dynamic> json) => Lesson(
    id: json['id'] as int,
    title: json['title']?.toString() ?? 'Урок',
    subtitle: json['subtitle']?.toString() ?? '',
    description: json['description']?.toString() ?? '',
    isCompleted: json['is_completed'] == true,
  );
}

/// One multiple-choice exercise of a lesson.
class Exercise {
  const Exercise({
    required this.question,
    required this.options,
    required this.answer,
  });

  final String question;
  final List<String> options;
  final String answer;

  factory Exercise.fromJson(Map<String, dynamic> json) => Exercise(
    question: json['question']?.toString() ?? '',
    options: List<String>.from(json['options'] as List? ?? const []),
    answer: json['answer']?.toString() ?? '',
  );

  Exercise withOptions(List<String> newOptions) =>
      Exercise(question: question, options: newOptions, answer: answer);
}

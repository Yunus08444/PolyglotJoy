import 'package:flutter/material.dart';

import '../../../providers/lesson_provider.dart';

/// Score of a finished lesson and the list of mistakes.
class LessonResultView extends StatelessWidget {
  const LessonResultView({
    super.key,
    required this.session,
    required this.onDone,
  });

  final LessonSession session;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final passed = session.passed;
    final tone = passed ? Colors.green : Colors.orange;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: tone.shade50,
            shape: BoxShape.circle,
          ),
          child: Icon(
            passed ? Icons.emoji_events_rounded : Icons.school_rounded,
            size: 64,
            color: tone.shade700,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          passed ? 'Отлично!' : 'Хорошая попытка!',
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Text(
          'Правильных ответов: ${session.correctAnswers} из ${session.exercises.length}',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, color: Color(0xFF6B7280)),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: tone.shade100,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '${session.scorePercent}%',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: tone.shade800,
            ),
          ),
        ),
        if (session.wrongIndexes.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),
          const Text(
            'Разбор ошибок',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          for (final index in session.wrongIndexes)
            _MistakeCard(
              number: index + 1,
              question: session.exercises[index].question,
              answer: session.exercises[index].answer,
            ),
        ],
        const SizedBox(height: 28),
        ElevatedButton(
          onPressed: session.isCompleting ? null : onDone,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            elevation: 2,
          ),
          child: session.isCompleting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Вернуться к урокам'),
        ),
      ],
    );
  }
}

class _MistakeCard extends StatelessWidget {
  const _MistakeCard({
    required this.number,
    required this.question,
    required this.answer,
  });

  final int number;
  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Вопрос $number',
            style: TextStyle(
              fontSize: 13,
              color: Colors.red.shade700,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(question, style: const TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          Text(
            'Правильный ответ: $answer',
            style: TextStyle(color: Colors.green.shade700, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

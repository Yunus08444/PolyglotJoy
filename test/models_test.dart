import 'package:flutter_test/flutter_test.dart';
import 'package:polyglot/models/question_model.dart';
import 'package:polyglot/models/test_model.dart';
import 'package:polyglot/models/user_model.dart';

void main() {
  group('User', () {
    test('parses the API response', () {
      final user = User.fromJson({
        'id': 7,
        'username': 'aida',
        'email': 'aida@example.com',
        'first_name': 'Aida',
        'last_name': 'Sadykova',
        'photo': 'http://localhost/media/a.jpg',
      });

      expect(user.id, 7);
      expect(user.email, 'aida@example.com');
      expect(user.photoUrl, 'http://localhost/media/a.jpg');
      expect(user.displayName, 'Aida Sadykova');
    });

    test('tolerates missing fields', () {
      final user = User.fromJson({'username': 'aida'});

      expect(user.id, 0);
      expect(user.email, '');
      expect(user.photoUrl, isNull);
    });

    test('display name falls back to the parts that are filled', () {
      User make(String? first, String? last) => User(
            id: 1,
            username: 'aida',
            email: '',
            firstName: first,
            lastName: last,
          );

      expect(make('Aida', null).displayName, 'Aida');
      expect(make(null, 'Sadykova').displayName, 'Sadykova');
      expect(make('', '').displayName, 'aida');
    });
  });

  test('Test parses a list item', () {
    final item = Test.fromJson({'id': 3, 'title': 'Урок 1: Основы', 'questions_count': 25});

    expect(item.id, 3);
    expect(item.title, 'Урок 1: Основы');
    expect(item.questionsCount, 25);
  });

  test('Question maps text and the correct answer index', () {
    final question = Question.fromJson({
      'id': 1,
      'text': 'Как сказать "Спасибо"?',
      'answers': ['Hello', 'Please', 'Thank you', 'Sorry'],
      'correct_index': 2,
    });

    expect(question.question, 'Как сказать "Спасибо"?');
    expect(question.answers, hasLength(4));
    expect(question.answers[question.correctIndex], 'Thank you');
  });
}

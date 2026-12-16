import 'package:flutter_test/flutter_test.dart';
import 'package:polyglot/models/question_model.dart';
import 'package:polyglot/models/test_model.dart';
import 'package:polyglot/providers/test_provider.dart';
import 'package:polyglot/services/api/test_service.dart';

/// Records what the provider sends instead of calling the server.
class FakeTestService implements TestService {
  final submitted = <(int, int)>[];

  @override
  Future<List<Question>> fetchQuestions(int testId) async => [
    for (var i = 0; i < 3; i++)
      Question(id: i, question: 'Q$i', answers: ['a', 'b'], correctIndex: 0),
  ];

  @override
  Future<int> completeTest(int testId, int correct) async {
    submitted.add((testId, correct));
    return correct * 10;
  }

  @override
  Future<List<Test>> fetchTests() async => [];

  @override
  Future<void> logout() async {}
}

void main() {
  late FakeTestService service;
  late TestProvider provider;

  setUp(() async {
    service = FakeTestService();
    provider = TestProvider(testService: service);
    await provider.loadQuestions(42);
  });

  test('sends the score once the last question is answered', () async {
    provider.answerQuestion(0);
    provider.answerQuestion(1);
    expect(service.submitted, isEmpty);

    provider.answerQuestion(0);
    await pumpEventQueue();

    expect(provider.isTestCompleted, isTrue);
    expect(service.submitted, [(42, 2)]);
    expect(provider.pointsEarned, 20);
  });

  test('reset clears the result', () async {
    for (var i = 0; i < 3; i++) {
      provider.answerQuestion(0);
    }
    await pumpEventQueue();

    provider.resetTest();

    expect(provider.pointsEarned, isNull);
    expect(provider.correctAnswers, 0);
    expect(provider.currentQuestions, isEmpty);
  });
}

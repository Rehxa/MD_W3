import 'package:test/test.dart';

import '../lib/domain/quiz.dart';
import '../lib/ui/quiz_console.dart';

main() {
  test('My first test', () {
    // Do something
    // Question question1 = Question(
    //     title: '2+2', choices: ['1', '4', '5'], goodChoice: '4', score: 50);
    // Question question2 = Question(
    //     title: '2*2', choices: ['1', '4', '5'], goodChoice: '4', score: 50);
    // Check something
    // Quiz quiz = Quiz(questions: [question1, question2]);
    final QuizRepository repo = QuizRepository('lib/data/quiz_data.json');

    // quiz.addAnswer(Answer(question: question1, answerChoice: '3'));
    // quiz.addAnswer(Answer(question: question2, answerChoice: '2'));
    final Quiz quiz = repo.readQuiz();

    QuizConsole console = QuizConsole(quiz: quiz, repo: repo);
    // console.startQuiz();
    console.multiQuiz();
  });
}

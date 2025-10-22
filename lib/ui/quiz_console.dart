import 'dart:io';

import '../domain/quiz.dart';

class QuizConsole {
  Quiz quiz;
  QuizRepository repo;

  QuizConsole({required this.quiz, required this.repo});

  void multiQuiz() {
    print('--- Welcome to the Quiz ---\n');
    while (true) {
      Duration wait = Duration(milliseconds: 100);
      sleep(wait);
      stdout.write('Your name:');
      String? name = stdin.readLineSync();

      if (name == null || name.trim().isEmpty) {
        print('--- Quiz Finished ---');
        quiz.leaderboard();
        break;
      }
      quiz.answers.clear();
      Player player = Player(name: name);
      startQuiz(player);
    }
  }

  void startQuiz(Player player) {
    for (var question in quiz.questions) {
      print('Question: ${question.title}');
      print('Choices: ${question.choices}');
      Duration wait = Duration(milliseconds: 100);
      sleep(wait);
      stdout.write('Your answer: ');
      String? userInput = stdin.readLineSync();

      // Check for null input
      if (userInput != null && userInput.isNotEmpty) {
        Answer answer =
            Answer(questionId: question.id, answerChoice: userInput);
        quiz.addAnswer(answer);
      } else {
        print('No answer entered. Skipping question.');
      }

      print('');
    }

    player.percentageScore = quiz.getScoreInPercentage();
    player.score = quiz.getScore();
    quiz.addorUpdetePlayer(player);
    print('Your score: ${player.percentageScore} % correct');
    print('Your score: ${player.score}');
    repo.writeQuiz(quiz);
  }
}

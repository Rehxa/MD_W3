import 'package:uuid/uuid.dart';
import 'dart:convert';
import 'dart:io';

var uuid = Uuid();

class Question {
  final String id = Uuid().v4();
  final String title;
  final List<String> choices;
  final String goodChoice;
  final int score;

  Question(
      {required this.title,
      required this.choices,
      required this.goodChoice,
      required this.score});
}

class Answer {
  final String id;
  final String questionId;
  final String answerChoice;

  Answer({String? id, required this.questionId, required this.answerChoice})
      : id = id ?? Uuid().v4();

  bool isGood(Question question) => this.answerChoice == question.goodChoice;
}

class Quiz {
  final String id = Uuid().v4();
  List<Question> questions;
  List<Answer> answers = [];
  List<Player> players = [];

  Quiz({required this.questions});
  Question getQuestionById(String questionId) {
    for (var question in questions) {
      if (question.id == questionId) {
        return question;
      }
    }
    throw Exception('Question id $questionId not found');
  }

  Answer getAnswerById(String answerId) {
    for (var answer in answers) {
      if (answer.id == answerId) {
        return answer;
      }
    }
    throw Exception('Answer id $answerId not found');
  }

  void addAnswer(Answer answer) => this.answers.add(answer);

  int getScore() {
    int yourScore = 0;
    for (var answer in answers) {
      Question question = getQuestionById(answer.questionId);
      if (answer.isGood(question)) {
        yourScore += question.score;
      }
    }
    return yourScore <= 0 ? 1 : yourScore;
  }

  int getScoreInPercentage() {
    int totalScore = 0;
    int studentScore = getScore();
    for (var question in questions) {
      totalScore += question.score;
    }
    double percentageScore = (studentScore / totalScore) * 100;
    return percentageScore.toInt();
  }

  void addorUpdetePlayer(Player user) {
    for (var i = 0; i < players.length; i++) {
      if (user.name == players[i].name) {
        players[i] = user;
        return;
      }
    }

    players.add(user);
  }

  void leaderboard() {
    players.sort((a, b) => b.score.compareTo(a.score));
    for (var player in players) {
      print(
          'Player:${player.name} Score:${player.score} Percetages: ${player.percentageScore}');
    }
  }
}

class Player {
  final String name;
  int score = 0;
  int percentageScore = 0;

  Player({required this.name});

  Map<String, dynamic> toJson() => {
        'name': name,
        'score': score,
        'percentageScore': percentageScore,
      };

  static Player fromJson(Map<String, dynamic> json) =>
      Player(name: json['name'])
        ..score = json['score']
        ..percentageScore = json['percentageScore'];
}

class QuizRepository {
  final String filePath;
  QuizRepository(this.filePath);
  Quiz readQuiz() {
    final file = File(filePath);
    final content = file.readAsStringSync();
    final data = jsonDecode(content);
    // Map JSON to domain objects
    var questionsJson = data['questions'] as List;
    var questions = questionsJson.map((q) {
      return Question(
        title: q['title'],
        choices: List<String>.from(q['choices']),
        goodChoice: q['goodChoice'],
        score: q['score'],
      );
    }).toList();
    var quiz = Quiz(questions: questions);

    // read players
    if (data.containsKey('players')) {
      var playersJson = data['players'] as List;
      quiz.players = playersJson.map((p) => Player.fromJson(p)).toList();
    }

    return quiz;
  }

  void writeQuiz(Quiz quiz) {
    final data = {
      'questions': quiz.questions
          .map((q) => {
                'id': q.id,
                'title': q.title,
                'choices': q.choices,
                'goodChoice': q.goodChoice,
                'score': q.score,
              })
          .toList(),
      'players': quiz.players
          .map((p) => {
                'name': p.name,
                'score': p.score,
                'percentageScore': p.percentageScore,
              })
          .toList(),
    };
    File(filePath).writeAsStringSync(jsonEncode(data));
  }
}

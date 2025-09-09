class Assessment {
  final String id;
  final String title;
  final String description;
  final String startTime;
  final String endTime;
  final int duration;
  final int totalMarks;
  final List<Question> questions;
  final List<String> assignedTo;
  final String? createdAt;

  Assessment({
    required this.id,
    required this.title,
    required this.description,
    required this.startTime,
    required this.endTime,
    required this.duration,
    required this.totalMarks,
    required this.questions,
    required this.assignedTo,
    this.createdAt,
  });

  factory Assessment.fromJson(Map<String, dynamic> json) {
    return Assessment(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      startTime: json['startTime'] ?? '',
      endTime: json['endTime'] ?? '',
      duration: json['duration'] ?? 0,
      totalMarks: json['totalMarks'] ?? 0,
      questions: (json['questions'] as List?)
          ?.map((q) => Question.fromJson(q))
          .toList() ?? [],
      assignedTo: List<String>.from(json['assignedTo'] ?? []),
      createdAt: json['createdAt'],
    );
  }
}

class Question {
  final String question;
  final List<String> options;
  final int correctAnswer;
  final String explanation;

  Question({
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      question: json['question'] ?? '',
      options: List<String>.from(json['options'] ?? []),
      correctAnswer: json['correctAnswer'] ?? 0,
      explanation: json['explanation'] ?? '',
    );
  }
}

class AIAssessmentConfig {
  final String domain;
  final String difficulty;
  final int numberOfQuestions;

  AIAssessmentConfig({
    required this.domain,
    required this.difficulty,
    required this.numberOfQuestions,
  });

  Map<String, dynamic> toJson() {
    return {
      'domain': domain,
      'difficulty': difficulty,
      'numberOfQuestions': numberOfQuestions,
    };
  }
}

class AssessmentResult {
  final int score;
  final int totalMarks;
  final double percentage;
  final List<QuestionFeedback> feedback;

  AssessmentResult({
    required this.score,
    required this.totalMarks,
    required this.percentage,
    required this.feedback,
  });

  factory AssessmentResult.fromJson(Map<String, dynamic> json) {
    return AssessmentResult(
      score: json['score'] ?? 0,
      totalMarks: json['totalMarks'] ?? 0,
      percentage: (json['percentage'] ?? 0).toDouble(),
      feedback: (json['feedback'] as List?)
          ?.map((f) => QuestionFeedback.fromJson(f))
          .toList() ?? [],
    );
  }
}

class QuestionFeedback {
  final int questionIndex;
  final String question;
  final String selectedOption;
  final String correctOption;
  final String explanation;
  final bool isCorrect;

  QuestionFeedback({
    required this.questionIndex,
    required this.question,
    required this.selectedOption,
    required this.correctOption,
    required this.explanation,
    required this.isCorrect,
  });

  factory QuestionFeedback.fromJson(Map<String, dynamic> json) {
    return QuestionFeedback(
      questionIndex: json['questionIndex'] ?? 0,
      question: json['question'] ?? '',
      selectedOption: json['selectedOption'] ?? '',
      correctOption: json['correctOption'] ?? '',
      explanation: json['explanation'] ?? '',
      isCorrect: json['isCorrect'] ?? false,
    );
  }
}
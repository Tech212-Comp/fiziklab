import 'package:cloud_firestore/cloud_firestore.dart';

class Question {
  final String id;
  final String lessonId;
  final String question;
  final List<String> options;
  final int correctAnswer;
  final String? correctAnswerText;
  final List<String> alternativeAnswers; // 🔥 Alternatif cevaplar
  final String type;

  Question({
    required this.id,
    required this.lessonId,
    required this.question,
    required this.options,
    required this.correctAnswer,
    this.correctAnswerText,
    this.alternativeAnswers = const [],
    required this.type,
  });

  factory Question.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Question(
      id: doc.id,
      lessonId: data['lessonId'] as String? ?? '',
      question: data['question'] as String? ?? '',
      options: List<String>.from(data['options'] as List? ?? []),
      correctAnswer: data['correctAnswer'] as int? ?? 0,
      correctAnswerText: data['correctAnswerText'] as String?,
      alternativeAnswers:
      List<String>.from(data['alternativeAnswers'] as List? ?? []),
      type: data['type'] as String? ?? 'multiple_choice',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'lessonId': lessonId,
      'question': question,
      'options': options,
      'correctAnswer': correctAnswer,
      'correctAnswerText': correctAnswerText,
      'alternativeAnswers': alternativeAnswers,
      'type': type,
    };
  }
}
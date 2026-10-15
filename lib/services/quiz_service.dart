import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/question.dart';

class QuizService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<Question>> getQuestionsForLesson(String lessonId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('questions')
          .where('lessonId', isEqualTo: lessonId)
          .get();
      return snapshot.docs.map((doc) => Question.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('❌ Sorular çekilemedi: $e');
      return [];
    }
  }

  Future<void> addQuestion(Question question) async {
    try {
      await _firestore.collection('questions').add(question.toFirestore());
      debugPrint('✅ Soru eklendi');
    } catch (e) {
      debugPrint('❌ Soru eklenemedi: $e');
    }
  }

  Future<void> updateQuestion(String id, Question question) async {
    try {
      await _firestore.collection('questions').doc(id).update(question.toFirestore());
      debugPrint('✅ Soru güncellendi');
    } catch (e) {
      debugPrint('❌ Soru güncellenemedi: $e');
    }
  }

  Future<void> deleteQuestion(String id) async {
    try {
      await _firestore.collection('questions').doc(id).delete();
      debugPrint('✅ Soru silindi');
    } catch (e) {
      debugPrint('❌ Soru silinemedi: $e');
    }
  }
}
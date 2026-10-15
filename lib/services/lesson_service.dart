import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/lesson.dart';

class LessonService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 🔥 CACHE
  List<Lesson>? _cachedLessons;

  // Tüm dersleri getir (cache'li)
  Future<List<Lesson>> getAllLessons({bool forceRefresh = false}) async {
    if (_cachedLessons != null && !forceRefresh) {
      debugPrint('📦 Cache\'den dersler getirildi (${_cachedLessons!.length} ders)');
      return _cachedLessons!;
    }

    try {
      QuerySnapshot snapshot = await _firestore.collection('lessons').get();
      _cachedLessons = snapshot.docs.map((doc) {
        return Lesson.fromFirestore(doc);
      }).toList();
      debugPrint('✅ Firestore\'dan dersler çekildi (${_cachedLessons!.length} ders)');
      return _cachedLessons!;
    } catch (e) {
      debugPrint('❌ Dersler çekilemedi: $e');
      return [];
    }
  }

  // 🔥 Cache temizle
  void clearCache() {
    _cachedLessons = null;
    debugPrint('🗑️ Ders cache temizlendi');
  }

  // Tek bir dersi getir
  Future<Lesson?> getLessonById(String id) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('lessons').doc(id).get();
      if (doc.exists) {
        return Lesson.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      debugPrint('❌ Ders bulunamadı: $e');
      return null;
    }
  }

  // Admin: Yeni ders ekle
  Future<void> addLesson(Lesson lesson) async {
    try {
      await _firestore.collection('lessons').add(lesson.toFirestore());
      clearCache(); // 🔥 Cache temizle
    } catch (e) {
      debugPrint('❌ Ders eklenemedi: $e');
    }
  }

  // Admin: Ders güncelle
  Future<void> updateLesson(String id, Lesson lesson) async {
    try {
      await _firestore.collection('lessons').doc(id).update(lesson.toFirestore());
      clearCache(); // 🔥 Cache temizle
    } catch (e) {
      debugPrint('❌ Ders güncellenemedi: $e');
    }
  }

  // Admin: Ders sil
  Future<void> deleteLesson(String id) async {
    try {
      await _firestore.collection('lessons').doc(id).delete();
      clearCache(); // 🔥 Cache temizle
    } catch (e) {
      debugPrint('❌ Ders silinemedi: $e');
    }
  }
}
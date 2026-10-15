import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<Map<String, dynamic>?> getUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    final doc = await _firestore.collection('users').doc(user.uid).get();
    return doc.data();
  }

  Future<bool> isAdmin() async {
    final data = await getUserData();
    return data?['role'] == 'admin';
  }

  Future<bool> isVip() async {
    final data = await getUserData();
    return data?['isVip'] == true;
  }

  Future<int> getMaxEnergy() async {
    final data = await getUserData();
    return data?['maxEnergy'] ?? 10;
  }

  Future<int> getScore() async {
    final data = await getUserData();
    return data?['score'] ?? 0;
  }

  Future<int> getStreak() async {
    final data = await getUserData();
    return data?['streak'] ?? 0;
  }

  Future<void> updateStreak() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await _firestore.collection('users').doc(user.uid).get();
    final data = doc.data();
    if (data == null) return;

    final int currentStreak = data['streak'] as int? ?? 0;
    Timestamp? lastLoginTimestamp = data['lastLoginDate'] as Timestamp?;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    int newStreak;

    if (lastLoginTimestamp != null) {
      final lastLogin = lastLoginTimestamp.toDate();
      final lastLoginDay = DateTime(lastLogin.year, lastLogin.month, lastLogin.day);
      final diff = today.difference(lastLoginDay).inDays;

      if (diff == 0) {
        debugPrint('📅 Aynı gün, streak değişmedi: $currentStreak');
        return;
      } else if (diff == 1) {
        newStreak = currentStreak + 1;
      } else {
        newStreak = 1;
      }
    } else {
      newStreak = 1;
    }

    await _firestore.collection('users').doc(user.uid).update({
      'streak': newStreak,
      'lastLoginDate': Timestamp.now(),
    });

    debugPrint('✅ Streak güncellendi: $newStreak');
  }

  Future<bool> activateVip({int days = 30}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;

    try {
      final expiry = DateTime.now().add(Duration(days: days));
      await _firestore.collection('users').doc(user.uid).update({
        'isVip': true,
        'vipExpiry': Timestamp.fromDate(expiry),
        'maxEnergy': 20,
      });
      debugPrint('✅ VIP aktif edildi: $days gün');
      return true;
    } catch (e) {
      debugPrint('❌ VIP aktif edilemedi: $e');
      return false;
    }
  }

  // 🔥 İSTATİSTİKLER
  Future<List<String>> getCompletedLessons() async {
    final data = await getUserData();
    if (data == null) return [];
    final list = data['completedLessons'] as List?;
    return list?.cast<String>() ?? [];
  }

  Future<int> getTotalQuestions() async {
    final data = await getUserData();
    return data?['totalQuestions'] ?? 0;
  }

  Future<int> getCorrectAnswers() async {
    final data = await getUserData();
    return data?['correctAnswers'] ?? 0;
  }

  // 🔥 Ders tamamlandı olarak işaretle
  Future<void> markLessonCompleted(String lessonId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await _firestore.collection('users').doc(user.uid).update({
        'completedLessons': FieldValue.arrayUnion([lessonId]),
      });
      debugPrint('✅ Ders tamamlandı: $lessonId');
    } catch (e) {
      debugPrint('❌ Ders işaretlenemedi: $e');
    }
  }

  // 🔥 Quiz istatistiklerini güncelle
  Future<void> updateQuizStats({
    required int totalQuestions,
    required int correctAnswers,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await _firestore.collection('users').doc(user.uid).update({
        'totalQuestions': FieldValue.increment(totalQuestions),
        'correctAnswers': FieldValue.increment(correctAnswers),
      });
      debugPrint('✅ Quiz istatistikleri güncellendi');
    } catch (e) {
      debugPrint('❌ İstatistikler güncellenemedi: $e');
    }
  }
}
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class EnergyService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<Map<String, dynamic>?> _getUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      debugPrint('❌ Kullanıcı oturumu yok');
      return null;
    }
    final doc = await _firestore.collection('users').doc(user.uid).get();
    return doc.data();
  }

  Future<int> getMaxEnergy() async {
    final data = await _getUserData();
    if (data == null) {
      debugPrint('⚠️ Veri yok, varsayılan max: 10');
      return 10;
    }
    final isVip = data['isVip'] as bool? ?? false;
    final max = isVip ? (data['maxEnergy'] as int? ?? 20) : 10;
    debugPrint('✅ Max enerji: $max (VIP: $isVip)');
    return max;
  }

  // 🔥 VIP: 15 dakika (900 sn), Normal: 30 dakika (1800 sn)
  Future<int> getRefillSeconds() async {
    final data = await _getUserData();
    final isVip = data?['isVip'] as bool? ?? false;
    return isVip ? 900 : 1800;
  }

  Future<int> getEnergy() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      debugPrint('❌ getEnergy: Kullanıcı yok');
      return 0;
    }

    final doc = await _firestore.collection('users').doc(user.uid).get();
    final data = doc.data();
    if (data == null) {
      debugPrint('❌ getEnergy: Firestore verisi yok');
      return 0;
    }

    final int currentEnergy = data['energy'] as int? ?? 10;
    Timestamp? lastRefillTimestamp = data['lastRefill'] as Timestamp?;
    DateTime lastRefill = lastRefillTimestamp?.toDate() ?? DateTime.now();

    final now = DateTime.now();
    final diff = now.difference(lastRefill);

    final int refillSeconds = await getRefillSeconds();
    final int earned = diff.inSeconds ~/ refillSeconds;
    final int maxEnergy = await getMaxEnergy();

    int newEnergy = (currentEnergy + earned).clamp(0, maxEnergy);

    debugPrint('📊 Enerji: mevcut=$currentEnergy, kazanç=$earned, yeni=$newEnergy, max=$maxEnergy');

    if (earned > 0) {
      await _firestore.collection('users').doc(user.uid).update({
        'energy': newEnergy,
        'lastRefill': Timestamp.now(),
      });
      debugPrint('✅ Firestore güncellendi: energy=$newEnergy');
    }

    return newEnergy;
  }

  Future<bool> consumeEnergy() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      debugPrint('❌ consumeEnergy: Kullanıcı yok');
      return false;
    }

    final doc = await _firestore.collection('users').doc(user.uid).get();
    final data = doc.data();
    if (data == null) {
      debugPrint('❌ consumeEnergy: Firestore verisi yok');
      return false;
    }

    final int current = data['energy'] as int? ?? 0;
    debugPrint('🔋 Enerji harcama denemesi: mevcut=$current');

    if (current <= 0) {
      debugPrint('⚠️ Enerji yetersiz');
      return false;
    }

    await _firestore.collection('users').doc(user.uid).update({
      'energy': current - 1,
    });
    debugPrint('✅ Enerji harcandı: ${current - 1}');
    return true;
  }

  Future<bool> addEnergyFromAd() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;

    final doc = await _firestore.collection('users').doc(user.uid).get();
    final data = doc.data();
    if (data == null) return false;

    final int adCount = data['adWatchCount'] as int? ?? 0;
    final String today = DateTime.now().toIso8601String().substring(0, 10);
    final String lastAdDate = data['lastAdDate'] as String? ?? '';

    int newAdCount = (lastAdDate == today) ? adCount : 0;
    if (newAdCount >= 3) return false;

    final max = await getMaxEnergy();
    final current = await getEnergy();
    if (current >= max) return false;

    await _firestore.collection('users').doc(user.uid).update({
      'energy': current + 1,
      'adWatchCount': newAdCount + 1,
      'lastAdDate': today,
    });
    debugPrint('✅ Reklam ile enerji eklendi');
    return true;
  }
}
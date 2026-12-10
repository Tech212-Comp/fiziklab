import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

String weekIdFor(DateTime now) {
  final tr = now.toUtc().add(const Duration(hours: 3));
  final monday = tr.subtract(Duration(days: tr.weekday - 1));
  final y = monday.year.toString().padLeft(4, '0');
  final m = monday.month.toString().padLeft(2, '0');
  final d = monday.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

Future<void> addWeeklyXp(int amount) async {
  if (amount <= 0 || amount > 200) return;
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  final weekId = weekIdFor(DateTime.now());
  final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
  final data = userDoc.data() ?? <String, dynamic>{};
  final name = (data['displayName'] as String?)?.trim();
  final photo = data['photoUrl'] as String?;

  await FirebaseFirestore.instance
      .collection('leaderboard')
      .doc(weekId)
      .collection('entries')
      .doc(user.uid)
      .set({
    'xp': FieldValue.increment(amount),
    'displayName': (name == null || name.isEmpty) ? 'Öğrenci' : name,
    'photoUrl': (photo == null || photo.isEmpty) ? null : photo,
    'updatedAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));
}

Future<void> ensureCurrentWeek() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return;

  final now = DateTime.now().toUtc().add(const Duration(hours: 3));
  final monday = DateTime.utc(now.year, now.month, now.day)
      .subtract(Duration(days: now.weekday - 1));
  final start = monday.subtract(const Duration(hours: 3));
  final end = start.add(const Duration(days: 7));
  final weekId = weekIdFor(DateTime.now());

  await FirebaseFirestore.instance.collection('leaderboard').doc(weekId).set({
    'weekStart': Timestamp.fromDate(start),
    'weekEnd': Timestamp.fromDate(end),
  });
}
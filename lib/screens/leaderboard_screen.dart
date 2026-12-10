import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/leaderboard_service.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final weekId = weekIdFor(DateTime.now());
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fizik Ligi'),
        centerTitle: true,
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          // Lig Bilgilendirme Başlığı (Bizim Tarzımız)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.blue.shade50,
            child: const Column(
              children: [
                Text(
                  'Haftalık Rekabet',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
                ),
                SizedBox(height: 4),
                Text(
                  'İlk 3 kişi terfi eder, son 5 kişi düşer.',
                  style: TextStyle(fontSize: 13, color: Colors.black54),
                ),
              ],
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('leaderboard')
                  .doc(weekId)
                  .collection('entries')
                  .orderBy('xp', descending: true)
                  .limit(50)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('Bu hafta henüz sıralama yok.'));
                }

                final docs = snapshot.data!.docs;
                final totalDocs = docs.length;

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: totalDocs,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final isMe = currentUser != null && docs[index].id == currentUser.uid;
                    final xp = data['xp'] ?? 0;
                    final name = data['displayName'] ?? 'Öğrenci';
                    final photoUrl = data['photoUrl'];

                    // Terfi ve Düşme Bölgeleri
                    final isPromotion = index < 3;
                    final isDemotion = index >= totalDocs - 5 && totalDocs > 5;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: isMe
                            ? Colors.blue.withValues(alpha: 0.1)
                            : isPromotion
                            ? Colors.green.shade50
                            : isDemotion
                            ? Colors.red.shade50
                            : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isMe
                              ? Colors.blue
                              : isPromotion
                              ? Colors.green.shade300
                              : isDemotion
                              ? Colors.red.shade300
                              : Colors.grey.shade300,
                          width: isMe ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          // Sıra Numarası
                          SizedBox(
                            width: 30,
                            child: Text(
                              '${index + 1}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: isPromotion ? Colors.green.shade800 : (isDemotion ? Colors.red.shade800 : Colors.black87),
                              ),
                            ),
                          ),
                          // Terfi/Düşme İkonları
                          if (isPromotion)
                            const Icon(Icons.arrow_upward, color: Colors.green, size: 16)
                          else if (isDemotion)
                            const Icon(Icons.arrow_downward, color: Colors.red, size: 16)
                          else
                            const SizedBox(width: 16),

                          const SizedBox(width: 8),

                          CircleAvatar(
                            radius: 18,
                            backgroundColor: Colors.blue.shade100,
                            backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
                            child: photoUrl == null ? const Icon(Icons.person, size: 20, color: Colors.blue) : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              name,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            '$xp XP',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isMe ? Colors.blue : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
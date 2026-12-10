import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/user_service.dart';
import 'leaderboard_screen.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final UserService _userService = UserService();
  bool _isLoading = true;
  String _email = '';
  String _displayName = '';
  int _score = 0;
  int _streak = 0;
  bool _isVip = false;
  int _level = 1;
  int _completedLessonsCount = 0;
  int _totalQuestions = 0;
  int _correctAnswers = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final user = FirebaseAuth.instance.currentUser;
    final data = await _userService.getUserData();

    if (!mounted) return;
    setState(() {
      _email = user?.email ?? 'Bilinmiyor';
      _displayName = data?['displayName'] ?? _email.split('@').first;
      _score = data?['score'] ?? 0;
      _streak = data?['streak'] ?? 0;
      _isVip = data?['isVip'] ?? false;
      _level = (_score ~/ 100) + 1;
      _completedLessonsCount = (data?['completedLessons'] as List?)?.length ?? 0;
      _totalQuestions = data?['totalQuestions'] ?? 0;
      _correctAnswers = data?['correctAnswers'] ?? 0;
      _isLoading = false;
    });
  }

  // KESİN ÇÖZÜM: SADECE ÇIKIŞ YAP, YÖNLENDİRMEYİ MAIN.DART (AUTHGATE) YAPSIN
  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    // Navigator kodlarını SİLDİK! AuthGate otomatik olarak Login'e atacak.
  }

  @override
  Widget build(BuildContext context) {
    final double accuracy = _totalQuestions > 0
        ? (_correctAnswers / _totalQuestions) * 100
        : 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.emoji_events),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const LeaderboardScreen()));
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const CircleAvatar(
                radius: 50,
                backgroundColor: Colors.blue,
                child: Icon(Icons.person, size: 60, color: Colors.white),
              ),
              const SizedBox(height: 16),
              Text(
                _displayName,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                _email,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              if (_isVip)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.amber,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text('VIP Üye', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              const SizedBox(height: 30),

              Row(
                children: [
                  Expanded(child: _buildStatCard(Icons.star, Colors.orange, 'Puan', '$_score')),
                  const SizedBox(width: 12),
                  Expanded(child: _buildStatCard(Icons.local_fire_department, Colors.red, 'Seri', '$_streak gün')),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildStatCard(Icons.military_tech, Colors.blue, 'Seviye', '$_level')),
                  const SizedBox(width: 12),
                  Expanded(child: _buildStatCard(Icons.school, Colors.green, 'Tamamlanan Ders', '$_completedLessonsCount')),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _buildStatCard(Icons.quiz, Colors.purple, 'Çözülen Soru', '$_totalQuestions')),
                  const SizedBox(width: 12),
                  Expanded(child: _buildStatCard(Icons.check_circle, Colors.teal, 'Doğru Oranı', '%${accuracy.toStringAsFixed(0)}')),
                ],
              ),
              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.trending_up, color: Colors.blue),
                        const SizedBox(width: 8),
                        const Text('Sonraki Seviye', style: TextStyle(fontWeight: FontWeight.bold)),
                        const Spacer(),
                        Text(
                          '${100 - (_score % 100)} puan kaldı',
                          style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: (_score % 100) / 100,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout, color: Colors.white),
                  label: const Text('Hesaptan Çıkış Yap', style: TextStyle(fontSize: 18, color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(IconData icon, Color color, String title, String value) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
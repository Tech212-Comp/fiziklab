import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'services/energy_service.dart';
import 'services/user_service.dart';
import 'services/leaderboard_service.dart';
import 'screens/lesson_list.dart';
import 'screens/admin_panel.dart';
import 'screens/profile_page.dart';
import 'screens/leaderboard_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final EnergyService _energyService = EnergyService();
  final UserService _userService = UserService();
  int? _currentEnergy;
  int? _maxEnergy;
  int _lastEnergy = 0;
  Timer? _timer;
  bool _isEnergyChanging = false;
  bool _isLoading = true;

  String _userEmail = '';
  int _score = 0;
  int _streak = 0;
  int _level = 1;
  bool _isVip = false;
  int _completedLessonsCount = 0;

  static const List<String> _physicsFacts = [
    'Işık, boşlukta saniyede yaklaşık 299.792.458 metre hızla yayılır.',
    'Kara deliklerin olay ufku, ışığın bile kaçamadığı sınırdır.',
    'Newton\'un ikinci yasası: F = m × a',
    'Enerjinin korunumu: Enerji yoktan var edilemez, yok edilemez.',
    'Elektronlar, atom çekirdeğinin etrafında bulut gibi hareket eder.',
    'Ses, boşlukta yayılamaz çünkü mekanik bir dalgadır.',
    'Bir cismin ağırlığı yerçekimine bağlı olarak değişir, ancak kütlesi değişmez.',
    'Kuantum dolanıklık, iki parçacığın birbirine anında bağlı olmasıdır.',
    'Evrenin yaşı yaklaşık 13,8 milyar yıldır.',
    'Bir atomun kütlesinin büyük kısmı çekirdeğinde toplanmıştır.',
    'Yıldırım, Güneş yüzeyinden yaklaşık 5 kat daha sıcaktır.',
    'Mutlak sıfır, ulaşılabilecek en düşük sıcaklıktır: -273,15 °C.',
    'Yerçekimi, zamanın akışını yavaşlatır.',
    'Sesin havadaki hızı yaklaşık 343 metre/saniyedir.',
    'Ay, Dünya\'dan her yıl yaklaşık 3,8 santimetre uzaklaşır.',
    'Bir proton, bir elektrondan yaklaşık 1836 kat daha ağırdır.',
    'Kütleçekim dalgaları ilk kez 2015 yılında LIGO tarafından tespit edildi.',
    'Jüpiter\'in Büyük Kırmızı Lekesi, Dünya\'dan daha büyüktür.',
    'Doppler etkisi, hareket eden bir kaynağın dalga frekansındaki değişimdir.',
    'Newton\'un üçüncü yasası: Her etkiye karşılık eşit ve zıt bir tepki vardır.',
    'Süper iletkenler, elektrik akımına karşı sıfır direnç gösterir.',
    'Maxwell denklemleri, ışığın elektromanyetik bir dalga olduğunu ortaya koyar.',
    'Güneş\'in çekirdek sıcaklığı yaklaşık 15 milyon santigrat derecedir.',
    'Dünya\'nın manyetik alanı, bizi Güneş rüzgarlarından korur.',
    'Kuantum tünelleme, Güneş\'in çekirdeğinde enerji üretimini mümkün kılar.',
    'Bir cismin kinetik enerjisi, hızının karesiyle doğru orantılıdır.',
    'Vakumda tüy ve kurşun aynı hızda düşer.',
    'Suyun donma noktası deniz seviyesinde 0 °C, kaynama noktası 100 °C\'dir.',
    'Kütleçekim, evrendeki dört temel kuvvetten en zayıf olanıdır.',
    'Bir cismin momentumu, kütlesi ile hızının çarpımına eşittir.',
  ];

  String _randomFact = '';

  @override
  void initState() {
    super.initState();
    _userService.updateStreak();
    _loadData();
    _loadUserInfo();
    _pickRandomFact();
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _loadData();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _pickRandomFact() {
    final random = Random();
    _randomFact = _physicsFacts[random.nextInt(_physicsFacts.length)];
  }

  Future<void> _loadUserInfo() async {
    final user = FirebaseAuth.instance.currentUser;
    final data = await _userService.getUserData();

    if (!mounted) return;
    setState(() {
      _userEmail = user?.email ?? 'Kullanıcı';
      _score = data?['score'] ?? 0;
      _streak = data?['streak'] ?? 0;
      _level = (_score ~/ 100) + 1;
      _isVip = data?['isVip'] ?? false;
      _completedLessonsCount = (data?['completedLessons'] as List?)?.length ?? 0;
    });
  }

  Future<void> _loadData() async {
    final messenger = ScaffoldMessenger.of(context);

    final energy = await _energyService.getEnergy();
    final max = await _energyService.getMaxEnergy();
    if (!mounted) return;

    if (energy != _lastEnergy && _currentEnergy != null) {
      setState(() {
        _isEnergyChanging = true;
        _currentEnergy = energy;
        _maxEnergy = max;
        _lastEnergy = energy;
        _isLoading = false;
      });

      if (energy > _lastEnergy) {
        messenger.showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.add, color: Colors.green),
                const SizedBox(width: 8),
                Text('+1 Enerji! ($_currentEnergy/$_maxEnergy)'),
              ],
            ),
            backgroundColor: Colors.green.shade800,
            duration: const Duration(seconds: 2),
          ),
        );
      } else if (energy < _lastEnergy) {
        messenger.showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.remove, color: Colors.red),
                const SizedBox(width: 8),
                Text('-1 Enerji! ($_currentEnergy/$_maxEnergy)'),
              ],
            ),
            backgroundColor: Colors.red.shade800,
            duration: const Duration(seconds: 2),
          ),
        );
      }

      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() {
            _isEnergyChanging = false;
          });
        }
      });
    } else {
      setState(() {
        _currentEnergy = energy;
        _maxEnergy = max;
        _lastEnergy = energy;
        _isLoading = false;
      });
    }
  }

  Future<void> _startLesson() async {
    if (_currentEnergy == null || _currentEnergy! <= 0) {
      _showNoEnergyDialog();
      return;
    }

    setState(() {
      _currentEnergy = _currentEnergy! - 1;
    });

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LessonListPage()),
    ).then((_) {
      _loadUserInfo();
    });

    final canStart = await _energyService.consumeEnergy();
    if (!canStart) {
      if (!mounted) return;
      setState(() {
        _currentEnergy = _currentEnergy! + 1;
      });
    }
  }

  void _showNoEnergyDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Enerjin Bitti ⚡'),
        content: const Text('30 dakika bekle, enerjin yenilensin!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  // 🔥 GOOGLE PLAY VIP SATIN ALMA SİMÜLASYONU 🔥
  Future<void> _purchaseVip() async {
    final messenger = ScaffoldMessenger.of(context);

    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext ctx) {
        bool isProcessing = false;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.android, color: Colors.green, size: 30),
                      const SizedBox(width: 8),
                      const Text('Google Play', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const Divider(),
                  const SizedBox(height: 16),
                  const Text('FizikLab VIP Üyelik', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('Aylık abonelik', style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 16),
                  const Text('₺49,99 / ay', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.blue)),
                  const SizedBox(height: 8),
                  const Text('Her ay otomatik olarak yenilenir. İstediğiniz zaman iptal edebilirsiniz.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 32),

                  if (isProcessing)
                    const Padding(
                      padding: EdgeInsets.all(20.0),
                      child: CircularProgressIndicator(),
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () async {
                          setModalState(() => isProcessing = true);
                          await Future.delayed(const Duration(seconds: 2));
                          final success = await _userService.activateVip(days: 30);

                          if (!context.mounted) return;
                          Navigator.pop(ctx);
                          if (!mounted) return;

                          if (success) {
                            messenger.showSnackBar(
                              const SnackBar(
                                content: Text('🎉 Ödeme Başarılı! VIP üyeliğiniz aktif edildi.'),
                                backgroundColor: Colors.green,
                              ),
                            );
                            _loadData();
                            _loadUserInfo();
                          } else {
                            messenger.showSnackBar(
                              const SnackBar(content: Text('❌ Ödeme sırasında bir hata oluştu.')),
                            );
                          }
                        },
                        child: const Text('1 tıkla satın al', style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  const SizedBox(height: 16),
                  const Text('Bu işlem Google Play üzerinden güvenle gerçekleştirilir.', style: TextStyle(fontSize: 10, color: Colors.grey)),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showEnergyMenu() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '⚡ Enerji Merkezi',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const Divider(),
                  FutureBuilder<bool>(
                    future: _userService.isVip(),
                    builder: (context, snapshot) {
                      final isVip = snapshot.data ?? false;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isVip ? Colors.amber : Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            isVip ? '⭐ VIP Aktif' : 'Normal Üyelik',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isVip ? Colors.black : Colors.black54,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.flash_on, color: Colors.orange, size: 30),
                        const SizedBox(width: 8),
                        Text(
                          '$_currentEnergy / $_maxEnergy Enerji',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  ListTile(
                    leading: const Icon(Icons.star, color: Color(0xFFD4AF37)),
                    title: const Text('VIP Satın Al'),
                    subtitle: const Text('30 gün boyunca: max 20 enerji, 10 dakikada yenilenir.'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.pop(context);
                      _purchaseVip();
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.play_circle_fill, color: Colors.red),
                    title: const Text('Reklam İzle +1 Enerji'),
                    subtitle: const Text('30 saniye simülasyon reklam izleyerek enerji kazan.'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final navigator = Navigator.of(context);

                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (ctx) => const AlertDialog(
                          title: Text('🎬 Reklam İzleniyor...'),
                          content: Text('Lütfen 30 saniye bekleyin.'),
                        ),
                      );

                      await Future.delayed(const Duration(seconds: 30));

                      if (!mounted) return;
                      navigator.pop();

                      final success = await _energyService.addEnergyFromAd();
                      if (!mounted) return;

                      if (success) {
                        _loadData();
                        messenger.showSnackBar(
                          const SnackBar(content: Text('🎉 +1 Enerji kazandın!')),
                        );
                      } else {
                        messenger.showSnackBar(
                          const SnackBar(content: Text('⚠️ Bugün 3 reklam hakkını doldurdun!')),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _currentEnergy == null || _maxEnergy == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('FizikLab'),
          backgroundColor: Colors.blue,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('FizikLab'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.emoji_events, color: Colors.white),
            tooltip: 'Liderlik Tablosu',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LeaderboardScreen()),
              );
            },
          ),
          GestureDetector(
            onTap: _showEnergyMenu,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Transform.scale(
                    scale: _isEnergyChanging ? 1.4 : 1.0,
                    child: const Icon(Icons.flash_on, color: Colors.yellow),
                  ),
                  const SizedBox(width: 4),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 300),
                    style: TextStyle(
                      fontSize: _isEnergyChanging ? 22 : 18,
                      fontWeight: FontWeight.bold,
                      color: _isEnergyChanging ? Colors.orange : Colors.white,
                    ),
                    child: Text('$_currentEnergy / $_maxEnergy'),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.person, color: Colors.white),
            tooltip: 'Profil',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfilePage()),
              ).then((_) => _loadUserInfo());
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _isVip
                      ? [Colors.amber.shade400, Colors.orange.shade600]
                      : [Colors.blue.shade400, Colors.blue.shade700],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 25,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.person, size: 30, color: Colors.blue),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _userEmail.split('@').first,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                if (_isVip)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text(
                                      '⭐ VIP',
                                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                const SizedBox(width: 6),
                                Text(
                                  'Seviye $_level',
                                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildMiniStat(Icons.star, '$_score', 'Puan'),
                      _buildMiniStat(Icons.local_fire_department, '$_streak', 'Seri'),
                      _buildMiniStat(Icons.school, '$_completedLessonsCount', 'Ders'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // HAFTALIK SIRALAMAN KARTI
            StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('leaderboard')
                  .doc(weekIdFor(DateTime.now()))
                  .collection('entries')
                  .doc(FirebaseAuth.instance.currentUser?.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                int weeklyXp = 0;
                if (snapshot.hasData && snapshot.data!.exists) {
                  final data = snapshot.data!.data() as Map<String, dynamic>;
                  weeklyXp = data['xp'] ?? 0;
                }

                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.orange.shade200, width: 1),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: const Icon(Icons.leaderboard, color: Colors.orange, size: 36),
                    title: const Text(
                      'Haftalık Sıralaman',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    subtitle: Text(
                      'Bu hafta $weeklyXp XP kazandın. Daha yüksel!',
                      style: const TextStyle(fontSize: 13),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const LeaderboardScreen()),
                      );
                    },
                  ),
                );
              },
            ),

            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.flag, color: Colors.orange),
                      const SizedBox(width: 8),
                      const Text(
                        'Günlük Hedef',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      Text(
                        '${_completedLessonsCount >= 1 ? 1 : 0}/1',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: _completedLessonsCount >= 1 ? 1.0 : 0.0,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _completedLessonsCount >= 1
                        ? '🎉 Bugünkü hedefini tamamladın!'
                        : 'Bugün 1 ders tamamla ve serini koru!',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.purple.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.purple.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lightbulb, color: Colors.purple.shade700, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Biliyor muydun?',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(_randomFact, style: const TextStyle(fontSize: 14, height: 1.4)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _startLesson,
                icon: const Icon(Icons.play_arrow, color: Colors.white),
                label: const Text(
                  'Derslere Başla',
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            FutureBuilder<bool>(
              future: _userService.isAdmin(),
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data == true) {
                  return SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const AdminPanel()),
                        );
                      },
                      icon: const Icon(Icons.admin_panel_settings),
                      label: const Text('Admin Paneli'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  );
                } else {
                  return const SizedBox.shrink();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniStat(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ],
    );
  }
}
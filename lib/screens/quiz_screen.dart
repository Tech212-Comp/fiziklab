import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/quiz_service.dart';
import '../services/user_service.dart';
import '../models/question.dart';

class QuizScreen extends StatefulWidget {
  final String lessonId;

  const QuizScreen({super.key, required this.lessonId});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final QuizService _quizService = QuizService();
  final UserService _userService = UserService();
  final TextEditingController _fillBlankController = TextEditingController();
  late Future<List<Question>> _questionsFuture;

  int _currentIndex = 0;
  int _correctCount = 0;
  int _wrongCount = 0;
  int _firstTryCorrect = 0; // İlk denemede doğru yapılan sorular
  int _streak = 0;
  int _maxStreak = 0;
  int _fastAnswers = 0;
  bool _answered = false;
  int? _selectedOption;
  Set<int> _wrongAttempts = {};
  bool _isWrongAnswer = false;
  DateTime _questionStartTime = DateTime.now();
  String _feedbackMessage = '';

  @override
  void initState() {
    super.initState();
    _questionsFuture = _quizService.getQuestionsForLesson(widget.lessonId);
    _questionStartTime = DateTime.now();
  }

  @override
  void dispose() {
    _fillBlankController.dispose();
    super.dispose();
  }

  int get _totalScore =>
      (_correctCount * 10) - (_wrongCount * 5) + (_fastAnswers * 2);

  Future<void> _addScore(int points) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({
        'score': FieldValue.increment(points),
      });
    } catch (e) {
      debugPrint('Puan güncellenemedi: $e');
    }
  }

  String _normalizeText(String text) {
    return text
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\sçğıöşü]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  bool _isAnswerCorrect(String userAnswer, Question question) {
    final normalizedUser = _normalizeText(userAnswer);
    final normalizedCorrect = _normalizeText(question.correctAnswerText ?? '');
    if (normalizedUser == normalizedCorrect) return true;
    for (var alt in question.alternativeAnswers) {
      if (normalizedUser == _normalizeText(alt)) return true;
    }
    if (normalizedUser.contains(normalizedCorrect) &&
        normalizedCorrect.length >= 3) {
      return true;
    }
    return false;
  }

  bool _isFastAnswer() {
    final elapsed = DateTime.now().difference(_questionStartTime).inSeconds;
    return elapsed <= 5;
  }

  String _getRandomMessage(List<String> messages) {
    messages.shuffle();
    return messages.first;
  }

  void _checkAnswer(int idx, Question question) {
    if (_answered) return;
    if (_wrongAttempts.contains(idx)) return;

    setState(() {
      _selectedOption = idx;
      if (idx == question.correctAnswer) {
        _answered = true;
        _isWrongAnswer = false;
        _correctCount++;
        _streak++;
        if (_streak > _maxStreak) _maxStreak = _streak;

        // İlk denemede doğru mu?
        if (_wrongAttempts.isEmpty) {
          _firstTryCorrect++;
        }

        if (_isFastAnswer() && _wrongAttempts.isEmpty) {
          _fastAnswers++;
          _addScore(12);
          _feedbackMessage = '⚡ Hızlı cevap! +12 puan';
        } else {
          _addScore(10);
          _feedbackMessage = _getRandomMessage([
            '🎉 Süpersin!',
            '⭐ Harika!',
            '🚀 Muhteşem!',
            '💫 Bravo!',
          ]);
        }
      } else {
        _isWrongAnswer = true;
        _wrongAttempts.add(idx);
        _wrongCount++;
        _streak = 0;
        _addScore(-5);
        _feedbackMessage = _getRandomMessage([
          '💪 Neredeyse!',
          '🤔 Tekrar düşün!',
          '🎯 Bir daha dene!',
          '📚 Hadi bakalım!',
        ]);

        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted) {
            setState(() {
              _isWrongAnswer = false;
              _selectedOption = null;
            });
          }
        });
      }
    });
  }

  void _checkFillBlankAnswer(Question question) {
    final userAnswer = _fillBlankController.text.trim();
    if (userAnswer.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('⚠️ Lütfen bir cevap yazın!'),
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }
    final isCorrect = _isAnswerCorrect(userAnswer, question);
    setState(() {
      if (isCorrect) {
        _answered = true;
        _isWrongAnswer = false;
        _correctCount++;
        _streak++;
        if (_streak > _maxStreak) _maxStreak = _streak;

        // İlk denemede doğru mu?
        if (_wrongAttempts.isEmpty) {
          _firstTryCorrect++;
        }

        if (_isFastAnswer() && _wrongAttempts.isEmpty) {
          _fastAnswers++;
          _addScore(12);
          _feedbackMessage = '⚡ Hızlı cevap! +12 puan';
        } else {
          _addScore(10);
          _feedbackMessage = '🎉 Doğru!';
        }
      } else {
        _isWrongAnswer = true;
        _wrongAttempts.add(0);
        _wrongCount++;
        _streak = 0;
        _addScore(-5);
        _feedbackMessage = '💪 Tekrar dene!';
        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted) {
            setState(() {
              _isWrongAnswer = false;
            });
          }
        });
      }
    });
  }

  void _nextQuestion(int totalQuestions) {
    _fillBlankController.clear();
    if (_currentIndex >= totalQuestions - 1) {
      _finishQuiz(totalQuestions);
    } else {
      setState(() {
        _currentIndex++;
        _answered = false;
        _selectedOption = null;
        _wrongAttempts = {};
        _isWrongAnswer = false;
        _feedbackMessage = '';
        _questionStartTime = DateTime.now();
      });
    }
  }

  Future<void> _finishQuiz(int totalQuestions) async {
    await _userService.updateQuizStats(
      totalQuestions: totalQuestions,
      correctAnswers: _correctCount,
    );
    await _userService.markLessonCompleted(widget.lessonId);
    if (!mounted) return;
    _showResult(totalQuestions);
  }

  void _showResult(int totalQuestions) {
    // İlk deneme başarı oranı
    final double firstTryRate = totalQuestions > 0
        ? (_firstTryCorrect / totalQuestions) * 100
        : 0;

    String title;
    IconData icon;
    Color color;
    String subtitle;

    if (firstTryRate == 100) {
      title = 'Mükemmel! 🏆';
      subtitle = 'Hiç hata yapmadın, efsanesin!';
      icon = Icons.emoji_events;
      color = Colors.amber;
    } else if (firstTryRate >= 80) {
      title = 'Harika! 🎉';
      subtitle = 'Çok iyi gidiyorsun!';
      icon = Icons.star;
      color = Colors.green;
    } else if (firstTryRate >= 50) {
      title = 'İyi İş! 👍';
      subtitle = 'Biraz daha pratikle mükemmel olacak.';
      icon = Icons.thumb_up;
      color = Colors.blue;
    } else {
      title = 'Tekrar Dene! 💪';
      subtitle = 'Pes etme, her deneme seni güçlendirir.';
      icon = Icons.refresh;
      color = Colors.orange;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.all(24),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 50),
              ),
              const SizedBox(height: 16),
              Text(title,
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: color)),
              const SizedBox(height: 6),
              Text(subtitle,
                  style: const TextStyle(fontSize: 13, color: Colors.grey),
                  textAlign: TextAlign.center),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _statBox(
                        icon: Icons.check_circle,
                        color: Colors.green,
                        label: 'Doğru',
                        value: '$_correctCount'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _statBox(
                        icon: Icons.cancel,
                        color: Colors.red,
                        label: 'Yanlış Deneme',
                        value: '$_wrongCount'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _statBox(
                        icon: Icons.local_fire_department,
                        color: Colors.deepOrange,
                        label: 'En Uzun Seri',
                        value: '$_maxStreak'),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _statBox(
                        icon: Icons.bolt,
                        color: Colors.purple,
                        label: 'Hızlı Cevap',
                        value: '$_fastAnswers'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                      colors: [Colors.blue.shade400, Colors.blue.shade700]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.star, color: Colors.white, size: 28),
                    const SizedBox(width: 8),
                    Text('Toplam Puan: $_totalScore',
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'İlk Deneme Başarısı: %${firstTryRate.toStringAsFixed(0)}',
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  Widget _statBox({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(label,
              style: TextStyle(fontSize: 11, color: color),
              textAlign: TextAlign.center),
          Text(value,
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quiz'), backgroundColor: Colors.blue),
      body: FutureBuilder<List<Question>>(
        future: _questionsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError ||
              !snapshot.hasData ||
              snapshot.data!.isEmpty) {
            return const Center(child: Text('Bu ders için soru bulunamadı.'));
          }
          final questions = snapshot.data!;
          if (_currentIndex >= questions.length) {
            return const Center(child: Text('Quiz tamamlandı!'));
          }
          final question = questions[_currentIndex];

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: (_currentIndex + 1) / questions.length,
                    backgroundColor: Colors.grey.shade200,
                    valueColor:
                    const AlwaysStoppedAnimation<Color>(Colors.blue),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Soru ${_currentIndex + 1} / ${questions.length}',
                      style:
                      const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    Row(
                      children: [
                        if (_streak >= 2)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.deepOrange.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.local_fire_department,
                                    color: Colors.deepOrange, size: 16),
                                const SizedBox(width: 4),
                                Text('$_streak',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.deepOrange)),
                              ],
                            ),
                          ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text('⭐ $_totalScore',
                              style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange)),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(question.question,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),

                if (_feedbackMessage.isNotEmpty && _answered)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: Text(_feedbackMessage,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                            fontSize: 15)),
                  ),
                if (_isWrongAnswer)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Text(_feedbackMessage,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                            fontSize: 15)),
                  ),
                const SizedBox(height: 12),

                if (question.type == 'multiple_choice' ||
                    question.type == 'true_false')
                  ...question.options.asMap().entries.map((entry) {
                    int idx = entry.key;
                    String option = entry.value;
                    bool isWrong = _wrongAttempts.contains(idx);
                    bool isSelected = _selectedOption == idx;
                    bool isCorrect = idx == question.correctAnswer;

                    Color bgColor;
                    if (_answered && isCorrect) {
                      bgColor = Colors.green;
                    } else if (isSelected && _isWrongAnswer) {
                      bgColor = Colors.red;
                    } else if (isWrong) {
                      bgColor = Colors.red.shade300;
                    } else {
                      bgColor = Colors.blue;
                    }

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: ElevatedButton(
                        onPressed: (isWrong || _answered)
                            ? null
                            : () => _checkAnswer(idx, question),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: bgColor,
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          disabledBackgroundColor: isWrong
                              ? Colors.red.shade300
                              : (_answered && isCorrect
                              ? Colors.green
                              : Colors.grey.shade400),
                        ),
                        child: Text(
                          option,
                          style: TextStyle(
                            color: isWrong ? Colors.white70 : Colors.white,
                            fontSize: 16,
                            decoration: isWrong
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                    );
                  })
                else if (question.type == 'fill_blank')
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        TextField(
                          controller: _fillBlankController,
                          decoration: InputDecoration(
                            labelText: 'Cevabınız',
                            border: const OutlineInputBorder(),
                            enabled: !_answered,
                            errorText: _isWrongAnswer
                                ? 'Yanlış cevap, tekrar dene!'
                                : null,
                          ),
                          enabled: !_answered,
                          onSubmitted: (_) =>
                              _checkFillBlankAnswer(question),
                        ),
                        const SizedBox(height: 12),
                        if (!_answered)
                          ElevatedButton(
                            onPressed: () =>
                                _checkFillBlankAnswer(question),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                            child: const Text('Cevabı Kontrol Et',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 16)),
                          ),
                      ],
                    ),
                  ),

                const SizedBox(height: 20),

                if (_answered)
                  ElevatedButton(
                    onPressed: () => _nextQuestion(questions.length),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(
                      _currentIndex < questions.length - 1
                          ? 'Sonraki Soru →'
                          : 'Bitir 🏁',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 16),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
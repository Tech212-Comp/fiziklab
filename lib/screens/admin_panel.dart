import 'package:flutter/material.dart';
import '../services/lesson_service.dart';
import '../services/quiz_service.dart';
import '../models/lesson.dart';
import '../models/question.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> with SingleTickerProviderStateMixin {
  final LessonService _lessonService = LessonService();
  final QuizService _quizService = QuizService();

  late TabController _tabController;

  // Ders formu değişkenleri
  final _lessonFormValidateKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _contentController = TextEditingController();
  final _durationController = TextEditingController();
  final _difficultyController = TextEditingController();
  String? _editingLessonId;

  // Soru formu değişkenleri
  final _questionFormValidateKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  final List<TextEditingController> _optionControllers = [
    TextEditingController(),
    TextEditingController(),
  ];
  final _alternativeAnswersController = TextEditingController();
  int _correctAnswerIndex = 0;
  String _selectedLessonId = '';
  String? _editingQuestionId;
  String _questionType = 'multiple_choice';

  List<Lesson> _lessons = [];
  List<Question> _questions = [];
  bool _isLoadingLessons = true;
  bool _isLoadingQuestions = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadLessons();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadLessons() async {
    setState(() => _isLoadingLessons = true);
    _lessons = await _lessonService.getAllLessons(forceRefresh: true);
    setState(() => _isLoadingLessons = false);

    // Eğer seçili ders silinmişse veya geçersizse, listedeki ilk dersi seç
    if (_lessons.isNotEmpty && !_lessons.any((l) => l.id == _selectedLessonId)) {
      _selectedLessonId = _lessons.first.id;
      _loadQuestions(_selectedLessonId);
    } else if (_lessons.isEmpty) {
      _selectedLessonId = '';
      setState(() => _questions.clear()); // Ders kalmadıysa soruları temizle
    }
  }

  Future<void> _loadQuestions(String lessonId) async {
    setState(() => _isLoadingQuestions = true);
    _questions = await _quizService.getQuestionsForLesson(lessonId);
    setState(() => _isLoadingQuestions = false);
  }

  // ===== MODERN TASARIM YARDIMCISI =====
  InputDecoration _inputDecoration(String label, {String? hint, IconData? icon}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon != null ? Icon(icon, color: Colors.blue.shade400) : null,
      filled: true,
      fillColor: Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.blue, width: 2),
      ),
    );
  }

  // ===== DERS FORMU =====
  void _openLessonForm([Lesson? lesson]) {
    if (lesson != null) {
      _editingLessonId = lesson.id;
      _titleController.text = lesson.title;
      _descriptionController.text = lesson.description;
      _contentController.text = lesson.content;
      _durationController.text = lesson.duration.toString();
      _difficultyController.text = lesson.difficulty;
    } else {
      _editingLessonId = null;
      _clearLessonFormData();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20, right: 20, top: 20,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: _lessonFormValidateKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)))),
                  const SizedBox(height: 20),
                  Text(_editingLessonId == null ? 'Yeni Ders Ekle' : 'Dersi Düzenle', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  TextFormField(controller: _titleController, decoration: _inputDecoration('Ders Başlığı', icon: Icons.title), validator: (v) => v!.isEmpty ? 'Gerekli' : null),
                  const SizedBox(height: 12),
                  TextFormField(controller: _descriptionController, decoration: _inputDecoration('Kısa Açıklama', icon: Icons.short_text), validator: (v) => v!.isEmpty ? 'Gerekli' : null),
                  const SizedBox(height: 12),
                  TextFormField(controller: _contentController, decoration: _inputDecoration('Ders İçeriği', icon: Icons.article), maxLines: 4, validator: (v) => v!.isEmpty ? 'Gerekli' : null),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: TextFormField(controller: _durationController, decoration: _inputDecoration('Süre (dk)', hint: '5', icon: Icons.timer), keyboardType: TextInputType.number)),
                      const SizedBox(width: 12),
                      Expanded(child: TextFormField(controller: _difficultyController, decoration: _inputDecoration('Zorluk', hint: 'başlangıç', icon: Icons.speed))),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity, height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_lessonFormValidateKey.currentState!.validate()) {
                          _saveLesson();
                          Navigator.pop(context);
                        }
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                      child: Text(_editingLessonId == null ? 'Dersi Kaydet' : 'Güncelle', style: const TextStyle(fontSize: 16, color: Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _saveLesson() async {
    final lesson = Lesson(
      id: _editingLessonId ?? '',
      title: _titleController.text,
      description: _descriptionController.text,
      content: _contentController.text,
      duration: int.tryParse(_durationController.text) ?? 5,
      difficulty: _difficultyController.text.isNotEmpty ? _difficultyController.text : 'başlangıç',
      isCustom: true,
    );

    if (_editingLessonId == null) {
      await _lessonService.addLesson(lesson);
    } else {
      await _lessonService.updateLesson(_editingLessonId!, lesson);
    }
    _loadLessons();
  }

  void _clearLessonFormData() {
    _titleController.clear();
    _descriptionController.clear();
    _contentController.clear();
    _durationController.clear();
    _difficultyController.clear();
  }

  // ===== SORU FORMU =====
  void _openQuestionForm([Question? question]) {
    if (_selectedLessonId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lütfen önce bir ders seçin!')));
      return;
    }

    if (question != null) {
      _editingQuestionId = question.id;
      _questionType = question.type;
      _questionController.text = question.question;
      _optionControllers.clear();
      if (question.type == 'fill_blank') {
        _optionControllers.add(TextEditingController(text: question.correctAnswerText ?? ''));
        _optionControllers.add(TextEditingController());
        _alternativeAnswersController.text = question.alternativeAnswers.join(', ');
        _correctAnswerIndex = 0;
      } else {
        for (var option in question.options) {
          _optionControllers.add(TextEditingController(text: option));
        }
        if (_optionControllers.length < 2) _optionControllers.add(TextEditingController());
        _correctAnswerIndex = question.correctAnswer;
      }
    } else {
      _editingQuestionId = null;
      _questionType = 'multiple_choice';
      _questionController.clear();
      _alternativeAnswersController.clear();
      _optionControllers.clear();
      _optionControllers.add(TextEditingController());
      _optionControllers.add(TextEditingController());
      _correctAnswerIndex = 0;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
              child: SingleChildScrollView(
                child: Form(
                  key: _questionFormValidateKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(child: Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)))),
                      const SizedBox(height: 20),
                      Text(_editingQuestionId == null ? 'Yeni Soru Ekle' : 'Soruyu Düzenle', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('Ders: ${_lessons.firstWhere((l) => l.id == _selectedLessonId).title}', style: const TextStyle(fontSize: 16, color: Colors.blue, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 20),

                      // Soru Tipi (Modern Dropdown)
                      DropdownButtonFormField<String>(
                        value: _questionType,
                        decoration: _inputDecoration('Soru Tipi', icon: Icons.category),
                        dropdownColor: Colors.white,
                        elevation: 8,
                        borderRadius: BorderRadius.circular(16),
                        itemHeight: 60,
                        icon: const Icon(Icons.keyboard_arrow_down, color: Colors.blue),
                        items: const [
                          DropdownMenuItem(value: 'multiple_choice', child: Text('Çoktan Seçmeli', style: TextStyle(fontWeight: FontWeight.w500))),
                          DropdownMenuItem(value: 'true_false', child: Text('Doğru / Yanlış', style: TextStyle(fontWeight: FontWeight.w500))),
                          DropdownMenuItem(value: 'fill_blank', child: Text('Boşluk Doldurma', style: TextStyle(fontWeight: FontWeight.w500))),
                        ],
                        onChanged: (value) {
                          setModalState(() {
                            _questionType = value!;
                            if (_questionType == 'true_false') {
                              _optionControllers.clear();
                              _optionControllers.add(TextEditingController(text: 'Doğru'));
                              _optionControllers.add(TextEditingController(text: 'Yanlış'));
                              _correctAnswerIndex = 0;
                            } else if (_questionType == 'multiple_choice' && _optionControllers.length < 2) {
                              _optionControllers.clear();
                              _optionControllers.add(TextEditingController());
                              _optionControllers.add(TextEditingController());
                            }
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(controller: _questionController, decoration: _inputDecoration('Soru Metni', icon: Icons.help_outline), maxLines: 2, validator: (v) => v!.isEmpty ? 'Gerekli' : null),
                      const SizedBox(height: 16),

                      if (_questionType == 'multiple_choice' || _questionType == 'true_false')
                        ..._optionControllers.asMap().entries.map((entry) {
                          int idx = entry.key;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: entry.value,
                                    decoration: _inputDecoration('Seçenek ${idx + 1}', icon: idx == _correctAnswerIndex ? Icons.check_circle : Icons.radio_button_unchecked),
                                    enabled: _questionType != 'true_false',
                                    validator: (v) => (idx < 2 && (v == null || v.isEmpty)) ? 'Gerekli' : null,
                                  ),
                                ),
                                if (_questionType == 'multiple_choice' && idx == _correctAnswerIndex)
                                  const Padding(padding: EdgeInsets.only(left: 8), child: Text('Doğru', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold))),
                              ],
                            ),
                          );
                        })
                      else if (_questionType == 'fill_blank')
                        TextFormField(controller: _optionControllers[0], decoration: _inputDecoration('Doğru Cevap', hint: 'Kullanıcının yazacağı tam kelime', icon: Icons.edit), validator: (v) => (v == null || v.isEmpty) ? 'Gerekli' : null),

                      const SizedBox(height: 12),

                      if (_questionType == 'multiple_choice' || _questionType == 'true_false')
                        Wrap(
                          spacing: 16, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (_questionType == 'multiple_choice')
                              ActionChip(avatar: const Icon(Icons.add, size: 18), label: const Text('Şık Ekle'), onPressed: _optionControllers.length < 6 ? () => setModalState(() => _optionControllers.add(TextEditingController())) : null),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('Doğru Şık: ', style: TextStyle(fontWeight: FontWeight.bold)),
                                // Doğru Şık Dropdown (Modernize edildi)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade50,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.grey.shade200),
                                  ),
                                  child: DropdownButton<int>(
                                    value: _correctAnswerIndex,
                                    underline: const SizedBox(), // Alt çizgiyi kaldır
                                    icon: const Icon(Icons.keyboard_arrow_down, color: Colors.blue, size: 20),
                                    dropdownColor: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    elevation: 4,
                                    items: List.generate(_questionType == 'true_false' ? 2 : _optionControllers.length, (i) => DropdownMenuItem(value: i, child: Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.bold)))),
                                    onChanged: (v) => setModalState(() => _correctAnswerIndex = v!),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                      if (_questionType == 'fill_blank')
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: TextFormField(controller: _alternativeAnswersController, decoration: _inputDecoration('Alternatif Cevaplar (İsteğe Bağlı)', hint: 'newton, newton yasası', icon: Icons.list)),
                        ),

                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity, height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_questionFormValidateKey.currentState!.validate()) {
                              _saveQuestion();
                              Navigator.pop(context);
                            }
                          },
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                          child: Text(_editingQuestionId == null ? 'Soruyu Kaydet' : 'Güncelle', style: const TextStyle(fontSize: 16, color: Colors.white)),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _saveQuestion() async {
    Question question;
    if (_questionType == 'multiple_choice') {
      final options = _optionControllers.map((c) => c.text.trim()).where((t) => t.isNotEmpty).toList();
      question = Question(id: _editingQuestionId ?? '', lessonId: _selectedLessonId, question: _questionController.text, options: options, correctAnswer: _correctAnswerIndex, type: 'multiple_choice');
    } else if (_questionType == 'true_false') {
      question = Question(id: _editingQuestionId ?? '', lessonId: _selectedLessonId, question: _questionController.text, options: ['Doğru', 'Yanlış'], correctAnswer: _correctAnswerIndex, type: 'true_false');
    } else {
      final alternatives = _alternativeAnswersController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      question = Question(id: _editingQuestionId ?? '', lessonId: _selectedLessonId, question: _questionController.text, options: [], correctAnswer: 0, correctAnswerText: _optionControllers[0].text.trim(), alternativeAnswers: alternatives, type: 'fill_blank');
    }

    if (_editingQuestionId == null) {
      await _quizService.addQuestion(question);
    } else {
      await _quizService.updateQuestion(_editingQuestionId!, question);
    }
    _loadQuestions(_selectedLessonId);
  }

  Future<void> _deleteQuestion(String id) async {
    await _quizService.deleteQuestion(id);
    _loadQuestions(_selectedLessonId);
  }

  Future<void> _deleteLesson(String id) async {
    await _lessonService.deleteLesson(id);
    // Eğer silinen ders, o an seçili olan ders ise seçimi sıfırla ki hata vermesin
    if (_selectedLessonId == id) {
      _selectedLessonId = '';
    }
    _loadLessons();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Admin Paneli', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blue,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          tabs: const [
            Tab(icon: Icon(Icons.menu_book), text: 'Dersler'),
            Tab(icon: Icon(Icons.quiz), text: 'Sorular'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // ========== DERSLER SEKMESİ ==========
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(
                  width: double.infinity, height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () => _openLessonForm(),
                    icon: const Icon(Icons.add, color: Colors.white),
                    label: const Text('Yeni Ders Ekle', style: TextStyle(fontSize: 16, color: Colors.white)),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  ),
                ),
              ),
              Expanded(
                child: _isLoadingLessons
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _lessons.length,
                  itemBuilder: (context, index) {
                    final lesson = _lessons[index];
                    return Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        title: Text(lesson.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        subtitle: Padding(padding: const EdgeInsets.only(top: 4), child: Text(lesson.description, maxLines: 2, overflow: TextOverflow.ellipsis)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _openLessonForm(lesson)),
                            IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteLesson(lesson.id)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),

          // ========== SORULAR SEKMESİ ==========
          Column(
            children: [
              // DERS SEÇİCİ (Modern Dropdown)
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.white,
                child: DropdownButtonFormField<String>(
                  value: _lessons.any((l) => l.id == _selectedLessonId) ? _selectedLessonId : null, // GÜVENLİ KONTROL
                  decoration: _inputDecoration('Ders Seçin', icon: Icons.book),
                  dropdownColor: Colors.white,
                  elevation: 8,
                  borderRadius: BorderRadius.circular(16),
                  itemHeight: 60,
                  icon: const Icon(Icons.keyboard_arrow_down, color: Colors.blue),
                  items: _lessons.map((lesson) => DropdownMenuItem(
                    value: lesson.id, // HATA BURADAYDI, DÜZELTİLDİ
                    child: Text(lesson.title, style: const TextStyle(fontWeight: FontWeight.w500)),
                  )).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedLessonId = value);
                      _loadQuestions(value);
                    }
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(
                  width: double.infinity, height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () => _openQuestionForm(),
                    icon: const Icon(Icons.add, color: Colors.white),
                    label: const Text('Bu Derse Yeni Soru Ekle', style: TextStyle(fontSize: 16, color: Colors.white)),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  ),
                ),
              ),
              Expanded(
                child: _isLoadingQuestions
                    ? const Center(child: CircularProgressIndicator())
                    : _questions.isEmpty
                    ? const Center(child: Text('Bu ders için henüz soru yok.', style: TextStyle(color: Colors.grey)))
                    : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _questions.length,
                  itemBuilder: (context, index) {
                    final question = _questions[index];
                    return Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        title: Text(question.question, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            question.type == 'fill_blank'
                                ? 'Boşluk Doldurma • ${question.correctAnswerText}'
                                : question.type == 'true_false'
                                ? 'Doğru/Yanlış • Cevap: ${question.options[question.correctAnswer]}'
                                : 'Çoktan Seçmeli • ${question.correctAnswer + 1}. Şık',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _openQuestionForm(question)),
                            IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteQuestion(question.id)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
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

class _AdminPanelState extends State<AdminPanel> {
  final LessonService _lessonService = LessonService();
  final QuizService _quizService = QuizService();

  final GlobalKey _lessonFormKey = GlobalKey();
  final GlobalKey _questionFormKey = GlobalKey();

  bool _isEditingLesson = false;
  bool _isEditingQuestion = false;

  // Ders formu
  final _lessonFormValidateKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _contentController = TextEditingController();
  final _durationController = TextEditingController();
  final _difficultyController = TextEditingController();
  String? _editingLessonId;

  // Soru formu
  final _questionFormValidateKey = GlobalKey<FormState>();
  final _questionController = TextEditingController();
  final List<TextEditingController> _optionControllers = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];
  final _alternativeAnswersController = TextEditingController(); // 🔥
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
    _loadLessons();
  }

  void _scrollToForm(GlobalKey key) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = key.currentContext;
      if (context != null) {
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          alignment: 0.1,
        );
      }
    });
  }

  Future<void> _loadLessons() async {
    setState(() => _isLoadingLessons = true);
    _lessons = await _lessonService.getAllLessons(forceRefresh: true);
    setState(() => _isLoadingLessons = false);
    if (_lessons.isNotEmpty && _selectedLessonId.isEmpty) {
      _selectedLessonId = _lessons.first.id;
      _loadQuestions(_selectedLessonId);
    }
  }

  Future<void> _loadQuestions(String lessonId) async {
    setState(() => _isLoadingQuestions = true);
    _questions = await _quizService.getQuestionsForLesson(lessonId);
    setState(() => _isLoadingQuestions = false);
  }

  // ===== DERS İŞLEMLERİ =====
  Future<void> _saveLesson() async {
    if (!_lessonFormValidateKey.currentState!.validate()) return;

    final lesson = Lesson(
      id: _editingLessonId ?? '',
      title: _titleController.text,
      description: _descriptionController.text,
      content: _contentController.text,
      duration: int.tryParse(_durationController.text) ?? 0,
      difficulty: _difficultyController.text.isNotEmpty
          ? _difficultyController.text
          : 'başlangıç',
      isCustom: true,
    );

    if (_editingLessonId == null) {
      await _lessonService.addLesson(lesson);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Ders eklendi!')),
      );
    } else {
      await _lessonService.updateLesson(_editingLessonId!, lesson);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Ders güncellendi!')),
      );
    }

    _clearLessonForm();
    _loadLessons();
  }

  void _clearLessonForm() {
    _titleController.clear();
    _descriptionController.clear();
    _contentController.clear();
    _durationController.clear();
    _difficultyController.clear();
    setState(() {
      _editingLessonId = null;
      _isEditingLesson = false;
    });
  }

  void _editLesson(Lesson lesson) {
    setState(() {
      _editingLessonId = lesson.id;
      _isEditingLesson = true;
      _titleController.text = lesson.title;
      _descriptionController.text = lesson.description;
      _contentController.text = lesson.content;
      _durationController.text = lesson.duration.toString();
      _difficultyController.text = lesson.difficulty;
    });
    _scrollToForm(_lessonFormKey);
  }

  // ===== SORU İŞLEMLERİ =====
  Future<void> _saveQuestion() async {
    if (!_questionFormValidateKey.currentState!.validate()) return;
    if (_selectedLessonId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('⚠️ Lütfen bir ders seçin!')),
      );
      return;
    }

    Question question;

    if (_questionType == 'multiple_choice') {
      final options = _optionControllers
          .map((c) => c.text.trim())
          .where((t) => t.isNotEmpty)
          .toList();

      if (options.length < 2) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('⚠️ En az 2 şık gerekli!')),
        );
        return;
      }

      question = Question(
        id: _editingQuestionId ?? '',
        lessonId: _selectedLessonId,
        question: _questionController.text,
        options: options,
        correctAnswer: _correctAnswerIndex,
        type: 'multiple_choice',
      );
    } else if (_questionType == 'true_false') {
      question = Question(
        id: _editingQuestionId ?? '',
        lessonId: _selectedLessonId,
        question: _questionController.text,
        options: ['Doğru', 'Yanlış'],
        correctAnswer: _correctAnswerIndex,
        type: 'true_false',
      );
    } else {
      // fill_blank
      final correctText = _optionControllers[0].text.trim();
      if (correctText.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('⚠️ Doğru cevap boş olamaz!')),
        );
        return;
      }

      final alternatives = _alternativeAnswersController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      question = Question(
        id: _editingQuestionId ?? '',
        lessonId: _selectedLessonId,
        question: _questionController.text,
        options: [],
        correctAnswer: 0,
        correctAnswerText: correctText,
        alternativeAnswers: alternatives,
        type: 'fill_blank',
      );
    }

    if (_editingQuestionId == null) {
      await _quizService.addQuestion(question);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Soru eklendi!')),
      );
    } else {
      await _quizService.updateQuestion(_editingQuestionId!, question);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Soru güncellendi!')),
      );
    }

    _clearQuestionForm();
    _loadQuestions(_selectedLessonId);
  }

  void _clearQuestionForm() {
    _questionController.clear();
    _alternativeAnswersController.clear();
    for (var c in _optionControllers) {
      c.clear();
    }
    setState(() {
      _correctAnswerIndex = 0;
      _editingQuestionId = null;
      _isEditingQuestion = false;
      _questionType = 'multiple_choice';
      _optionControllers.clear();
      for (int i = 0; i < 4; i++) {
        _optionControllers.add(TextEditingController());
      }
    });
  }

  void _editQuestion(Question question) {
    setState(() {
      _editingQuestionId = question.id;
      _isEditingQuestion = true;
      _questionType = question.type;
      _questionController.text = question.question;

      _optionControllers.clear();
      if (question.type == 'fill_blank') {
        _optionControllers.add(
          TextEditingController(text: question.correctAnswerText ?? ''),
        );
        _alternativeAnswersController.text = question.alternativeAnswers.join(', ');
        _optionControllers.add(TextEditingController());
        _optionControllers.add(TextEditingController());
        _optionControllers.add(TextEditingController());
        _correctAnswerIndex = 0;
      } else {
        for (var option in question.options) {
          _optionControllers.add(TextEditingController(text: option));
        }
        while (_optionControllers.length < 4) {
          _optionControllers.add(TextEditingController());
        }
        _correctAnswerIndex = question.correctAnswer;
      }
    });
    _scrollToForm(_questionFormKey);
  }

  Future<void> _deleteQuestion(String id) async {
    final messenger = ScaffoldMessenger.of(context);
    await _quizService.deleteQuestion(id);
    _loadQuestions(_selectedLessonId);
    if (!mounted) return;
    messenger.showSnackBar(
      const SnackBar(content: Text('🗑️ Soru silindi!')),
    );
  }

  void _addOption() {
    if (_optionControllers.length >= 6) return;
    setState(() {
      _optionControllers.add(TextEditingController());
    });
  }

  void _removeOption(int index) {
    if (_optionControllers.length <= 2) return;
    setState(() {
      _optionControllers[index].dispose();
      _optionControllers.removeAt(index);
      if (_correctAnswerIndex >= _optionControllers.length) {
        _correctAnswerIndex = _optionControllers.length - 1;
      }
    });
  }

  Widget _buildHighlightedCard({
    required Widget child,
    required bool isHighlighted,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: isHighlighted ? Colors.orange.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: isHighlighted
            ? Border.all(color: Colors.orange, width: 2)
            : Border.all(color: Colors.transparent, width: 2),
        boxShadow: [
          BoxShadow(
            color: isHighlighted
                ? Colors.orange.withOpacity(0.3)
                : Colors.black.withOpacity(0.1),
            blurRadius: isHighlighted ? 12 : 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Paneli'),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ========== DERS EKLE/GÜNCELLE ==========
            Container(
              key: _lessonFormKey,
              child: _buildHighlightedCard(
                isHighlighted: _isEditingLesson,
                child: Form(
                  key: _lessonFormValidateKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _editingLessonId == null
                            ? '📘 Yeni Ders Ekle'
                            : '✏️ Dersi Düzenle',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(labelText: 'Başlık'),
                        validator: (v) => v!.isEmpty ? 'Gerekli' : null,
                      ),
                      TextFormField(
                        controller: _descriptionController,
                        decoration:
                        const InputDecoration(labelText: 'Kısa açıklama'),
                        validator: (v) => v!.isEmpty ? 'Gerekli' : null,
                      ),
                      TextFormField(
                        controller: _contentController,
                        decoration: const InputDecoration(labelText: 'İçerik'),
                        maxLines: 3,
                        validator: (v) => v!.isEmpty ? 'Gerekli' : null,
                      ),
                      TextFormField(
                        controller: _durationController,
                        decoration:
                        const InputDecoration(labelText: 'Süre (dk)'),
                        keyboardType: TextInputType.number,
                        validator: (v) => v!.isEmpty ? 'Gerekli' : null,
                      ),
                      TextFormField(
                        controller: _difficultyController,
                        decoration: const InputDecoration(
                          labelText: 'Zorluk (başlangıç/orta/ileri)',
                          hintText: 'Varsayılan: başlangıç',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _saveLesson,
                              child: Text(
                                _editingLessonId == null
                                    ? 'Ders Ekle'
                                    : 'Güncelle',
                              ),
                            ),
                          ),
                          if (_editingLessonId != null) ...[
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: _clearLessonForm,
                              child: const Text('İptal'),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ========== SORU EKLE/GÜNCELLE ==========
            Container(
              key: _questionFormKey,
              child: _buildHighlightedCard(
                isHighlighted: _isEditingQuestion,
                child: Form(
                  key: _questionFormValidateKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _editingQuestionId == null
                            ? '❓ Yeni Soru Ekle'
                            : '✏️ Soruyu Düzenle',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedLessonId.isNotEmpty
                            ? _selectedLessonId
                            : null,
                        decoration:
                        const InputDecoration(labelText: 'Ders Seç'),
                        items: _lessons.map((lesson) {
                          return DropdownMenuItem<String>(
                            value: lesson.id,
                            child: Text(lesson.title),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedLessonId = value!;
                          });
                          _loadQuestions(value!);
                        },
                        validator: (v) => v == null ? 'Ders seçin' : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _questionType,
                        decoration:
                        const InputDecoration(labelText: 'Soru Tipi'),
                        items: const [
                          DropdownMenuItem(
                            value: 'multiple_choice',
                            child: Text('Çoktan Seçmeli'),
                          ),
                          DropdownMenuItem(
                            value: 'true_false',
                            child: Text('Doğru / Yanlış'),
                          ),
                          DropdownMenuItem(
                            value: 'fill_blank',
                            child: Text('Boşluk Doldurma'),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _questionType = value!;
                            if (_questionType == 'true_false') {
                              _optionControllers[0].text = 'Doğru';
                              _optionControllers[1].text = 'Yanlış';
                              _correctAnswerIndex = 0;
                            }
                          });
                        },
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _questionController,
                        decoration: const InputDecoration(
                          labelText: 'Soru Metni',
                        ),
                        validator: (v) => v!.isEmpty ? 'Gerekli' : null,
                      ),
                      const SizedBox(height: 12),

                      if (_questionType == 'multiple_choice' ||
                          _questionType == 'true_false')
                        ..._optionControllers
                            .asMap()
                            .entries
                            .where((entry) {
                          if (_questionType == 'true_false') {
                            return entry.key < 2;
                          }
                          return true;
                        }).map((entry) {
                          int idx = entry.key;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: entry.value,
                                    decoration: InputDecoration(
                                      labelText: 'Seçenek ${idx + 1}',
                                      suffixIcon: idx == _correctAnswerIndex
                                          ? const Icon(
                                        Icons.check_circle,
                                        color: Colors.green,
                                      )
                                          : null,
                                    ),
                                    enabled: _questionType != 'true_false',
                                    validator: (v) =>
                                    (idx < 2 &&
                                        (v == null || v.isEmpty))
                                        ? 'Gerekli'
                                        : null,
                                  ),
                                ),
                                if (_optionControllers.length > 2 &&
                                    _questionType == 'multiple_choice')
                                  IconButton(
                                    icon: const Icon(
                                      Icons.remove_circle,
                                      color: Colors.red,
                                    ),
                                    onPressed: () => _removeOption(idx),
                                  ),
                              ],
                            ),
                          );
                        })
                      else if (_questionType == 'fill_blank')
                        Column(
                          children: [
                            TextFormField(
                              controller: _optionControllers[0],
                              decoration: const InputDecoration(
                                labelText: 'Doğru Cevap',
                                helperText:
                                'Kullanıcının yazması gereken doğru cevabı girin.',
                              ),
                              validator: (v) =>
                              (v == null || v.isEmpty) ? 'Gerekli' : null,
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _alternativeAnswersController,
                              decoration: const InputDecoration(
                                labelText: 'Alternatif Cevaplar (isteğe bağlı)',
                                helperText:
                                'Virgülle ayırın: newton, newton yasası, eylemsizlik',
                              ),
                            ),
                          ],
                        ),

                      const SizedBox(height: 8),

                      if (_questionType == 'multiple_choice' ||
                          _questionType == 'true_false')
                        Row(
                          children: [
                            if (_questionType == 'multiple_choice')
                              TextButton.icon(
                                onPressed: _optionControllers.length < 6
                                    ? _addOption
                                    : null,
                                icon: const Icon(Icons.add),
                                label: const Text('Şık Ekle'),
                              ),
                            const Spacer(),
                            const Text(
                              'Doğru: ',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 8),
                            DropdownButton<int>(
                              value: _correctAnswerIndex,
                              items: List.generate(
                                _questionType == 'true_false'
                                    ? 2
                                    : _optionControllers.length,
                                    (i) => DropdownMenuItem(
                                  value: i,
                                  child: Text('${i + 1}'),
                                ),
                              ),
                              onChanged: (v) {
                                setState(() => _correctAnswerIndex = v!);
                              },
                            ),
                          ],
                        ),

                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _saveQuestion,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                              ),
                              child: Text(
                                _editingQuestionId == null
                                    ? 'Soru Ekle'
                                    : 'Güncelle',
                              ),
                            ),
                          ),
                          if (_editingQuestionId != null) ...[
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: _clearQuestionForm,
                              child: const Text('İptal'),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ========== MEVCUT SORULAR ==========
            const Text(
              '❓ Mevcut Sorular (Seçili Ders)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _isLoadingQuestions
                ? const Center(child: CircularProgressIndicator())
                : _questions.isEmpty
                ? const Text(
              'Bu ders için henüz soru eklenmemiş.',
              style: TextStyle(color: Colors.grey),
            )
                : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _questions.length,
              itemBuilder: (context, index) {
                final question = _questions[index];
                String typeLabel;
                switch (question.type) {
                  case 'multiple_choice':
                    typeLabel = 'Çoktan Seçmeli';
                    break;
                  case 'true_false':
                    typeLabel = 'Doğru/Yanlış';
                    break;
                  case 'fill_blank':
                    typeLabel = 'Boşluk Doldurma';
                    break;
                  default:
                    typeLabel = 'Bilinmeyen';
                }

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    title: Text(
                      question.question,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '$typeLabel • Doğru: ${question.type == "fill_blank" ? (question.correctAnswerText ?? "") : "${question.correctAnswer + 1}. şık"}',
                    ),
                    onTap: () => _editQuestion(question),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                      ),
                      onPressed: () => _deleteQuestion(question.id),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),

            // ========== MEVCUT DERSLER ==========
            const Text(
              '📚 Mevcut Dersler',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _isLoadingLessons
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _lessons.length,
              itemBuilder: (context, index) {
                final lesson = _lessons[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    title: Text(lesson.title),
                    subtitle: Text(lesson.description),
                    onTap: () => _editLesson(lesson),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete,
                        color: Colors.red,
                      ),
                      onPressed: () async {
                        final messenger =
                        ScaffoldMessenger.of(context);
                        await _lessonService.deleteLesson(lesson.id);
                        _loadLessons();
                        if (!mounted) return;
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text('🗑️ Ders silindi!'),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
class Lesson {
  final String id;
  final String title;
  final String description;
  final String content;
  final int duration;

  Lesson({
    required this.id,
    required this.title,
    required this.description,
    required this.content,
    required this.duration,
  });
}

List<Lesson> sampleLessons = [
  Lesson(
    id: 'newton_1',
    title: 'Newton\'un 1. Yasası',
    description: 'Eylemsizlik yasası',
    content: 'Bir cisme etki eden net kuvvet sıfır ise, cisim duruyorsa durmaya, hareket ediyorsa sabit hızla hareket etmeye devam eder.',
    duration: 3,
  ),
  Lesson(
    id: 'newton_2',
    title: 'Newton\'un 2. Yasası',
    description: 'Dinamiğin temel yasası',
    content: 'Bir cismin ivmesi, üzerine etki eden net kuvvetle doğru, kütlesiyle ters orantılıdır. F = m * a',
    duration: 4,
  ),
  Lesson(
    id: 'newton_3',
    title: 'Newton\'un 3. Yasası',
    description: 'Etki-tepki yasası',
    content: 'Her etkiye karşılık eşit ve zıt yönde bir tepki vardır.',
    duration: 3,
  ),
  Lesson(
    id: 'energy',
    title: 'Enerji Korunumu',
    description: 'Enerji yok edilemez, dönüşür.',
    content: 'Enerji bir sistemden başka bir sisteme aktarılabilir veya biçim değiştirebilir, ancak toplam enerji miktarı değişmez.',
    duration: 5,
  ),
  Lesson(
    id: 'work',
    title: 'İş ve Güç',
    description: 'Fiziksel iş ve güç kavramları',
    content: 'İş = Kuvvet x Yol. Güç ise birim zamanda yapılan iştir.',
    duration: 4,
  ),
];
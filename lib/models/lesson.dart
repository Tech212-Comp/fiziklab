import 'package:cloud_firestore/cloud_firestore.dart';

class Lesson {
  final String id;
  final String title;
  final String description;
  final String content;
  final int duration;
  final String difficulty;
  final String? imageUrl;
  final bool isCustom; // ✅ KÜÇÜK HARF

  Lesson({
    required this.id,
    required this.title,
    required this.description,
    required this.content,
    required this.duration,
    required this.difficulty,
    this.imageUrl,
    this.isCustom = false,
  });

  factory Lesson.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Lesson(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      content: data['content'] as String? ?? '',
      duration: data['duration'] as int? ?? 0,
      difficulty: data['difficulty'] as String? ?? 'başlangıç',
      imageUrl: data['imageUrl'] as String?,
      isCustom: data['isCustom'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'content': content,
      'duration': duration,
      'difficulty': difficulty,
      'imageUrl': imageUrl,
      'isCustom': isCustom,
    };
  }
}
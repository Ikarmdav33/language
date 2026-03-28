class LanguageCategory {
  final String id;
  final String name;
  final String icon; // Icon name from FontAwesome or Material
  final List<Lesson> lessons;

  LanguageCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.lessons,
  });

  factory LanguageCategory.fromJson(Map<String, dynamic> json) {
    return LanguageCategory(
      id: json['id'],
      name: json['name'],
      icon: json['icon'],
      lessons: (json['lessons'] as List)
          .map((l) => Lesson.fromJson(l))
          .toList(),
    );
  }
}

class Lesson {
  final String id;
  final String original; // e.g. "Hello"
  final String translation; // e.g. "Hola"
  final String pronunciation; // e.g. "Oh-la"
  final String categoryId;
  bool isCompleted;

  Lesson({
    required this.id,
    required this.original,
    required this.translation,
    required this.pronunciation,
    required this.categoryId,
    this.isCompleted = false,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'],
      original: json['original'],
      translation: json['translation'],
      pronunciation: json['pronunciation'],
      categoryId: json['categoryId'],
      isCompleted: json['isCompleted'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'original': original,
    'translation': translation,
    'pronunciation': pronunciation,
    'categoryId': categoryId,
    'isCompleted': isCompleted,
  };
}

class QuizQuestion {
  final String id;
  final String question;
  final List<String> options;
  final int correctAnswerIndex;
  final String lessonId;

  QuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
    required this.lessonId,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      id: json['id'],
      question: json['question'],
      options: List<String>.from(json['options']),
      correctAnswerIndex: json['correctAnswerIndex'],
      lessonId: json['lessonId'],
    );
  }
}

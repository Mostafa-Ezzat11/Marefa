
import 'course_lesson_model.dart';

class CourseSectionModel {
  final String id;
  final String title;
  final String description;
  final int orderIndex;
  final List<CourseLessonModel> lessons;

  const CourseSectionModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.orderIndex,
    this.lessons = const [],
  });

  int get lessonsCount => lessons.length;

  // Convert Section Object to Firestore Map
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'orderIndex': orderIndex,
    };
  }

  // Convert Firestore Map to Section Object
  factory CourseSectionModel.fromMap(
    String id,
    Map<String, dynamic> map, {
    List<CourseLessonModel> lessons = const [],
  }) {
    return CourseSectionModel(
      id: id,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      orderIndex: (map['orderIndex'] as num).toInt(),
      lessons: lessons,
    );
  }
}

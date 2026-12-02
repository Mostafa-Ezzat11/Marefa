
import 'course_enums.dart';

class CourseLessonModel {
  final String id;
  final String title;
  final String description;
  final LessonContentType contentType;
  final String contentUrl;
  final String? fileName;
  final int orderIndex;

  const CourseLessonModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.contentType,
    required this.contentUrl,
    this.fileName,
    required this.orderIndex,
  });

  // Convert Lesson Object to Firestore Map
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'contentType': contentType.name,
      'contentUrl': contentUrl,
      'fileName': fileName,
      'orderIndex': orderIndex,
    };
  }

  // Convert Firestore Map to Lesson Object
  factory CourseLessonModel.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    return CourseLessonModel(
      id: id,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      contentType: LessonContentType.values.byName(
        map['contentType'] as String,
      ),
      contentUrl: map['contentUrl'] as String,
      fileName: map['fileName'] as String?,
      orderIndex: (map['orderIndex'] as num).toInt(),
    );
  }
}


import 'package:cloud_firestore/cloud_firestore.dart';

import 'course_enums.dart';
import 'course_section_model.dart';

class InstructorCourseModel {
  final String id;
  final String title;
  final String category;
  final CourseLevel level;
  final String description;
  final List<CourseSectionModel> sections;

  final bool isFree;
  final double price;

  final int studentsCount;
  final CourseStatus status;

  // Future use: Course thumbnail.
  final String? thumbnailUrl;

  final String? instructorId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const InstructorCourseModel({
    required this.id,
    required this.title,
    required this.category,
    required this.level,
    required this.description,
    this.sections = const [],
    required this.isFree,
    this.price = 0,
    this.studentsCount = 0,
    required this.status,
    this.thumbnailUrl,
    this.instructorId,
    this.createdAt,
    this.updatedAt,
  });

  // Number of sections inside the course.
  int get sectionsCount => sections.length;

  // Total number of lessons in all sections.
  int get lessonsCount {
    return sections.fold(
      0,
      (total, section) => total + section.lessonsCount,
    );
  }

  // Display course price.
  String get displayPrice {
    if (isFree) return 'Free';

    return '\$${price.toStringAsFixed(2)}';
  }

  // Convert Course Object to Firestore Map.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'category': category,
      'level': level.name,
      'description': description,
      'isFree': isFree,
      'price': price,
      'studentsCount': studentsCount,
      'status': status.name,

      // Future use: Course thumbnail.
      'thumbnailUrl': thumbnailUrl,

      'instructorId': instructorId,

      'createdAt':
          createdAt != null
              ? Timestamp.fromDate(createdAt!)
              : FieldValue.serverTimestamp(),

      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  // Convert Firestore Map to Course Object.
  factory InstructorCourseModel.fromMap(
    String id,
    Map<String, dynamic> map, {
    List<CourseSectionModel> sections = const [],
  }) {
    return InstructorCourseModel(
      id: id,
      title: map['title'] as String,
      category: map['category'] as String,

      level: CourseLevel.values.byName(
        map['level'] as String,
      ),

      description: map['description'] as String,

      sections: sections,

      isFree: map['isFree'] as bool,

      price: (map['price'] as num?)?.toDouble() ?? 0,

      studentsCount:
          (map['studentsCount'] as num?)?.toInt() ?? 0,

      status: CourseStatus.values.byName(
        map['status'] as String,
      ),

      // Future use: Course thumbnail.
      thumbnailUrl: map['thumbnailUrl'] as String?,

      instructorId: map['instructorId'] as String?,

      createdAt:
          (map['createdAt'] as Timestamp?)?.toDate(),

      updatedAt:
          (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}


import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:marefa/student/models/lesson_model.dart';
import 'package:marefa/student/models/course_file_model.dart';

class Course {
  const Course({
    this.id = '',
    required this.title,
    required this.price,
    this.categoryId,
    this.completed = false,
    this.isFavorite = false,
    this.image,
    this.tag,
    this.rating,
    this.reviewCount,
    this.level,
    this.durationHours,
    this.instructorName,
    this.instructorTitle,
    this.instructorImage,
    this.description,
    this.sectionCount,
    this.lessons = const [],
    this.files = const [],
  });

  final String id;
  final String title;
  final double price;
  final String? categoryId;

  final bool completed;
  final bool isFavorite;

  final String? image;
  final String? tag;

  final double? rating;
  final int? reviewCount;

  final String? level;
  final int? durationHours;
  final String? instructorName;
  final String? instructorTitle;
  final String? instructorImage;
  final String? description;
  final int? sectionCount;

  final List<LessonModel> lessons;
  final List<CourseFileModel> files;

  String get formattedPrice => '\$${price.toStringAsFixed(2)}';

  String get priceLabel => price == 0 ? 'Free' : 'Paid';

  String? get durationLabel =>
      durationHours == null ? null : '$durationHours hours';

  factory Course.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};

    final isFree = data['isFree'] as bool? ?? false;

    return Course(
      id: doc.id,

      title: data['title'] as String? ?? '',

      price: isFree
          ? 0.0
          : (data['price'] as num?)?.toDouble() ?? 0.0,

      categoryId: (data['category'] as String?)
          ?.trim()
          .toLowerCase(),

      image: data['thumbnailUrl'] as String?,

      description: data['description'] as String?,

      level: data['level'] as String?,

      sectionCount: (data['sectionCount'] as num?)?.toInt(),

      // These fields are not currently stored in the instructor model.
      rating: null,
      reviewCount: null,
      durationHours: null,
      instructorName: null,
      instructorTitle: null,
      instructorImage: null,
    );
  }
}

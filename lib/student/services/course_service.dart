
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:marefa/student/models/course.dart';
import 'package:marefa/student/models/course_file_model.dart';
import 'package:marefa/student/models/lesson_model.dart';

class CourseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Fetch published courses only.
  Future<List<Course>> fetchCourses() async {
    try {
      final snapshot = await _firestore
          .collection('instructor_courses')
          .where('status', isEqualTo: 'published')
          .get();

      return snapshot.docs
          .map((doc) => Course.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch courses: $e');
    }
  }

  // Fetch sections, lessons and files for a specific course.
  Future<({List<LessonModel> lessons, List<CourseFileModel> files})>
      fetchCourseContent(String courseId) async {
    try {
      final sectionsSnapshot = await _firestore
          .collection('instructor_courses')
          .doc(courseId)
          .collection('sections')
          .orderBy('orderIndex')
          .get();

      final lessons = <LessonModel>[];
      final files = <CourseFileModel>[];

      for (final sectionDoc in sectionsSnapshot.docs) {
        final sectionData = sectionDoc.data();
        final sectionTitle = sectionData['title'] as String? ?? '';

        final lessonsSnapshot = await sectionDoc.reference
            .collection('lessons')
            .orderBy('orderIndex')
            .get();

        for (final lessonDoc in lessonsSnapshot.docs) {
          final data = lessonDoc.data();

          final title = data['title'] as String? ?? '';
          final contentType = data['contentType'] as String? ?? '';
          final contentUrl = data['contentUrl'] as String? ?? '';
          final fileName = data['fileName'] as String?;

          final orderIndex =
              (data['orderIndex'] as num?)?.toInt() ?? 0;

          // Video lessons.
          if (contentType == 'video') {
            lessons.add(
              LessonModel(
                id: orderIndex,
                title: title,
                duration: '',
                videoUrl: contentUrl,
                section: sectionTitle,
              ),
            );
          }

          // Document lessons.
          else if (contentType == 'document') {
            final documentName =
                (fileName == null || fileName.isEmpty)
                    ? title
                    : fileName;

            files.add(
              CourseFileModel(
                name: documentName,
                type: _getFileType(documentName, contentUrl),
                sizeInKb: 0,
                section: sectionTitle,
                downloadUrl: contentUrl,
              ),
            );
          }
        }
      }

      return (
        lessons: lessons,
        files: files,
      );
    } catch (e) {
      throw Exception('Failed to fetch course content: $e');
    }
  }

  // Determine document type from its filename or URL.
  CourseFileType _getFileType(String? fileName, String contentUrl) {
    final name = fileName?.toLowerCase() ?? '';
    final path = Uri.tryParse(contentUrl)?.path.toLowerCase() ?? '';

    final extension = name.contains('.')
        ? name.split('.').last
        : path.split('.').last;

    switch (extension) {
      case 'zip':
        return CourseFileType.zip;

      case 'doc':
      case 'docx':
        return CourseFileType.doc;

      case 'pdf':
      default:
        return CourseFileType.pdf;
    }
  }

  // Fetch wishlist courses by IDs.
  // Return published courses only.
  Future<List<Course>> fetchCoursesByIds(List<String> ids) async {
    try {
      final courses = await Future.wait(
        ids.map((id) async {
          final doc = await _firestore
              .collection('instructor_courses')
              .doc(id)
              .get();

          if (!doc.exists ||
              doc.data()?['status'] != 'published') {
            return null;
          }

          return Course.fromFirestore(doc);
        }),
      );

      return courses.whereType<Course>().toList();
    } catch (e) {
      throw Exception('Failed to fetch wishlist courses: $e');
    }
  }
}

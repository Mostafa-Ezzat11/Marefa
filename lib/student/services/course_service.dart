import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:marefa/student/models/course.dart';
import 'package:marefa/student/models/course_file_model.dart';
import 'package:marefa/student/models/lesson_model.dart';

class CourseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<Course>> fetchCourses() async {
    try {
      final snapshot = await _firestore
          .collection('courses')
          .where('isPublished', isEqualTo: true)
          .get();

      return snapshot.docs.map((doc) => Course.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to fetch courses: $e');
    }
  }

  // Fetch lessons and files for a specific course.
  Future<({List<LessonModel> lessons, List<CourseFileModel> files})>
  fetchCourseContent(String courseId) async {
    try {
      // Fetch lessons from the course subcollection.
      final lessonsSnapshot = await _firestore
          .collection('courses')
          .doc(courseId)
          .collection('lessons')
          .get();

      final lessons = lessonsSnapshot.docs.map((doc) {
        final data = doc.data();

        return LessonModel(
          id: (data['id'] as num?)?.toInt() ?? int.tryParse(doc.id) ?? 0,
          title: data['title'] ?? '',
          duration: data['duration'] ?? '',
        );
      }).toList();

      // Fetch files from the course_files collection.
      final filesSnapshot = await _firestore
          .collection('course_files')
          .where('courseId', isEqualTo: courseId)
          .get();

      final files = filesSnapshot.docs.map((doc) {
        final data = doc.data();

        return CourseFileModel(
          name: data['name'] ?? '',
          type: _getFileType(data['type']),
          sizeInKb: (data['sizeInKb'] as num?)?.toInt() ?? 0,
          section: data['section'],
        );
      }).toList();

      return (lessons: lessons, files: files);
    } catch (e) {
      throw Exception('Failed to fetch course content: $e');
    }
  }

  CourseFileType _getFileType(String? type) {
    switch (type?.toLowerCase()) {
      case 'pdf':
        return CourseFileType.pdf;
      case 'zip':
        return CourseFileType.zip;
      case 'doc':
      case 'docx':
        return CourseFileType.doc;
      default:
        return CourseFileType.pdf;
    }
  }

  Future<List<Course>> fetchCoursesByIds(List<String> ids) async {
    try {
      final courses = await Future.wait(
        ids.map((id) async {
          final doc = await _firestore.collection('courses').doc(id).get();

          if (!doc.exists || doc.data()?['isPublished'] != true) {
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

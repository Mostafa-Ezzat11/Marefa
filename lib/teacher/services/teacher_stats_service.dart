import 'package:cloud_firestore/cloud_firestore.dart';

class TeacherStatsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  get _coursesCollection =>
      _firestore.collection('instructor_courses');

  Future getTeacherStats(String instructorId) async {
    final coursesSnapshot = await _coursesCollection
        .where('instructorId', isEqualTo: instructorId)
        .get();

    final totalCourses = coursesSnapshot.docs.length;

    int publishedCourses = 0;
    int totalStudents = 0;
    int totalLessons = 0;
    double totalEarnings = 0.0;

    for (final courseDoc in coursesSnapshot.docs) {
      final courseData = courseDoc.data();

      if (courseData['status'] == 'published') {
        publishedCourses++;
      }

      final studentsCount =
          (courseData['studentsCount'] as num?)?.toInt() ?? 0;
      totalStudents += studentsCount;

      final isFree = (courseData['isFree'] as bool?) ?? false;
      final price = (courseData['price'] as num?)?.toDouble() ?? 0.0;

      if (!isFree && price > 0) {
        totalEarnings += studentsCount * price;
      }

      final sectionsSnapshot = await courseDoc.reference
          .collection('sections')
          .get();

      for (final sectionDoc in sectionsSnapshot.docs) {
        final lessonsSnapshot = await sectionDoc.reference
            .collection('lessons')
            .get();

        totalLessons += lessonsSnapshot.docs.length as int;
        ;
      }
    }

    return {
      'totalStudents': totalStudents,
      'totalCourses': totalCourses,
      'publishedCourses': publishedCourses,
      'totalLessons': totalLessons,
      'totalEarnings': totalEarnings,
    };
  }

  Stream<QuerySnapshot> watchTeacherCourses(String instructorId) {
    return _coursesCollection
        .where('instructorId', isEqualTo: instructorId)
        .snapshots();
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:marefa/student/models/course.dart';
import 'package:marefa/student/models/my_course.dart';

class MyCoursesService {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>>? get _ref {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    return _db
        .collection('users')
        .doc(user.uid)
        .collection('myCourses');
  }

  Stream<List<MyCourse>> watchMyCourses() {
    final ref = _ref;
    if (ref == null) return Stream.value([]);
    return ref.snapshots().map(
      (snap) => snap.docs
          .map((d) => MyCourse.fromMap(d.id, d.data()))
          .toList(),
    );
  }

  Stream<bool> watchIsEnrolled(String courseId) {
    final ref = _ref;
    if (ref == null) return Stream.value(false);
    return ref.doc(courseId).snapshots().map((doc) => doc.exists);
  }

  /// بيسجّل الكورس. لو متسجّل قبل كده مش بيمسح التقدم.
  /// بيسجّل الكورس. لو متسجّل قبل كده مش بيمسح التقدم.
  Future<void> enroll(Course course) async {
    final doc = _ref?.doc(course.id);
    if (doc == null) return;
    if ((await doc.get()).exists) return;

    final batch = _db.batch();

    // 1. تسجيل الكورس في قائمة كورسات الطالب
    batch.set(doc, {
      'title': course.title,
      'price': course.price,
      'completed': false,
      'progress': 0.0,
      'completedLessons': <int>[],
      'enrolledAt': FieldValue.serverTimestamp(),
    });

    // 2. زيادة عدد الطلاب في الكورس عند المعلم
    final instructorCourseRef = _db
        .collection('instructor_courses')
        .doc(course.id);
    batch.update(instructorCourseRef, {
      'studentsCount': FieldValue.increment(1),
    });

    await batch.commit();
  }

  /// بتسجّل إن الدرس اتفتح/خلص، وتحسب الـ progress.
  Future<void> markLessonCompleted({
    required String courseId,
    required int lessonId,
    required int totalLessons,
  }) async {
    final doc = _ref?.doc(courseId);
    if (doc == null || totalLessons == 0) return;

    await doc.set({
      'completedLessons': FieldValue.arrayUnion([lessonId]),
    }, SetOptions(merge: true));

    final data = (await doc.get()).data() ?? {};
    final done = (data['completedLessons'] as List?)?.length ?? 0;
    final progress = (done / totalLessons).clamp(0.0, 1.0);

    await doc.update({
      'progress': progress,
      'completed': progress >= 1.0,
    });
  }
}

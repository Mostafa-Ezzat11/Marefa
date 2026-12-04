import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:marefa/student/models/course.dart';
import 'package:marefa/student/models/my_course.dart';

class MyCoursesService {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>>? get _ref {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    return _db.collection('users').doc(user.uid).collection('myCourses');
  }

  Stream<List<MyCourse>> watchMyCourses() {
    final ref = _ref;
    if (ref == null) return Stream.value([]);
    return ref.snapshots().map(
          (snap) =>
              snap.docs.map((d) => MyCourse.fromMap(d.id, d.data())).toList(),
        );
  }

  Stream<bool> watchIsEnrolled(String courseId) {
    final ref = _ref;
    if (ref == null) return Stream.value(false);
    return ref.doc(courseId).snapshots().map((doc) => doc.exists);
  }

  /// بيسجّل الكورس. لو متسجّل قبل كده مش بيمسح التقدم.
  Future<void> enroll(Course course) async {
    final doc = _ref?.doc(course.id);
    if (doc == null) return;
    if ((await doc.get()).exists) return;

    await doc.set({
      'title': course.title,
      'price': course.price,
      'completed': false,
      'progress': 0.0,
      'enrolledAt': FieldValue.serverTimestamp(),
    });
  }
}
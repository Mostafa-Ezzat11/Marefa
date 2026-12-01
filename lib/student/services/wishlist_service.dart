import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/wish_list_course.dart';

class WishlistService {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>>? get _ref {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    return _db.collection('users').doc(user.uid).collection('wishlist');
  }

  Stream<List<WishListCourse>> watchWishlist() {
    final ref = _ref;
    if (ref == null) return Stream.value([]);
    return ref.snapshots().map(
          (snap) => snap.docs
              .map((d) => WishListCourse.fromMap(d.id, d.data()))
              .toList(),
        );
  }

  /// هل الكورس ده محفوظ في الـ Wishlist؟ (عشان القلب يتملي)
  Stream<bool> watchIsInWishlist(String courseId) {
    final ref = _ref;
    if (ref == null) return Stream.value(false);
    return ref.doc(courseId).snapshots().map((doc) => doc.exists);
  }

  /// لو موجود يتشال، لو مش موجود يتضاف
  Future<void> toggle(WishListCourse course) async {
    final ref = _ref;
    if (ref == null) return;

    final doc = ref.doc(course.id);
    final snapshot = await doc.get();

    if (snapshot.exists) {
      await doc.delete();
    } else {
      await doc.set({
        'courseName': course.courseName,
        'price': course.price,
      });
    }
  }

  Future<void> remove(String courseId) async {
    await _ref?.doc(courseId).delete();
  }
}
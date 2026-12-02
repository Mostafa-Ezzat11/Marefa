// import 'package:flutter/material.dart';
// import 'package:marefa/constants.dart';
// import 'package:marefa/student/models/wish_list_course.dart';
// import 'package:marefa/student/services/wishlist_service.dart';
// import 'package:marefa/student/widgets/wish_list_course_card.dart';
//
// class WishListView extends StatelessWidget {
//   const WishListView({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final service = WishlistService();
//     final colors = [
//       AppColors.primaryDarkColor,
//       AppColors.primaryColor,
//       AppColors.orangeColor,
//     ];
//
//     return SafeArea(
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const SizedBox(height: 8),
//             const Text(
//               'My Wishlist',
//               style: TextStyle(
//                 fontSize: 20,
//                 color: AppColors.largeTextColor,
//                 fontWeight: FontWeight.w800,
//               ),
//             ),
//             const SizedBox(height: 14),
//             Expanded(
//               child: StreamBuilder<List<WishListCourse>>(
//                 stream: service.watchWishlist(),
//                 builder: (context, snapshot) {
//                   if (snapshot.hasError) {
//                     return Center(child: Text('Error: ${snapshot.error}'));
//                   }
//                   if (snapshot.connectionState == ConnectionState.waiting) {
//                     return const Center(child: CircularProgressIndicator());
//                   }
//
//                   final courses = snapshot.data ?? [];
//                   if (courses.isEmpty) {
//                     return const Center(
//                       child: Text('Tap the heart on a course to save it here'),
//                     );
//                   }
//
//                   return ListView.separated(
//                     itemCount: courses.length,
//                     separatorBuilder: (_, _) => const SizedBox(height: 5),
//                     itemBuilder: (context, i) {
//                       final c = courses[i];
//                       return GestureDetector(
//                         onLongPress: () => service.remove(c.id),
//                         child: WishListCourseCard(
//                           courseName: c.courseName,
//                           price: c.price.toDouble(),
//                           imageColor: colors[i % colors.length],
//                         ),
//                       );
//                     },
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:marefa/constants.dart';
import 'package:marefa/student/models/wish_list_course.dart';
import 'package:marefa/student/services/course_service.dart';
import 'package:marefa/student/services/wishlist_service.dart';
import 'package:marefa/student/widgets/course_card.dart';

class WishListView extends StatelessWidget {
  const WishListView({super.key});

  @override
  Widget build(BuildContext context) {
    final wishlistService = WishlistService();
    final courseService = CourseService();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 18),

            const Text(
              'My Wishlist',
              style: TextStyle(
                fontSize: 20,
                color: AppColors.largeTextColor,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 14),

            Expanded(
              child: StreamBuilder<List<WishListCourse>>(
                stream: wishlistService.watchWishlist(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final wishlist = snapshot.data ?? [];

                  if (wishlist.isEmpty) {
                    return const Center(
                      child: Text('Tap the heart on a course to save it here'),
                    );
                  }

                  final courseIds = wishlist.map((e) => e.id).toList();

                  return FutureBuilder(
                    future: courseService.fetchCoursesByIds(courseIds),
                    builder: (context, courseSnapshot) {
                      if (courseSnapshot.hasError) {
                        return Center(
                          child: Text('Error: ${courseSnapshot.error}'),
                        );
                      }

                      if (courseSnapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final courses = courseSnapshot.data ?? [];

                      if (courses.isEmpty) {
                        return const Center(
                          child: Text('No available courses in your wishlist'),
                        );
                      }

                      return ListView.separated(
                        itemCount: courses.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 5),
                        itemBuilder: (context, index) {
                          return CourseCard(course: courses[index]);
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}


import 'package:flutter/material.dart';
import 'package:marefa/constants.dart';
import 'package:marefa/student/models/course.dart';
import 'package:marefa/student/views/course_details_view.dart';

class CourseCard extends StatelessWidget {
  const CourseCard({
    super.key,
    required this.course,
    this.onTap,
  });

  final Course course;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ??
          () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    CourseDetailsView(course: course),
              ),
            );
          },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.backgroundColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.primaryColor.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          children: [
            _CourseThumbnail(imageUrl: course.image),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    course.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.largeTextColor,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Row(
                    children: [
                      const Spacer(),

                      Text(
                        course.formattedPrice,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.largeTextColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Displays the course image from its Firestore URL.
class _CourseThumbnail extends StatelessWidget {
  const _CourseThumbnail({
    this.imageUrl,
  });

  final String? imageUrl;

  static const double _size = 68;

  @override
  Widget build(BuildContext context) {
    const placeholder = ColoredBox(
      color: AppColors.primaryDarkColor,
      child: Center(
        child: Icon(
          Icons.code_rounded,
          color: Colors.white54,
          size: 28,
        ),
      ),
    );

    final url = imageUrl?.trim() ?? '';

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: _size,
        height: _size,
        child: url.isEmpty
            ? placeholder
            : Image.network(
                url,
                width: _size,
                height: _size,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return placeholder;
                },
              ),
      ),
    );
  }
}

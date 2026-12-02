
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import 'package:marefa/constants.dart';

import '../models/instructor_course_model.dart';
import '../models/course_enums.dart';
import '../providers/course_creation_provider.dart';
import '../services/course_firestore_service.dart';

import 'course_status_chip.dart';
import '../views/instructor_course_details_view.dart';
import '../views/add_course_basic_info_view.dart';

class InstructorCourseCard extends StatefulWidget {
  final InstructorCourseModel course;

  const InstructorCourseCard({
    super.key,
    required this.course,
  });

  @override
  State<InstructorCourseCard> createState() =>
      _InstructorCourseCardState();
}

class _InstructorCourseCardState
    extends State<InstructorCourseCard> {

  late Future<int> lessonsCountFuture;

  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    lessonsCountFuture = _getLessonsCount();
  }

  // Get total lessons count from Firestore
  Future<int> _getLessonsCount() async {
    final sectionsSnapshot = await FirebaseFirestore.instance
        .collection('instructor_courses')
        .doc(widget.course.id)
        .collection('sections')
        .get();

    // Get lessons count for every section
    final lessonsCounts = await Future.wait(
      sectionsSnapshot.docs.map((sectionDoc) async {
        final lessonsSnapshot = await sectionDoc.reference
            .collection('lessons')
            .get();

        return lessonsSnapshot.docs.length;
      }),
    );

    // Calculate total lessons
    return lessonsCounts.fold<int>(
      0,
      (total, count) => total + count,
    );
  }

  // Open edit course flow
  Future<void> _editCourse() async {
    if (_isEditing) return;

    setState(() {
      _isEditing = true;
    });

    try {
      // Create CourseFirestoreService instance.
      final courseService = CourseFirestoreService();

      // Get the complete course with sections and lessons.
      final fullCourse = await courseService.getCourseById(
        widget.course.id,
      );

      if (!mounted) return;

      if (fullCourse == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Course not found.'),
          ),
        );
        return;
      }

      // Initialize provider in edit mode.
      final courseProvider = CourseCreationProvider();
      courseProvider.initializeForEdit(fullCourse);

      // Open the course creation flow in edit mode.
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) {
            return ChangeNotifierProvider.value(
              value: courseProvider,
              child: AddCourseBasicInfoview(
                initialCourse: fullCourse,
              ),
            );
          },
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load course: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isEditing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(19),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) {
              return InstructorCourseDetailsview(
                course: widget.course,
              );
            },
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFEFA),
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: AppColors.borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CourseStatusChip(status: widget.course.status),
                const Spacer(),
              ],
            ),

            const SizedBox(height: 5),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildThumbnail(),

                const SizedBox(width: 10),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.course.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF30473A),
                        ),
                      ),

                      const SizedBox(height: 5),

                      FutureBuilder<int>(
                        future: lessonsCountFuture,
                        builder: (context, snapshot) {
                          final lessonsText =
                              snapshot.connectionState ==
                                      ConnectionState.waiting
                                  ? '...'
                                  : snapshot.hasError
                                      ? '—'
                                      : (snapshot.data ?? 0).toString();

                          return Text(
                            '$lessonsText lessons · '
                            '${widget.course.studentsCount} students · '
                            '${widget.course.displayPrice}',
                            maxLines: 2,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF85877D),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 9),

            Row(
              children: [
                Expanded(
                  child: Text(
                    _getFooterText(),
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF85877D),
                    ),
                  ),
                ),

                // Hide the action button when course is in review.
                if (widget.course.status != CourseStatus.inReview) ...[
                  const SizedBox(width: 4),

                  TextButton.icon(
                    onPressed: _isEditing ? null : _editCourse,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primaryDarkColor,
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                    icon: Icon(
                      _isEditing
                          ? Icons.hourglass_top
                          : Icons.edit_outlined,
                      size: 12,
                    ),
                    label: Text(
                      _isEditing
                          ? 'Loading...'
                          : widget.course.status == CourseStatus.published
                              ? 'Edit course'
                              : 'Continue editing',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Course thumbnail
  Widget _buildThumbnail() {
    if (widget.course.thumbnailUrl != null &&
        widget.course.thumbnailUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Image.network(
          widget.course.thumbnailUrl!,
          width: 66,
          height: 66,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _placeholderThumbnail();
          },
        ),
      );
    }

    return _placeholderThumbnail();
  }

  // Placeholder thumbnail
  Widget _placeholderThumbnail() {
    return Container(
      width: 66,
      height: 66,
      decoration: BoxDecoration(
        color: const Color(0xFFE4EBDD),
        borderRadius: BorderRadius.circular(11),
      ),
      child: const Icon(
        Icons.menu_book_rounded,
        color: AppColors.primaryColor,
        size: 30,
      ),
    );
  }

  // Footer text based on course status
  String _getFooterText() {
    if (widget.course.status == CourseStatus.published) {
      return 'Updated recently';
    }

    if (widget.course.status == CourseStatus.draft) {
      return 'Saved recently';
    }

    return 'Submitted for review';
  }
}

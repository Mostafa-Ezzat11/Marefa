import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import 'package:marefa/constants.dart';
import 'package:marefa/teacher/widgets/course_action_button.dart';

import '../models/instructor_course_model.dart';
import '../models/course_enums.dart';
import '../services/course_firestore_service.dart';
import '../providers/course_creation_provider.dart';
import '../widgets/course_status_chip.dart';

import 'course_video_view.dart';
import 'add_course_basic_info_view.dart';

class InstructorCourseDetailsview extends StatefulWidget {
  final InstructorCourseModel course;

  const InstructorCourseDetailsview({
    super.key,
    required this.course,
  });

  @override
  State<InstructorCourseDetailsview> createState() =>
      InstructorCourseDetailsviewState();
}

class InstructorCourseDetailsviewState
    extends State<InstructorCourseDetailsview> {
  late Future<List<_CourseSectionData>> sectionsFuture;

  late CourseStatus _currentStatus;

  bool _isEditing = false;
  bool _isMovingToDraft = false;

  final CourseFirestoreService _courseService =
      CourseFirestoreService();

  @override
  void initState() {
    super.initState();

    _currentStatus = widget.course.status;
    sectionsFuture = _getCourseSections();
  }

  // Get sections and lessons from Firestore
  Future<List<_CourseSectionData>> _getCourseSections() async {
    final courseRef = FirebaseFirestore.instance
        .collection('instructor_courses')
        .doc(widget.course.id);

    final sectionsSnapshot = await courseRef
        .collection('sections')
        .orderBy('orderIndex')
        .get();

    List<_CourseSectionData> sections = [];

    for (var sectionDoc in sectionsSnapshot.docs) {
      final lessonsSnapshot = await sectionDoc.reference
          .collection('lessons')
          .orderBy('orderIndex')
          .get();

      List<_CourseLessonData> lessons = [];

      for (var lessonDoc in lessonsSnapshot.docs) {
        final data = lessonDoc.data();

        lessons.add(
          _CourseLessonData(
            title: data['title'] ?? '',
            contentType: data['contentType'] ?? '',
            videoUrl: data['contentUrl'] ?? '',
          ),
        );
      }

      final sectionData = sectionDoc.data();

      sections.add(
        _CourseSectionData(
          title: sectionData['title'] ?? '',
          lessons: lessons,
        ),
      );
    }

    return sections;
  }

  // Open lesson video
  void _openLessonVideo(_CourseLessonData lesson) {
    if (lesson.contentType != LessonContentType.video.name) {
      return;
    }

    if (lesson.videoUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Video link is not available')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CourseVideoView(
          videoUrl: lesson.videoUrl,
          title: lesson.title,
        ),
      ),
    );
  }

  // Open edit course flow
  Future<void> _editCourse() async {
    if (_isEditing) return;

    setState(() {
      _isEditing = true;
    });

    try {
      // Get the complete course with sections and lessons.
      final fullCourse = await _courseService.getCourseById(
        widget.course.id,
      );

      if (!mounted) return;

      if (fullCourse == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Course not found.')),
        );
        return;
      }

      // Initialize provider in edit mode with the existing course.
      final courseProvider = CourseCreationProvider();
      courseProvider.initializeForEdit(fullCourse);

      // Open the same course creation flow in edit mode.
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
        SnackBar(content: Text('Failed to load course: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isEditing = false;
        });
      }
    }
  }

  // Move published course to draft
  Future<void> _moveToDraft() async {
    if (_currentStatus != CourseStatus.published ||
        _isMovingToDraft) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Move to Draft?'),
          content: const Text(
            'This course will no longer be available to students. '
            'You can edit it and submit it for review later.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primaryDarkColor,
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Move to Draft',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isMovingToDraft = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('instructor_courses')
          .doc(widget.course.id)
          .update({
            'status': CourseStatus.draft.name,
            'updatedAt': FieldValue.serverTimestamp(),
          });

      if (!mounted) return;

      setState(() {
        _currentStatus = CourseStatus.draft;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Course moved to Draft successfully.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to move course to Draft: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isMovingToDraft = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),

              _buildCourseImage(),

              Padding(
                padding: const EdgeInsets.all(20),
                child: FutureBuilder<List<_CourseSectionData>>(
                  future: sectionsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(40),
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return const Center(
                        child: Text('Failed to load course content.'),
                      );
                    }

                    final sections = snapshot.data ?? [];

                    final lessonsCount = sections.fold<int>(
                      0,
                      (total, section) =>
                          total + section.lessons.length,
                    );

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildCourseInfo(lessonsCount),

                        const SizedBox(height: 22),

                        _buildStatistics(sections),

                        const SizedBox(height: 24),

                        _buildDescription(),

                        const SizedBox(height: 24),

                        _buildCourseContent(sections),

                        const SizedBox(height: 25),

                        _buildButtons(context),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Header
  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            icon: const Icon(Icons.arrow_back_ios_new),
            color: AppColors.primaryDarkColor,
          ),

          Expanded(
            child: Text(
              "Course Details",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: AppColors.largeTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Course image
  Widget _buildCourseImage() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      width: double.infinity,
      height: 175,
      decoration: BoxDecoration(
        color: const Color(0xFFDCE8E0),
        borderRadius: BorderRadius.circular(16),
      ),
      child:
          widget.course.thumbnailUrl != null &&
              widget.course.thumbnailUrl!.isNotEmpty
          ? ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                widget.course.thumbnailUrl!,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _buildImagePlaceholder();
                },
              ),
            )
          : _buildImagePlaceholder(),
    );
  }

  Widget _buildImagePlaceholder() {
    return const Center(
      child: Icon(
        Icons.menu_book_rounded,
        size: 65,
        color: AppColors.primaryColor,
      ),
    );
  }

  // Course information
  Widget _buildCourseInfo(int lessonsCount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.course.title,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: AppColors.largeTextColor,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          '${widget.course.category}  •  '
          '${_getLevelName()}  •  '
          '$lessonsCount lessons',
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF85877D),
          ),
        ),

        const SizedBox(height: 12),

        CourseStatusChip(status: _currentStatus),
      ],
    );
  }

  String _getLevelName() {
    if (widget.course.level == CourseLevel.beginner) {
      return 'Beginner';
    } else if (widget.course.level == CourseLevel.intermediate) {
      return 'Intermediate';
    } else {
      return 'Advanced';
    }
  }

  // Statistics
  Widget _buildStatistics(List<_CourseSectionData> sections) {
    int lessonsCount = 0;

    for (var section in sections) {
      lessonsCount += section.lessons.length;
    }

    return Row(
      children: [
        Expanded(
          child: _buildStatisticCard(
            icon: Icons.people_outline,
            value: widget.course.studentsCount.toString(),
            title: 'Students',
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: _buildStatisticCard(
            icon: Icons.play_lesson_outlined,
            value: lessonsCount.toString(),
            title: 'Lessons',
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: _buildStatisticCard(
            icon: Icons.folder_outlined,
            value: sections.length.toString(),
            title: 'Sections',
          ),
        ),
      ],
    );
  }

  Widget _buildStatisticCard({
    required IconData icon,
    required String value,
    required String title,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 17,
        horizontal: 5,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFEFA),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: AppColors.primaryColor),

          const SizedBox(height: 8),

          Text(
            value,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryDarkColor,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF85877D),
            ),
          ),
        ],
      ),
    );
  }

  // Course description
  Widget _buildDescription() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Course Description',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.largeTextColor,
          ),
        ),

        const SizedBox(height: 10),

        Text(
          widget.course.description.isEmpty
              ? 'No description added yet.'
              : widget.course.description,
          style: const TextStyle(
            fontSize: 13,
            height: 1.7,
            color: Color(0xFF62675F),
          ),
        ),

        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFEFA),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderColor),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.payments_outlined,
                color: AppColors.primaryColor,
                size: 24,
              ),

              const SizedBox(width: 12),

              const Expanded(
                child: Text(
                  'Course Price',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.largeTextColor,
                  ),
                ),
              ),

              Text(
                widget.course.displayPrice,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDarkColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Sections and lessons
  Widget _buildCourseContent(List<_CourseSectionData> sections) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Course Content',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.largeTextColor,
          ),
        ),

        const SizedBox(height: 12),

        if (sections.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFEFA),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderColor),
            ),
            child: const Text(
              'No sections or lessons added yet.',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF85877D),
              ),
            ),
          )
        else
          for (var section in sections)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFEFA),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    section.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryDarkColor,
                    ),
                  ),

                  const SizedBox(height: 10),

                  if (section.lessons.isEmpty)
                    const Text(
                      'No lessons in this section.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF85877D),
                      ),
                    ),

                  for (var lesson in section.lessons)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        onTap: () => _openLessonVideo(lesson),
                        child: Row(
                          children: [
                            Icon(
                              lesson.contentType ==
                                      LessonContentType.video.name
                                  ? Icons.play_circle_outline
                                  : Icons.description_outlined,
                              color: AppColors.primaryColor,
                              size: 20,
                            ),

                            const SizedBox(width: 10),

                            Expanded(
                              child: Text(
                                lesson.title,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.largeTextColor,
                                ),
                              ),
                            ),

                            Text(
                              lesson.contentType ==
                                      LessonContentType.video.name
                                  ? 'Video'
                                  : 'Document',
                              style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFF85877D),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
      ],
    );
  }

  // Action buttons
  Widget _buildButtons(BuildContext context) {
    if (_currentStatus == CourseStatus.inReview) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        CourseActionButton(
          text: _isEditing ? 'Loading Course...' : 'Edit Course',
          icon: _isEditing
              ? Icons.hourglass_top
              : Icons.edit_outlined,
          onPressed: _isEditing || _isMovingToDraft
              ? () {}
              : _editCourse,
        ),

        if (_currentStatus == CourseStatus.published) ...[
          const SizedBox(height: 12),

          CourseActionButton(
            text: _isMovingToDraft
                ? 'Moving to Draft...'
                : 'Move to Draft',
            icon: Icons.archive_outlined,
            onPressed: _isMovingToDraft || _isEditing
                ? () {}
                : _moveToDraft,
          ),
        ],
      ],
    );
  }
}

// Local data classes for displaying sections and lessons

class _CourseSectionData {
  final String title;
  final List<_CourseLessonData> lessons;

  _CourseSectionData({required this.title, required this.lessons});
}

class _CourseLessonData {
  final String title;
  final String contentType;
  final String videoUrl;

  _CourseLessonData({
    required this.title,
    required this.contentType,
    required this.videoUrl,
  });
}

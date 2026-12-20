import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import 'package:marefa/constants.dart';
import 'package:marefa/student/models/course_file_model.dart';
import 'package:marefa/student/models/lesson_model.dart';
import 'package:marefa/student/services/course_service.dart';
import 'package:marefa/student/services/course_view_service.dart';
import 'package:marefa/student/widgets/lesson_card.dart';

class CourseVideosView extends StatefulWidget {
  const CourseVideosView({
    super.key,
    required this.courseId,
    required this.courseTitle,
  });

  final String courseId;
  final String courseTitle;

  @override
  State<CourseVideosView> createState() => _CourseVideosViewState();
}

class _CourseVideosViewState extends State<CourseVideosView> {
  final CourseService _courseService = CourseService();
  final MyCoursesService _myCoursesService = MyCoursesService();
  late final YoutubePlayerController _controller;

  late Future<
    ({List<LessonModel> lessons, List<CourseFileModel> files})
  >
  _contentFuture;

  int _selectedIndex = 0;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      params: const YoutubePlayerParams(showFullscreenButton: true),
    );
    _contentFuture = _courseService.fetchCourseContent(
      widget.courseId,
    );
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  void _playLesson(LessonModel lesson, int totalLessons) {
    final url = lesson.videoUrl;
    final videoId = url == null
        ? null
        : YoutubePlayerController.convertUrlToId(url);

    if (videoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No video for this lesson yet')),
      );
      return;
    }

    _controller.loadVideoById(videoId: videoId);

    // يتسجّل إن الدرس اتفتح، والـ progress يتحدّث
    _myCoursesService.markLessonCompleted(
      courseId: widget.courseId,
      lessonId: lesson.id,
      totalLessons: totalLessons,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        foregroundColor: AppColors.largeTextColor,
        title: Text(widget.courseTitle),
      ),
      body: SafeArea(
        child:
            FutureBuilder<
              ({
                List<LessonModel> lessons,
                List<CourseFileModel> files,
              })
            >(
              future: _contentFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error: ${snapshot.error}'),
                  );
                }

                final lessons = snapshot.data!.lessons;
                if (lessons.isEmpty) {
                  return const Center(
                    child: Text('No lessons available yet.'),
                  );
                }

                // أول مرة: حمّلي أول درس من غير ما يشتغل لوحده
                if (!_started) {
                  _started = true;
                  final url = lessons.first.videoUrl;
                  final id = url == null
                      ? null
                      : YoutubePlayerController.convertUrlToId(url);
                  if (id != null) {
                    _controller.cueVideoById(videoId: id);
                  }
                }

                return ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  children: [
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: YoutubePlayer(
                        controller: _controller,
                        aspectRatio: 16 / 9,
                      ),
                    ),
                    const Divider(height: 30),
                    for (var i = 0; i < lessons.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GestureDetector(
                          onTap: () {
                            setState(() => _selectedIndex = i);
                            _playLesson(lessons[i], lessons.length);
                          },
                          child: LessonCard(
                            lesson: lessons[i],
                            isSelected: _selectedIndex == i,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
      ),
    );
  }
}

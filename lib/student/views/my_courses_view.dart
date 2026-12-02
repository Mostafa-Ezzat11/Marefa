import 'package:flutter/material.dart';
import 'package:marefa/constants.dart';
import 'package:marefa/student/models/my_course.dart';
import 'package:marefa/student/services/course_view_service.dart';
import 'package:marefa/student/views/course_videos_view.dart';
import 'package:marefa/student/widgets/filter_chip_bar.dart';

class MyCoursesPage extends StatefulWidget {
  const MyCoursesPage({super.key});

  @override
  State<MyCoursesPage> createState() => _MyCoursesPageState();
}

class _MyCoursesPageState extends State<MyCoursesPage> {
  final MyCoursesService _service = MyCoursesService();
  bool showCompleted = false;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: StreamBuilder<List<MyCourse>>(
          stream: _service.watchMyCourses(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final enrolled = snapshot.data ?? [];
            final completed = enrolled.where((c) => c.completed).toList();
            final shown = showCompleted ? completed : enrolled;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                const Text(
                  'My Courses',
                  style: TextStyle(
                    fontSize: 20,
                    color: AppColors.largeTextColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                FilterChipBar(
                  labels: [
                    'Enrolled (${enrolled.length})',
                    'Completed (${completed.length})',
                  ],
                  selectedIndex: showCompleted ? 1 : 0,
                  onSelected: (index) {
                    setState(() => showCompleted = index == 1);
                  },
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: shown.isEmpty
                      ? Center(
                          child: Text(
                            showCompleted
                                ? 'No completed courses yet'
                                : 'You have not enrolled in any course yet',
                          ),
                        )
                      : ListView.separated(
                          itemCount: shown.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 16),
                          itemBuilder: (context, i) {
                            final c = shown[i];
                            return GestureDetector(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => CourseVideosView(
                                      courseId: c.id,
                                      courseTitle: c.title,
                                    ),
                                  ),
                                );
                              },
                              child: CourseItem(course: c),
                            );
                          },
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



// ---------- Course card + progress bar ----------


class CourseItem extends StatelessWidget {
  final MyCourse course;

  const CourseItem({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    final percent = (course.progress * 100).round();

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.borderColor),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 2),
                    Text(
                      'Progress: $percent%',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: course.progress,
            minHeight: 5,
            backgroundColor: AppColors.borderColor,
            valueColor: AlwaysStoppedAnimation(
              course.completed ? AppColors.primaryColor : AppColors.orangeColor,
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/teacher_stats_provider.dart';
import '../models/stat_item.dart';
import 'stats_grid.dart';

class TeacherStatsSection extends StatelessWidget {
  const TeacherStatsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TeacherStatsProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (provider.error != null) {
          return Center(
            child: Column(
              children: [
                const Text(
                  'Unable to load statistics',
                  style: TextStyle(fontSize: 14, color: Colors.red),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: provider.startListening,
                  child: const Text('Try Again'),
                ),
              ],
            ),
          );
        }

        final stats = [
          StatItem(
            icon: Icons.people_outline,
            color: Colors.blue,
            value: provider.totalStudents.toString(),
            label: 'Total Students',
          ),

          StatItem(
            icon: Icons.menu_book_outlined,
            color: Colors.orange,
            value: provider.totalCourses.toString(),
            label: 'Total Courses',
          ),
          StatItem(
            icon: Icons.publish_outlined,
            color: Colors.green,
            value: provider.publishedCourses.toString(),
            label: 'Published Courses',
          ),
          StatItem(
            icon: Icons.play_lesson_outlined,
            color: Colors.purple,
            value: provider.totalLessons.toString(),
            label: 'Total Lessons',
          ),
        ];

        return StatsGrid(items: stats);
      },
    );
  }
}

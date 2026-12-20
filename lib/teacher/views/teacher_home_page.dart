import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:marefa/teacher/widgets/teacher_stats_section.dart';
import '../../constants.dart';
import '../models/instructor_course_model.dart';
import '../widgets/instructor_course_card.dart';
import '../widgets/home_header.dart';
import '../widgets/section_header.dart';
import 'instructor_courses_view.dart';

class TeacherHomePage extends StatelessWidget {
  const TeacherHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HomeHeader(),

              const SizedBox(height: 16),

              _buildGreeting(),

              const SizedBox(height: 20),

              // Dynamic Statistics from Firebase using Provider
              const TeacherStatsSection(),

              const SizedBox(height: 24),

              // My Courses Section
              SectionHeader(
                title: 'My Courses',
                actionText: 'View all',
                onActionTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const InstructorCoursesview(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 12),

              // Courses from Firestore
              const InstructorCoursesList(),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGreeting() {
    final user = FirebaseAuth.instance.currentUser;
    final rawName = user?.displayName?.trim();

    final firstName = (rawName != null && rawName.isNotEmpty)
        ? rawName.split(' ').first
        : 'Teacher';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hello, $firstName! 👋',
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.largeTextColor,
          ),
        ),

        const SizedBox(height: 4),

        const Text(
          'Keep inspiring. Keep teaching.',
          style: TextStyle(fontSize: 14, color: Colors.black54),
        ),
      ],
    );
  }
}

// Display instructor courses from Firestore
class InstructorCoursesList extends StatelessWidget {
  const InstructorCoursesList({super.key});

  @override
  Widget build(BuildContext context) {
    final instructorId = FirebaseAuth.instance.currentUser?.uid;

    if (instructorId == null) {
      return const Text('Please sign in to view your courses.');
    }

    final Stream<QuerySnapshot> coursesStream = FirebaseFirestore
        .instance
        .collection('instructor_courses')
        .where('instructorId', isEqualTo: instructorId)
        .snapshots();

    return StreamBuilder<QuerySnapshot>(
      stream: coursesStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError) {
          return const Text('Failed to load courses.');
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Text('No courses available yet.');
        }

        final courses = snapshot.data!.docs;

        return Column(
          children: courses.map((doc) {
            final course = InstructorCourseModel.fromMap(
              doc.id,
              doc.data() as Map<String, dynamic>,
            );

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InstructorCourseCard(course: course),
            );
          }).toList(),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:marefa/teacher/views/instructor_courses_view.dart';
import 'package:marefa/teacher/views/teacher_profile.dart';
import 'package:marefa/teacher/widgets/teacher_bottom_nav.dart';

import 'earnings_page.dart';
import 'teacher_home_page.dart';

class TeacherMainView extends StatefulWidget {
  const TeacherMainView({super.key});

  @override
  State<TeacherMainView> createState() => _TeacherMainViewState();
}

class _TeacherMainViewState extends State<TeacherMainView> {
  int navIndex = 0;

  final pages = const [
    TeacherHomePage(),
    EarningsPage(),
    InstructorCoursesview(),
    TeacherProfileView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: navIndex, children: pages),
      bottomNavigationBar: TeacherBottomNavBar(
        currentIndex: navIndex,
        onTap: (i) {
          setState(() {
            navIndex = i;
          });
        },
      ),
    );
  }
}

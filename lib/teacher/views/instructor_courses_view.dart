import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:marefa/constants.dart';
import 'package:marefa/teacher/widgets/course_action_button.dart';
import 'package:marefa/teacher/views/add_course_basic_info_view.dart';

import '../models/course_enums.dart';
import '../models/instructor_course_model.dart';
import '../widgets/instructor_course_card.dart';

import 'package:provider/provider.dart';
import '../providers/course_creation_provider.dart';

class InstructorCoursesview extends StatefulWidget {
  const InstructorCoursesview({super.key});

  @override
  State<InstructorCoursesview> createState() =>
      _InstructorCoursesviewstate();
}

class _InstructorCoursesviewstate
    extends State<InstructorCoursesview> {
  int selectedTab = 0;
  bool showSearch = false;
  String searchQuery = '';

  late final Stream<QuerySnapshot<Map<String, dynamic>>>
  coursesStream;

  @override
  void initState() {
    super.initState();

    final instructorId = FirebaseAuth.instance.currentUser?.uid;

    if (instructorId != null) {
      coursesStream = FirebaseFirestore.instance
          .collection('instructor_courses')
          .where('instructorId', isEqualTo: instructorId)
          .snapshots();
    } else {
      coursesStream = const Stream.empty();
    }
  }

  // Convert Firestore document into InstructorCourseModel
  InstructorCourseModel courseFromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();

    return InstructorCourseModel(
      id: document.id,
      title: data['title'] ?? '',
      category: data['category'] ?? '',
      level: CourseLevel.values.firstWhere(
        (e) => e.name == data['level'],
        orElse: () => CourseLevel.beginner,
      ),
      description: data['description'] ?? '',
      isFree: data['isFree'] ?? false,
      price: (data['price'] as num?)?.toDouble() ?? 0,
      studentsCount: data['studentsCount'] ?? 0,
      status: CourseStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => CourseStatus.draft,
      ),

      // Get course thumbnail from Firestore
      thumbnailUrl: data['thumbnailUrl'] as String?,

      createdAt:
          (data['createdAt'] as Timestamp?)?.toDate() ??
          DateTime.now(),
      sections: [],
    );
  }

  // Filter courses based on selected tab and search
  List<InstructorCourseModel> getFilteredCourses(
    List<InstructorCourseModel> courses,
  ) {
    List<InstructorCourseModel> result = [];

    for (var course in courses) {
      bool matchesTab = false;

      if (selectedTab == 0) {
        matchesTab = true;
      } else if (selectedTab == 1 &&
          course.status == CourseStatus.published) {
        matchesTab = true;
      } else if (selectedTab == 2 &&
          course.status == CourseStatus.draft) {
        matchesTab = true;
      } else if (selectedTab == 3 &&
          course.status == CourseStatus.inReview) {
        matchesTab = true;
      }

      bool matchesSearch = course.title.toLowerCase().contains(
        searchQuery.toLowerCase(),
      );

      if (matchesTab && matchesSearch) {
        result.add(course);
      }
    }

    return result;
  }

  // Get count for each tab
  int getCoursesCount(
    List<InstructorCourseModel> courses,
    int tabIndex,
  ) {
    int count = 0;

    for (var course in courses) {
      if (tabIndex == 0) {
        count++;
      } else if (tabIndex == 1 &&
          course.status == CourseStatus.published) {
        count++;
      } else if (tabIndex == 2 &&
          course.status == CourseStatus.draft) {
        count++;
      } else if (tabIndex == 3 &&
          course.status == CourseStatus.inReview) {
        count++;
      }
    }

    return count;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),

            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: coursesStream,
                builder: (context, snapshot) {
                  // Loading
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  // Error
                  if (snapshot.hasError) {
                    return const Center(
                      child: Text(
                        'Something went wrong. Please try again.',
                      ),
                    );
                  }

                  // Check authentication
                  if (FirebaseAuth.instance.currentUser == null) {
                    return const Center(
                      child: Text('Please sign in first.'),
                    );
                  }

                  // Convert Firestore documents into models
                  final courses = snapshot.data!.docs
                      .map(
                        (document) => courseFromFirestore(document),
                      )
                      .toList();

                  // Filter courses
                  final displayedCourses = getFilteredCourses(
                    courses,
                  );

                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      20,
                      10,
                      20,
                      20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Make room for your next great idea.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF888A7F),
                          ),
                        ),

                        const SizedBox(height: 18),

                        _buildAddCourseButton(),

                        const SizedBox(height: 16),

                        _buildTabs(courses),

                        const SizedBox(height: 15),

                        if (displayedCourses.isEmpty)
                          _buildEmptyState()
                        else
                          ListView.builder(
                            shrinkWrap: true,
                            physics:
                                const NeverScrollableScrollPhysics(),
                            itemCount: displayedCourses.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: const EdgeInsets.only(
                                  bottom: 11,
                                ),
                                child: InstructorCourseCard(
                                  course: displayedCourses[index],
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 14, 4),
      child: Row(
        children: [
          Expanded(
            child: showSearch
                ? TextField(
                    autofocus: true,
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value;
                      });
                    },
                    decoration: const InputDecoration(
                      hintText: 'Search courses...',
                      border: InputBorder.none,
                    ),
                  )
                : const Text(
                    'Your courses',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF30473A),
                    ),
                  ),
          ),

          IconButton(
            onPressed: () {
              setState(() {
                showSearch = !showSearch;

                if (!showSearch) {
                  searchQuery = '';
                }
              });
            },
            icon: Icon(
              showSearch ? Icons.close : Icons.search,
              color: AppColors.primaryDarkColor,
              size: 21,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddCourseButton() {
    return CourseActionButton(
      text: 'Add new course',
      icon: Icons.add,
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) {
              return ChangeNotifierProvider(
                create: (context) => CourseCreationProvider(),
                child: const AddCourseBasicInfoview(),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildTabs(List<InstructorCourseModel> courses) {
    const tabs = ['All', 'Published', 'Drafts', 'In review'];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFEFEFE6),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          for (int i = 0; i < tabs.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    selectedTab = i;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 11,
                    horizontal: 2,
                  ),
                  decoration: BoxDecoration(
                    color: selectedTab == i
                        ? const Color(0xFFFFFEFA)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${tabs[i]} (${getCoursesCount(courses, i)})',
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: selectedTab == i
                          ? FontWeight.w700
                          : FontWeight.w400,
                      color: selectedTab == i
                          ? AppColors.primaryDarkColor
                          : const Color(0xFF81847A),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 45),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.menu_book_outlined,
              size: 42,
              color: AppColors.primaryColor.withValues(alpha: 0.7),
            ),

            const SizedBox(height: 12),

            const Text(
              'No courses found',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryDarkColor,
              ),
            ),

            const SizedBox(height: 5),

            const Text(
              'Try another search or category.',
              style: TextStyle(
                fontSize: 11,
                color: Color(0xFF888A7F),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

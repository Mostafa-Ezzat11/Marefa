
import 'package:flutter/material.dart';

import '../models/course_enums.dart';
import '../models/course_section_model.dart';
import '../models/instructor_course_model.dart';

class CourseCreationProvider extends ChangeNotifier {
  // Basic Information
  String title = '';
  String description = '';
  String? category;
  CourseLevel? level;

  // Course Content
  List<CourseSectionModel> sections = [];

  // Course Details
  bool isFree = true;
  double price = 0;

  // Edit Mode
  bool isEditMode = false;
  String? courseId;

  // Original course information
  int studentsCount = 0;
  String? instructorId;
  String? thumbnailUrl;
  DateTime? createdAt;

  // Initialize provider with an existing course
  void initializeForEdit(InstructorCourseModel course) {
    isEditMode = true;

    courseId = course.id;
    title = course.title;
    description = course.description;
    category = course.category;
    level = course.level;

    sections = List<CourseSectionModel>.from(course.sections);

    isFree = course.isFree;
    price = course.price;

    studentsCount = course.studentsCount;
    instructorId = course.instructorId;
    thumbnailUrl = course.thumbnailUrl;
    createdAt = course.createdAt;

    notifyListeners();
  }

  void updateBasicInfo({
    required String title,
    required String description,
    String? category,
    CourseLevel? level,
  }) {
    this.title = title;
    this.description = description;
    this.category = category;
    this.level = level;

    notifyListeners();
  }

  void updateSections(List<CourseSectionModel> sections) {
    this.sections = sections;

    notifyListeners();
  }

  void updatePrice({
    required bool isFree,
    required double price,
  }) {
    this.isFree = isFree;
    this.price = isFree ? 0 : price;

    notifyListeners();
  }

  void clearCourseData() {
    title = '';
    description = '';
    category = null;
    level = null;

    sections = [];

    isFree = true;
    price = 0;

    isEditMode = false;
    courseId = null;

    studentsCount = 0;
    instructorId = null;
    thumbnailUrl = null;
    createdAt = null;

    notifyListeners();
  }
}

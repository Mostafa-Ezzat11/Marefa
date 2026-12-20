import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/instructor_course_model.dart';
import '../models/course_section_model.dart';
import '../models/course_lesson_model.dart';

class CourseFirestoreService {
  final FirebaseFirestore _firestore;

  CourseFirestoreService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _coursesCollection =>
      _firestore.collection('instructor_courses');

  // Add a new course
  Future<String> addCourse(InstructorCourseModel course) async {
    _validateCourseStructure(course);

    final courseRef = _coursesCollection.doc();

    final operations = <void Function(WriteBatch)>[];

    // Add course document
    operations.add((batch) {
      batch.set(courseRef, course.toMap());
    });

    // Add sections and lessons
    for (final section in course.sections) {
      final sectionRef = courseRef.collection('sections').doc();

      operations.add((batch) {
        batch.set(sectionRef, section.toMap());
      });

      for (final lesson in section.lessons) {
        final lessonRef = sectionRef.collection('lessons').doc();

        operations.add((batch) {
          batch.set(lessonRef, lesson.toMap());
        });
      }
    }

    await _commitOperations(operations);

    return courseRef.id;
  }

  // Get all courses
  Future<List<InstructorCourseModel>> getCourses() async {
    final snapshot = await _coursesCollection.get();

    return Future.wait(
      snapshot.docs.map((doc) => _getCourseWithDetails(doc)),
    );
  }

  // Get one course by ID
  Future<InstructorCourseModel?> getCourseById(
    String courseId,
  ) async {
    final courseDoc = await _coursesCollection.doc(courseId).get();

    if (!courseDoc.exists) {
      return null;
    }

    return _getCourseWithDetails(courseDoc);
  }

  // Get course with sections and lessons
  Future<InstructorCourseModel> _getCourseWithDetails(
    DocumentSnapshot<Map<String, dynamic>> courseDoc,
  ) async {
    final courseData = courseDoc.data();

    if (courseData == null) {
      throw Exception('Course data not found.');
    }

    final sectionsSnapshot = await courseDoc.reference
        .collection('sections')
        .orderBy('orderIndex')
        .get();

    final sections = await Future.wait(
      sectionsSnapshot.docs.map((sectionDoc) async {
        final lessonsSnapshot = await sectionDoc.reference
            .collection('lessons')
            .orderBy('orderIndex')
            .get();

        final lessons = lessonsSnapshot.docs.map((lessonDoc) {
          return CourseLessonModel.fromMap(
            lessonDoc.id,
            lessonDoc.data(),
          );
        }).toList();

        return CourseSectionModel.fromMap(
          sectionDoc.id,
          sectionDoc.data(),
          lessons: lessons,
        );
      }),
    );

    return InstructorCourseModel.fromMap(
      courseDoc.id,
      courseData,
      sections: sections,
    );
  }

  // Update an existing course and synchronize its sections and lessons
  Future<InstructorCourseModel> updateCourse(
    InstructorCourseModel course,
  ) async {
    if (course.id.trim().isEmpty) {
      throw Exception('Course ID cannot be empty.');
    }

    _validateCourseStructure(course);

    final courseRef = _coursesCollection.doc(course.id);
    final existingCourse = await courseRef.get();

    if (!existingCourse.exists) {
      throw Exception('Course not found.');
    }

    final existingCourseData = existingCourse.data();

    final operations = <void Function(WriteBatch)>[];

    // Update main course data
    final updatedCourseData = course.toMap();

    // Keep the original creation date
    if (existingCourseData != null &&
        existingCourseData['createdAt'] != null) {
      updatedCourseData['createdAt'] =
          existingCourseData['createdAt'];
    }

    // Update modification date
    updatedCourseData['updatedAt'] = FieldValue.serverTimestamp();

    operations.add((batch) {
      batch.set(
        courseRef,
        updatedCourseData,
        SetOptions(merge: true),
      );
    });

    // Get existing sections from Firestore
    final existingSectionsSnapshot = await courseRef
        .collection('sections')
        .get();

    final existingSectionIds = existingSectionsSnapshot.docs
        .map((doc) => doc.id)
        .toSet();

    // IDs of sections that will remain after editing
    final updatedSectionIds = course.sections
        .where((section) => section.id.trim().isNotEmpty)
        .map((section) => section.id)
        .toSet();

    // Delete sections removed by the instructor
    for (final sectionDoc in existingSectionsSnapshot.docs) {
      if (!updatedSectionIds.contains(sectionDoc.id)) {
        // Firestore does not automatically delete subcollections.
        // Delete lessons before deleting their section.
        final lessonsSnapshot = await sectionDoc.reference
            .collection('lessons')
            .get();

        for (final lessonDoc in lessonsSnapshot.docs) {
          operations.add((batch) {
            batch.delete(lessonDoc.reference);
          });
        }

        operations.add((batch) {
          batch.delete(sectionDoc.reference);
        });
      }
    }

    final updatedSections = <CourseSectionModel>[];

    // Add or update sections
    for (final section in course.sections) {
      final sectionRef = section.id.trim().isEmpty
          ? courseRef.collection('sections').doc()
          : courseRef.collection('sections').doc(section.id);

      // If an ID was supplied, make sure it belongs to this course.
      if (section.id.trim().isNotEmpty &&
          !existingSectionIds.contains(section.id)) {
        throw Exception('Section not found: ${section.id}');
      }

      operations.add((batch) {
        batch.set(
          sectionRef,
          section.toMap(),
          SetOptions(merge: true),
        );
      });

      // Get existing lessons in this section
      final existingLessonsSnapshot = await sectionRef
          .collection('lessons')
          .get();

      final existingLessonIds = existingLessonsSnapshot.docs
          .map((doc) => doc.id)
          .toSet();

      final updatedLessonIds = section.lessons
          .where((lesson) => lesson.id.trim().isNotEmpty)
          .map((lesson) => lesson.id)
          .toSet();

      // Delete lessons removed by the instructor
      for (final lessonDoc in existingLessonsSnapshot.docs) {
        if (!updatedLessonIds.contains(lessonDoc.id)) {
          operations.add((batch) {
            batch.delete(lessonDoc.reference);
          });
        }
      }

      final updatedLessons = <CourseLessonModel>[];

      // Add or update lessons
      for (final lesson in section.lessons) {
        final lessonRef = lesson.id.trim().isEmpty
            ? sectionRef.collection('lessons').doc()
            : sectionRef.collection('lessons').doc(lesson.id);

        if (lesson.id.trim().isNotEmpty &&
            !existingLessonIds.contains(lesson.id)) {
          throw Exception('Lesson not found: ${lesson.id}');
        }

        operations.add((batch) {
          batch.set(
            lessonRef,
            lesson.toMap(),
            SetOptions(merge: true),
          );
        });

        updatedLessons.add(
          CourseLessonModel(
            id: lessonRef.id,
            title: lesson.title,
            description: lesson.description,
            contentType: lesson.contentType,
            contentUrl: lesson.contentUrl,
            fileName: lesson.fileName,
            orderIndex: lesson.orderIndex,
          ),
        );
      }

      updatedSections.add(
        CourseSectionModel(
          id: sectionRef.id,
          title: section.title,
          description: section.description,
          orderIndex: section.orderIndex,
          lessons: updatedLessons,
        ),
      );
    }

    await _commitOperations(operations);

    // Return the updated course with generated IDs
    return InstructorCourseModel(
      id: course.id,
      title: course.title,
      category: course.category,
      level: course.level,
      description: course.description,
      sections: updatedSections,
      isFree: course.isFree,
      price: course.price,
      studentsCount: course.studentsCount,
      status: course.status,
      thumbnailUrl: course.thumbnailUrl,
      instructorId: course.instructorId,
      createdAt: course.createdAt,
      updatedAt: DateTime.now(),
    );
  }

  // Validate section and lesson IDs
  void _validateCourseStructure(InstructorCourseModel course) {
    final sectionIds = <String>{};

    for (final section in course.sections) {
      if (section.id.trim().isNotEmpty &&
          !sectionIds.add(section.id)) {
        throw Exception('Duplicate section ID: ${section.id}');
      }

      final lessonIds = <String>{};

      for (final lesson in section.lessons) {
        if (lesson.id.trim().isNotEmpty &&
            !lessonIds.add(lesson.id)) {
          throw Exception('Duplicate lesson ID: ${lesson.id}');
        }
      }
    }
  }

  // Commit operations in batches of 500
  Future<void> _commitOperations(
    List<void Function(WriteBatch)> operations,
  ) async {
    const batchLimit = 500;

    for (var i = 0; i < operations.length; i += batchLimit) {
      final batch = _firestore.batch();

      final end = (i + batchLimit < operations.length)
          ? i + batchLimit
          : operations.length;

      for (var j = i; j < end; j++) {
        operations[j](batch);
      }

      await batch.commit();
    }
  }
}

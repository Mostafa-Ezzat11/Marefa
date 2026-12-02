
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:marefa/constants.dart';
import 'package:marefa/teacher/views/pricing_and_review_view.dart';

import '../models/course_enums.dart';
import '../models/course_section_model.dart';
import '../models/course_lesson_model.dart';
import '../providers/course_creation_provider.dart';
import '../widgets/course_action_button.dart';
import '../widgets/course_step_indicator.dart';

class AddCourseContentview extends StatefulWidget {
  const AddCourseContentview({super.key});

  @override
  State<AddCourseContentview> createState() =>
      _AddCourseContentviewstate();
}

class _AddCourseContentviewstate
    extends State<AddCourseContentview> {
  final formKey = GlobalKey<FormState>();

  final List<SectionInput> sections = [];

  @override
  void initState() {
    super.initState();

    final existingSections =
        context.read<CourseCreationProvider>().sections;

    if (existingSections.isNotEmpty) {
      for (final section in existingSections) {
        sections.add(SectionInput.fromModel(section));
      }
    } else {
      sections.add(SectionInput());
    }
  }

  @override
  void dispose() {
    for (final section in sections) {
      section.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,

      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new),
          color: AppColors.largeTextColor,
        ),
        title: const Text(
          'Course content',
          style: TextStyle(
            color: AppColors.largeTextColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SafeArea(
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const CourseStepIndicator(currentStep: 1),

                const SizedBox(height: 24),

                const Text(
                  'Build your course',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.largeTextColor,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  'Organize your course into sections and lessons.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF85877D),
                  ),
                ),

                const SizedBox(height: 22),

                for (int i = 0; i < sections.length; i++)
                  _buildSectionCard(i),

                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton.icon(
                    onPressed: addSection,
                    icon: const Icon(Icons.add),
                    label: const Text('Add new section'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryDarkColor,
                      side: const BorderSide(
                        color: AppColors.primaryColor,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),

      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          width: double.infinity,
          color: AppColors.backgroundColor,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CourseActionButton(
                text: 'Next',
                onPressed: goToNextStep,
                icon: Icons.arrow_forward,
              ),
              const SizedBox(height: 35),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- Section ----------

  Widget _buildSectionCard(int sectionIndex) {
    final section = sections[sectionIndex];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFEFA),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: AppColors.borderColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Section ${sectionIndex + 1}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryDarkColor,
                  ),
                ),
              ),

              if (sections.length > 1)
                IconButton(
                  onPressed: () => removeSection(sectionIndex),
                  icon: const Icon(Icons.delete_outline),
                  color: Colors.redAccent,
                  tooltip: 'Remove section',
                ),
            ],
          ),

          const SizedBox(height: 8),

          TextFormField(
            controller: section.titleController,
            decoration: _inputDecoration(
              hint: 'Section name',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter a section name';
              }

              return null;
            },
          ),

          const SizedBox(height: 18),

          const Text(
            'Lessons',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.largeTextColor,
            ),
          ),

          const SizedBox(height: 10),

          for (int i = 0; i < section.lessons.length; i++)
            _buildLessonCard(sectionIndex, i),

          TextButton.icon(
            onPressed: () => addLesson(sectionIndex),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add lesson'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primaryColor,
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Lesson ----------

  Widget _buildLessonCard(
    int sectionIndex,
    int lessonIndex,
  ) {
    final lesson = sections[sectionIndex].lessons[lessonIndex];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F4ED),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Lesson ${lessonIndex + 1}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryDarkColor,
                  ),
                ),
              ),

              IconButton(
                onPressed: () {
                  removeLesson(sectionIndex, lessonIndex);
                },
                icon: const Icon(Icons.close, size: 18),
                color: Colors.redAccent,
                tooltip: 'Remove lesson',
                constraints: const BoxConstraints(
                  minWidth: 30,
                  minHeight: 30,
                ),
                padding: EdgeInsets.zero,
              ),
            ],
          ),

          TextFormField(
            controller: lesson.titleController,
            decoration: _inputDecoration(
              hint: 'Lesson title',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter a lesson title';
              }

              return null;
            },
          ),

          const SizedBox(height: 12),

          TextFormField(
            controller: lesson.urlController,
            keyboardType: TextInputType.url,
            decoration: _inputDecoration(
              hint: lesson.contentType == LessonContentType.document
                  ? 'Document URL'
                  : 'Video URL',
              icon: Icons.link,
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Input decoration ----------

  InputDecoration _inputDecoration({
    required String hint,
    IconData? icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 12,
        color: Color(0xFF9A9B92),
      ),
      prefixIcon: icon == null
          ? null
          : Icon(
              icon,
              size: 18,
              color: AppColors.primaryColor,
            ),
      filled: true,
      fillColor: const Color(0xFFFFFEFA),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 13,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: AppColors.borderColor,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: AppColors.borderColor,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: AppColors.primaryColor,
        ),
      ),
    );
  }

  // ---------- Actions ----------

  void addSection() {
    setState(() {
      sections.add(SectionInput());
    });
  }

  void removeSection(int sectionIndex) {
    setState(() {
      final section = sections.removeAt(sectionIndex);
      section.dispose();
    });
  }

  void addLesson(int sectionIndex) {
    setState(() {
      sections[sectionIndex].lessons.add(LessonInput());
    });
  }

  void removeLesson(int sectionIndex, int lessonIndex) {
    setState(() {
      final lesson = sections[sectionIndex].lessons.removeAt(
        lessonIndex,
      );

      lesson.dispose();
    });
  }

  // ---------- Save sections in Provider ----------

  void goToNextStep() {
    if (sections.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one section'),
        ),
      );

      return;
    }

    for (final section in sections) {
      if (section.lessons.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Please add at least one lesson to each section',
            ),
          ),
        );

        return;
      }
    }

    if (!formKey.currentState!.validate()) {
      return;
    }

    final courseProvider =
        context.read<CourseCreationProvider>();

    final courseSections = sections.asMap().entries.map((entry) {
      final sectionIndex = entry.key;
      final sectionInput = entry.value;

      final courseLessons =
          sectionInput.lessons.asMap().entries.map((lessonEntry) {
        final lessonIndex = lessonEntry.key;
        final lessonInput = lessonEntry.value;

        return CourseLessonModel(
          id: lessonInput.id,
          title: lessonInput.titleController.text.trim(),
          description: lessonInput.description,
          contentType: lessonInput.contentType,
          contentUrl: lessonInput.urlController.text.trim(),
          fileName: lessonInput.fileName,
          orderIndex: lessonIndex,
        );
      }).toList();

      return CourseSectionModel(
        id: sectionInput.id,
        title: sectionInput.titleController.text.trim(),
        description: sectionInput.description,
        orderIndex: sectionIndex,
        lessons: courseLessons,
      );
    }).toList();

    courseProvider.updateSections(courseSections);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return ChangeNotifierProvider.value(
            value: courseProvider,
            child: const PricingReviewview(),
          );
        },
      ),
    );
  }
}

// ---------- Section input ----------

class SectionInput {
  final String id;

  final String description;

  final TextEditingController titleController =
      TextEditingController();

  final List<LessonInput> lessons = [];

  SectionInput({
    this.id = '',
    this.description = '',
  });

  factory SectionInput.fromModel(CourseSectionModel section) {
    final input = SectionInput(
      id: section.id,
      description: section.description,
    );

    input.titleController.text = section.title;

    for (final lesson in section.lessons) {
      input.lessons.add(
        LessonInput.fromModel(lesson),
      );
    }

    return input;
  }

  void dispose() {
    titleController.dispose();

    for (final lesson in lessons) {
      lesson.dispose();
    }
  }
}

// ---------- Lesson input ----------

class LessonInput {
  final String id;

  final String description;

  final LessonContentType contentType;

  final String? fileName;

  final TextEditingController titleController =
      TextEditingController();

  final TextEditingController urlController =
      TextEditingController();

  LessonInput({
    this.id = '',
    this.description = '',
    this.contentType = LessonContentType.video,
    this.fileName,
  });

  factory LessonInput.fromModel(CourseLessonModel lesson) {
    final input = LessonInput(
      id: lesson.id,
      description: lesson.description,
      contentType: lesson.contentType,
      fileName: lesson.fileName,
    );

    input.titleController.text = lesson.title;
    input.urlController.text = lesson.contentUrl;

    return input;
  }

  void dispose() {
    titleController.dispose();
    urlController.dispose();
  }
}

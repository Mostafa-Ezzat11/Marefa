import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:marefa/constants.dart';
import 'package:marefa/teacher/widgets/course_step_indicator.dart';

import '../models/course_enums.dart';
import '../models/instructor_course_model.dart';
import '../providers/course_creation_provider.dart';
import '../widgets/course_action_button.dart';
import 'add_course_content_view.dart';

class AddCourseBasicInfoview extends StatefulWidget {
  final InstructorCourseModel? initialCourse;

  const AddCourseBasicInfoview({super.key, this.initialCourse});

  @override
  State<AddCourseBasicInfoview> createState() =>
      _AddCourseBasicInfoviewstate();
}

class _AddCourseBasicInfoviewstate
    extends State<AddCourseBasicInfoview> {
  final formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  final List<String> categories = [
    'Programming',
    'Design',
    'Business',
    'Languages',
    'Science',
    'Other',
  ];

  String? selectedCategory;
  CourseLevel? selectedLevel;

  bool get isEditMode => widget.initialCourse != null;

  @override
  void initState() {
    super.initState();

    // Fill fields with existing course data in edit mode.
    if (isEditMode) {
      final course = widget.initialCourse!;

      titleController.text = course.title;
      descriptionController.text = course.description;

      selectedCategory = course.category;
      selectedLevel = course.level;

      // Add the existing category if it is not in the list.
      if (!categories.contains(course.category)) {
        categories.add(course.category);
      }
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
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
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new),
          color: AppColors.largeTextColor,
        ),
        title: Text(
          isEditMode ? 'Edit Course' : 'Add Course',
          style: const TextStyle(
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CourseStepIndicator(currentStep: 0),

                const SizedBox(height: 24),

                const Text(
                  'Basic information',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.largeTextColor,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  isEditMode
                      ? 'Update your course information.'
                      : 'Start by telling us about your course.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF888A7F),
                  ),
                ),

                const SizedBox(height: 24),

                // Course title
                _buildLabel('Course title'),
                const SizedBox(height: 8),

                TextFormField(
                  controller: titleController,
                  decoration: _inputDecoration(
                    hint: 'e.g. Flutter Development',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter the course title';
                    }

                    if (value.trim().length < 3) {
                      return 'Title must be at least 3 characters';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // Category and Level
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildCategoryField()),
                    const SizedBox(width: 12),
                    Expanded(child: _buildLevelField()),
                  ],
                ),

                const SizedBox(height: 20),

                // Course description
                _buildLabel('Course description'),
                const SizedBox(height: 8),

                TextFormField(
                  controller: descriptionController,
                  minLines: 4,
                  maxLines: 4,
                  decoration: _inputDecoration(
                    hint: 'Describe what your course is about',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a course description';
                    }

                    if (value.trim().length < 20) {
                      return 'Description must be at least 20 characters';
                    }

                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
      ),

      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          color: AppColors.backgroundColor,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CourseActionButton(
                text: 'Next',
                onPressed: goToNextview,
                icon: Icons.arrow_forward,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- Widgets ----------

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.largeTextColor,
      ),
    );
  }

  Widget _buildCategoryField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Category'),
        const SizedBox(height: 8),

        DropdownButtonFormField<String>(
          initialValue: selectedCategory,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down),
          decoration: _inputDecoration(hint: 'Select'),
          items: categories.map((category) {
            return DropdownMenuItem<String>(
              value: category,
              child: Text(category, overflow: TextOverflow.ellipsis),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              selectedCategory = value;
            });
          },
          validator: (value) {
            return value == null ? 'Required' : null;
          },
        ),
      ],
    );
  }

  Widget _buildLevelField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Level'),
        const SizedBox(height: 8),

        DropdownButtonFormField<CourseLevel>(
          initialValue: selectedLevel,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down),
          decoration: _inputDecoration(hint: 'Select'),
          items: CourseLevel.values.map((level) {
            return DropdownMenuItem<CourseLevel>(
              value: level,
              child: Text(_getLevelName(level)),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              selectedLevel = value;
            });
          },
          validator: (value) {
            return value == null ? 'Required' : null;
          },
        ),
      ],
    );
  }

  String _getLevelName(CourseLevel level) {
    switch (level) {
      case CourseLevel.beginner:
        return 'Beginner';

      case CourseLevel.intermediate:
        return 'Intermediate';

      case CourseLevel.advanced:
        return 'Advanced';
    }
  }

  InputDecoration _inputDecoration({required String hint}) {
    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 13,
        color: Color(0xFF9A9B92),
      ),
      filled: true,
      fillColor: const Color(0xFFFFFEFA),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 15,
      ),
      border: border(AppColors.borderColor),
      enabledBorder: border(AppColors.borderColor),
      focusedBorder: border(AppColors.primaryColor, 1.5),
      errorBorder: border(Colors.red),
      focusedErrorBorder: border(Colors.red),
    );
  }

  // ---------- Actions ----------

  void goToNextview() {
    if (!formKey.currentState!.validate()) return;

    // Get the existing Provider instance.
    final courseProvider = context.read<CourseCreationProvider>();

    // Save updated basic information in Provider.
    courseProvider.updateBasicInfo(
      title: titleController.text.trim(),
      description: descriptionController.text.trim(),
      category: selectedCategory,
      level: selectedLevel,
    );

    // Navigate to the course content screen.
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return ChangeNotifierProvider.value(
            value: courseProvider,
            child: const AddCourseContentview(),
          );
        },
      ),
    );
  }
}

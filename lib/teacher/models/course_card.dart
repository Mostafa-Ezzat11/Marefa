
import 'package:flutter/material.dart';

class CourseCard extends StatelessWidget {
  final String id;
  final String name;
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final VoidCallback onEdit;

  const CourseCard({
    super.key,
    required this.id,
    required this.name,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFEEEEEE),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Course Icon
          Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 28,
            ),
          ),

          const SizedBox(width: 14),

          // Course Name
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF252525),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Course ID: $id',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF888888),
                  ),
                ),
              ],
            ),
          ),

          // Edit Button
          IconButton(
            onPressed: onEdit,
            tooltip: 'Edit Course',
            icon: const Icon(
              Icons.edit_outlined,
              color: Color(0xFF254B2C),
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}

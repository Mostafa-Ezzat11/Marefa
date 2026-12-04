class LessonModel {
  final int id;
  final String title;
  final String duration;
  final String? videoUrl;
  final String? section;

  LessonModel({
    required this.id,
    required this.title,
    required this.duration,
    this.videoUrl,
    this.section,
  });
}
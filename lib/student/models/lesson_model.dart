class LessonModel {
  final int id;
  final String title;
  final String duration;
  final String? videoUrl;

  LessonModel({
    required this.id,
    required this.title,
    required this.duration,
    this.videoUrl,
  });
}
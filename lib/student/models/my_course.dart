class MyCourse {
  final String id;
  final String title;
  final double price;
  final bool completed;
  final double progress; // من 0.0 لـ 1.0

  MyCourse({
    required this.id,
    required this.title,
    required this.price,
    this.completed = false,
    this.progress = 0,
  });

  factory MyCourse.fromMap(String id, Map<String, dynamic> map) {
    return MyCourse(
      id: id,
      title: map['title'] ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0,
      completed: map['completed'] ?? false,
      progress: (map['progress'] as num?)?.toDouble() ?? 0,
    );
  }
}
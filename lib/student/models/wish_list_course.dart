class WishListCourse {
  final String id;
  final String courseName;
  final num price;

  WishListCourse({
    required this.id,
    required this.courseName,
    required this.price,
  });

  factory WishListCourse.fromMap(String id, Map<String, dynamic> map) {
    return WishListCourse(
      id: id,
      courseName: map['courseName'] ?? '',
      price: map['price'] ?? 0,
    );
  }
}
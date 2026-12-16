class CourseModel {
  final String id;
  final String userId;
  final String name;
  final String code;
  final String instructor;

  const CourseModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.code,
    required this.instructor,
  });

  factory CourseModel.fromMap(String id, Map<String, dynamic> data) {
    return CourseModel(
      id: id,
      userId: data['userId'] as String,
      name: data['name'] as String,
      code: data['code'] as String? ?? '',
      instructor: data['instructor'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'code': code,
      'instructor': instructor,
    };
  }
}

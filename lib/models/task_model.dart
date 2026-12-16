import 'package:cloud_firestore/cloud_firestore.dart';

class TaskModel {
  final String id;
  final String userId;
  final String title;
  final String description;
  final String course;
  final DateTime dueDate;
  final String priority;
  final bool isCompleted;

  const TaskModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.course,
    required this.dueDate,
    required this.priority,
    this.isCompleted = false,
  });

  factory TaskModel.fromMap(String id, Map<String, dynamic> data) {
    return TaskModel(
      id: id,
      userId: data['userId'] as String,
      title: data['title'] as String,
      description: data['description'] as String? ?? '',
      course: data['course'] as String? ?? '',
      dueDate: (data['dueDate'] as Timestamp).toDate(),
      priority: data['priority'] as String? ?? 'Medium',
      isCompleted: data['isCompleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'description': description,
      'course': course,
      'dueDate': Timestamp.fromDate(dueDate),
      'priority': priority,
      'isCompleted': isCompleted,
    };
  }
}

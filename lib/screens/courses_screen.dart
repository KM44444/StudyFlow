import 'package:flutter/material.dart';

import '../models/course_model.dart';
import '../services/course_service.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  final _service = CourseService();

  late final Stream<List<CourseModel>> _courses;

  @override
  void initState() {
    super.initState();
    _courses = _service.getCourses();
  }

  Future<void> _editCourse([CourseModel? course]) async {
    final name = TextEditingController(text: course?.name);
    final code = TextEditingController(text: course?.code);
    final instructor = TextEditingController(text: course?.instructor);

    final formKey = GlobalKey<FormState>();

    try {
      final result = await showDialog<CourseModel>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(course == null ? 'Add Course' : 'Edit Course'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: name,
                    decoration: const InputDecoration(labelText: 'Course Name'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter course name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: code,
                    decoration: const InputDecoration(labelText: 'Course Code'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: instructor,
                    decoration: const InputDecoration(labelText: 'Instructor'),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) {
                  return;
                }

                Navigator.pop(
                  dialogContext,
                  CourseModel(
                    id: course?.id ?? '',
                    userId: _service.userId,
                    name: name.text.trim(),
                    code: code.text.trim(),
                    instructor: instructor.text.trim(),
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      );

      if (result == null) return;

      if (course == null) {
        await _service.addCourse(result);
      } else {
        await _service.updateCourse(result);
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unable to save course.')));
    } finally {
      name.dispose();
      code.dispose();
      instructor.dispose();
    }
  }

  Future<void> _deleteCourse(CourseModel course) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Course'),
        content: Text('Delete ${course.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await _service.deleteCourse(course.id);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unable to delete course.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<List<CourseModel>>(
        stream: _courses,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load courses.'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final courses = snapshot.data!;

          if (courses.isEmpty) {
            return const Center(child: Text('No courses added yet.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: courses.length,
            itemBuilder: (context, index) {
              final course = courses[index];

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.book),
                  title: Text(course.name),
                  subtitle: Text('${course.code}\n${course.instructor}'),
                  isThreeLine: true,
                  onTap: () => _editCourse(course),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _deleteCourse(course),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _editCourse(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

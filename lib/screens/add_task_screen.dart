import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task_model.dart';
import '../services/task_service.dart';

import '../models/course_model.dart';
import '../services/course_service.dart';

class AddTaskScreen extends StatefulWidget {
  final TaskModel? task;

  const AddTaskScreen({super.key, this.task});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  late final Stream<List<CourseModel>> _courses;
  final _formKey = GlobalKey<FormState>();
  final _service = TaskService();

  final _title = TextEditingController();
  final _description = TextEditingController();
  final _course = TextEditingController();

  DateTime _dueDate = DateTime.now();
  String _priority = 'Medium';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _courses = CourseService().getCourses();

    final task = widget.task;

    if (task != null) {
      _title.text = task.title;
      _description.text = task.description;
      _course.text = task.course;
      _dueDate = task.dueDate;
      _priority = task.priority;
    }
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (date != null && mounted) {
      setState(() => _dueDate = date);
    }
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final task = TaskModel(
        id: widget.task?.id ?? '',
        userId: _service.userId,
        title: _title.text.trim(),
        description: _description.text.trim(),
        course: _course.text.trim(),
        dueDate: _dueDate,
        priority: _priority,
        isCompleted: widget.task?.isCompleted ?? false,
      );

      if (widget.task == null) {
        await _service.addTask(task);
      } else {
        await _service.updateTask(task);
      }

      if (!mounted) return;

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Unable to save task.')));
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _course.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? 'Add Task' : 'Edit Task'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Task Title'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter task title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _description,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 16),
              StreamBuilder<List<CourseModel>>(
                stream: _courses,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Text('Unable to load courses.');
                  }

                  if (!snapshot.hasData) {
                    return const LinearProgressIndicator();
                  }

                  final names = snapshot.data!
                      .map((course) => course.name)
                      .toSet()
                      .toList();

                  if (_course.text.isNotEmpty &&
                      !names.contains(_course.text)) {
                    names.add(_course.text);
                  }

                  return DropdownButtonFormField<String>(
                    initialValue: _course.text.isEmpty ? null : _course.text,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Course'),
                    items: names.map((name) {
                      return DropdownMenuItem(value: name, child: Text(name));
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _course.text = value ?? '';
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Add and select a course';
                      }
                      return null;
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _priority,
                decoration: const InputDecoration(labelText: 'Priority'),
                items: ['Low', 'Medium', 'High']
                    .map(
                      (priority) => DropdownMenuItem(
                        value: priority,
                        child: Text(priority),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() => _priority = value!);
                },
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.calendar_month),
                  title: const Text('Due Date'),
                  subtitle: Text(DateFormat('dd MMM yyyy').format(_dueDate)),
                  onTap: _selectDate,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _loading ? null : _saveTask,
                child: _loading
                    ? const CircularProgressIndicator()
                    : const Text('Save Task'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

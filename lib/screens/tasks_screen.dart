import 'package:flutter/material.dart';

import '../models/task_model.dart';
import '../services/task_service.dart';
import '../widgets/task_card.dart';
import 'add_task_screen.dart';
import 'task_details_screen.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final _service = TaskService();

  late final Stream<List<TaskModel>> _tasks;

  String _search = '';
  String _filter = 'All';

  String _sortBy = 'Due Date';

  int _priorityRank(String priority) {
    switch (priority) {
      case 'High':
        return 3;
      case 'Medium':
        return 2;
      default:
        return 1;
    }
  }

  @override
  void initState() {
    super.initState();
    _tasks = _service.getTasks();
  }

  Future<void> _toggle(TaskModel task, bool value) async {
    try {
      await _service.toggleTask(task.id, value);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Unable to update task.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search tasks...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() => _search = value);
              },
            ),
          ),
          Wrap(
            spacing: 8,
            children: ['All', 'Pending', 'Completed']
                .map(
                  (filter) => ChoiceChip(
                    label: Text(filter),
                    selected: _filter == filter,
                    onSelected: (_) {
                      setState(() => _filter = filter);
                    },
                  ),
                )
                .toList(),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text('Sort by: '),
                DropdownButton<String>(
                  value: _sortBy,
                  items: ['Due Date', 'Priority', 'Title'].map((value) {
                    return DropdownMenuItem(value: value, child: Text(value));
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _sortBy = value);
                    }
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<TaskModel>>(
              stream: _tasks,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Unable to load tasks.'));
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final tasks = snapshot.data!.where((task) {
                  final query = _search.toLowerCase();

                  final matchesSearch =
                      task.title.toLowerCase().contains(query) ||
                      task.course.toLowerCase().contains(query);

                  final matchesFilter =
                      _filter == 'All' ||
                      (_filter == 'Completed' && task.isCompleted) ||
                      (_filter == 'Pending' && !task.isCompleted);

                  return matchesSearch && matchesFilter;
                }).toList();

                tasks.sort((a, b) {
                  if (_sortBy == 'Priority') {
                    final result = _priorityRank(b.priority)
                        .compareTo(_priorityRank(a.priority));

                    return result == 0
                        ? a.dueDate.compareTo(b.dueDate)
                        : result;
                  }

                  if (_sortBy == 'Title') {
                    return a.title.toLowerCase().compareTo(
                      b.title.toLowerCase(),
                    );
                  }

                  return a.dueDate.compareTo(b.dueDate);
                });

                if (tasks.isEmpty) {
                  return const Center(child: Text('No tasks found.'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];

                    return TaskCard(
                      task: task,
                      onChanged: (value) async {
                        if (value != null) {
                          await _toggle(task, value);
                        }
                      },
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TaskDetailsScreen(task: task),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTaskScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

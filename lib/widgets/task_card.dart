import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task_model.dart';

class TaskCard extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onTap;
  final ValueChanged<bool?> onChanged;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onChanged,
  });

  Color get priorityColor {
    switch (task.priority) {
      case 'High':
        return Colors.red;
      case 'Medium':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        leading: Checkbox(value: task.isCompleted, onChanged: onChanged),
        title: Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(
          '${task.course}\n'
          '${DateFormat('dd MMM yyyy').format(task.dueDate)}',
        ),
        isThreeLine: true,
        trailing: Chip(
          label: Text(
            task.priority,
            style: TextStyle(color: priorityColor, fontSize: 12),
          ),
        ),
      ),
    );
  }
}

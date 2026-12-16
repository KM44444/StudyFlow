import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../models/task_model.dart';
import '../services/task_service.dart';
import 'task_details_screen.dart';
import 'holidays_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  CalendarFormat _format = CalendarFormat.month;

  late final Stream<List<TaskModel>> _tasks;

  @override
  void initState() {
    super.initState();
    _tasks = TaskService().getTasks();
  }

  List<TaskModel> _tasksForDay(DateTime day, List<TaskModel> tasks) {
    return tasks.where((task) {
      return isSameDay(task.dueDate, day);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<List<TaskModel>>(
        stream: _tasks,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load calendar.'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final tasks = snapshot.data!;

          final selectedTasks = _tasksForDay(_selectedDay, tasks);

          return Column(
            children: [
              TableCalendar<TaskModel>(
                firstDay: DateTime(2000),
                lastDay: DateTime(2100),
                focusedDay: _focusedDay,
                calendarFormat: _format,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                eventLoader: (day) => _tasksForDay(day, tasks),
                onDaySelected: (selected, focused) {
                  setState(() {
                    _selectedDay = selected;
                    _focusedDay = focused;
                  });
                },
                onFormatChanged: (format) {
                  setState(() => _format = format);
                },
                onPageChanged: (focused) {
                  _focusedDay = focused;
                },
              ),
              const Divider(),
              TextButton.icon(
                icon: const Icon(Icons.event),
                label: const Text('Public Holidays'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HolidaysScreen()),
                  );
                },
              ),
              Expanded(
                child: selectedTasks.isEmpty
                    ? const Center(child: Text('No tasks for this day.'))
                    : ListView.builder(
                        itemCount: selectedTasks.length,
                        itemBuilder: (context, index) {
                          final task = selectedTasks[index];

                          return Card(
                            child: ListTile(
                              leading: Icon(
                                task.isCompleted
                                    ? Icons.check_circle
                                    : Icons.assignment,
                              ),
                              title: Text(task.title),
                              subtitle: Text(task.course),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        TaskDetailsScreen(task: task),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

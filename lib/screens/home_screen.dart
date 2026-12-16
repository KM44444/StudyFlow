import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/task_model.dart';
import '../services/task_service.dart';
import '../widgets/statistic_card.dart';

import 'tasks_screen.dart';
import 'courses_screen.dart';
import 'calendar_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  late final Stream<List<TaskModel>> _tasks;

  @override
  void initState() {
    super.initState();
    _tasks = TaskService().getTasks();
  }

  Widget _dashboard() {
    final user = FirebaseAuth.instance.currentUser;

    return StreamBuilder<List<TaskModel>>(
      stream: _tasks,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Unable to load statistics.'));
        }

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final tasks = snapshot.data!;

        final total = tasks.length;

        final completed = tasks.where((task) => task.isCompleted).length;

        final pending = total - completed;

        final now = DateTime.now();

        final today = DateTime(now.year, now.month, now.day);

        final overdue = tasks.where((task) {
          return !task.isCompleted && task.dueDate.isBefore(today);
        }).length;

        final progress = total == 0 ? 0.0 : completed / total;

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Hello, ${user?.displayName ?? 'Student'}!',
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Organize. Focus. Achieve.'),
            const SizedBox(height: 24),

            Card(
              color: const Color(0xFF4F46E5),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Study Progress',
                      style: TextStyle(color: Colors.white, fontSize: 22),
                    ),
                    const SizedBox(height: 16),
                    LinearProgressIndicator(
                      value: progress,
                      color: Colors.white,
                      backgroundColor: Colors.white30,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${(progress * 100).toStringAsFixed(0)}% Completed',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            StatisticCard(
              title: 'Total Tasks',
              value: total,
              icon: Icons.assignment,
              color: Colors.indigo,
            ),

            StatisticCard(
              title: 'Completed',
              value: completed,
              icon: Icons.check_circle,
              color: Colors.green,
            ),

            StatisticCard(
              title: 'Pending',
              value: pending,
              icon: Icons.pending_actions,
              color: Colors.orange,
            ),

            StatisticCard(
              title: 'Overdue',
              value: overdue,
              icon: Icons.warning_amber,
              color: Colors.red,
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: () {
                setState(() => _selectedIndex = 1);
              },
              icon: const Icon(Icons.assignment),
              label: const Text('Manage Tasks'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _dashboard(),
      const TasksScreen(),
      const CoursesScreen(),
      const CalendarScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      appBar: _selectedIndex == 4
          ? null
          : AppBar(title: const Text('StudyFlow'), centerTitle: true),
      body: pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            label: 'Tasks',
          ),
          NavigationDestination(
            icon: Icon(Icons.book_outlined),
            label: 'Courses',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month),
            label: 'Calendar',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

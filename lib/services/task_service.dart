import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/task_model.dart';
import '../utils/notification_helper.dart';

class TaskService {
  final _db = FirebaseFirestore.instance;

  String get userId => FirebaseAuth.instance.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get _tasks =>
      _db.collection('tasks');

  Stream<List<TaskModel>> getTasks() {
    return _tasks.where('userId', isEqualTo: userId).snapshots().map((
      snapshot,
    ) {
      final tasks = snapshot.docs.map((doc) {
        return TaskModel.fromMap(doc.id, doc.data());
      }).toList();

      tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));

      return tasks;
    });
  }

  Future<void> _handleNotification(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      debugPrint('Notification error: $e');
    }
  }

  Future<void> addTask(TaskModel task) async {
    final doc = await _tasks.add(task.toMap());

    final savedTask = TaskModel.fromMap(doc.id, task.toMap());

    await _handleNotification(() => NotificationHelper.scheduleTask(savedTask));
  }

  Future<void> updateTask(TaskModel task) async {
    await _tasks.doc(task.id).update(task.toMap());

    await _handleNotification(() => NotificationHelper.scheduleTask(task));
  }

  Future<void> deleteTask(String id) async {
    await _tasks.doc(id).delete();

    await _handleNotification(() => NotificationHelper.cancelTask(id));
  }

  Future<void> toggleTask(String id, bool completed) async {
    await _tasks.doc(id).update({'isCompleted': completed});

    await _handleNotification(() async {
      if (completed) {
        await NotificationHelper.cancelTask(id);
      } else {
        final doc = await _tasks.doc(id).get();

        if (doc.exists && doc.data() != null) {
          final task = TaskModel.fromMap(doc.id, doc.data()!);

          await NotificationHelper.scheduleTask(task);
        }
      }
    });
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/task_model.dart';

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

  Future<void> addTask(TaskModel task) async {
    await _tasks.add(task.toMap());
  }

  Future<void> updateTask(TaskModel task) async {
    await _tasks.doc(task.id).update(task.toMap());
  }

  Future<void> deleteTask(String id) async {
    await _tasks.doc(id).delete();
  }

  Future<void> toggleTask(String id, bool completed) async {
    await _tasks.doc(id).update({'isCompleted': completed});
  }
}

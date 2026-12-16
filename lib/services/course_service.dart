import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/course_model.dart';

class CourseService {
  final _db = FirebaseFirestore.instance;

  String get userId => FirebaseAuth.instance.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get _courses =>
      _db.collection('courses');

  Stream<List<CourseModel>> getCourses() {
    return _courses.where('userId', isEqualTo: userId).snapshots().map((
      snapshot,
    ) {
      final courses = snapshot.docs.map((doc) {
        return CourseModel.fromMap(doc.id, doc.data());
      }).toList();

      courses.sort((a, b) => a.name.compareTo(b.name));

      return courses;
    });
  }

  Future<void> addCourse(CourseModel course) async {
    await _courses.add(course.toMap());
  }

  Future<void> updateCourse(CourseModel course) async {
    await _courses.doc(course.id).update(course.toMap());
  }

  Future<void> deleteCourse(String id) async {
    await _courses.doc(id).delete();
  }
}

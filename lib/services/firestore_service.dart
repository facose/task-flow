import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/project.dart';
import '../models/task.dart';

class FirestoreService {
  final _db = FirebaseFirestore.instance;

  // Proyectos
  Stream<List<Project>> listenProjects() {
    return _db.collection('projects').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Project.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  Future<void> addProject(Project project) async {
    await _db.collection('projects').add(project.toMap());
  }

  Future<void> updateProject(Project project) async {
    await _db.collection('projects').doc(project.id).update(project.toMap());
  }

  Future<void> deleteProject(String id) async {
    await _db.collection('projects').doc(id).delete();
  }

  // Tareas
  Stream<List<TaskModel>> listenTasks(String projectId) {
    return _db
        .collection('projects')
        .doc(projectId)
        .collection('tasks')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => TaskModel.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  Future<void> addTask(TaskModel task) async {
    await _db
        .collection('projects')
        .doc(task.projectId)
        .collection('tasks')
        .add(task.toMap());
  }

  Future<void> updateTask(TaskModel task) async {
    await _db
        .collection('projects')
        .doc(task.projectId)
        .collection('tasks')
        .doc(task.id)
        .update(task.toMap());
  }

  Future<void> deleteTask(TaskModel task) async {
    await _db
        .collection('projects')
        .doc(task.projectId)
        .collection('tasks')
        .doc(task.id)
        .delete();
  }
}

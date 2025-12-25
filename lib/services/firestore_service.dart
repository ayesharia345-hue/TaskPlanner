import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task.dart';

class FirestoreService {
  // Firestore instance
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Collection name
  final String _collection = 'tasks';

  /// ADD TASK
  /// Uses task.id as document ID (VERY IMPORTANT)
  Future<void> addTask(Task task) async {
    await _db
        .collection(_collection)
        .doc(task.id) // 🔴 controlled ID
        .set(task.toMap());
  }

  /// GET TASKS (REALTIME STREAM)
  Stream<List<Task>> getTasks() {
    return _db
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Task.fromMap(
          doc.id,
          doc.data() as Map<String, dynamic>,
        );
      }).toList();
    });
  }

  /// UPDATE TASK STATUS (CHECKBOX)
  Future<void> updateTaskStatus(String id, bool isCompleted) async {
    await _db
        .collection(_collection)
        .doc(id)
        .update({'isCompleted': isCompleted});
  }

  /// DELETE TASK
  Future<void> deleteTask(String id) async {
    await _db
        .collection(_collection)
        .doc(id)
        .delete();
  }
}

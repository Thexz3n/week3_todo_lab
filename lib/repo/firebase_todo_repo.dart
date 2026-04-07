import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/todo_model.dart';
import 'i_todo_repo.dart';

class FirebaseTodoRepo implements ITodoRepo {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  @override
  Future<List<Todo>> getTodos() async {
    // 2. Fetch the 'todos' collection, sorted by time
    QuerySnapshot snapshot = await _db
        .collection('todos')
        .orderBy('createdAt')
        .get();
    // 3. Convert raw docs into Todo objects
    return snapshot.docs.map((doc) {
      return Todo.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
    }).toList();
  }

  @override
  Future<void> addTodo(String title) async {
    await _db.collection('todos').add({
      'title': title,
      'isCompleted': false,
      'createdAt':
          FieldValue.serverTimestamp(), // Let the server set the exact time!
    });
  }

  @override
  Future<void> updateTodo(String id, bool isCompleted) async {
    await _db.collection('todos').doc(id).update({
      'isCompleted': isCompleted,
    });
  }

  @override
  Future<void> deleteTodo(String id) async {
    await _db.collection('todos').doc(id).delete();
  }
}

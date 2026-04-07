import '../models/todo_model.dart';
abstract class ITodoRepo {
  Future<void> addTodo(String title);
  Future<void> deleteTodo(String id);
  Future<void> updateTodo(String id, bool isCompleted);
  Future<List<Todo>> getTodos();
}
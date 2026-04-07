import 'package:flutter/material.dart';
import '../models/todo_model.dart';
import '../repo/i_todo_repo.dart';

class TodoViewModel extends ChangeNotifier {
  final ITodoRepo _repository;
  TodoViewModel(this._repository) {
    fetchTodos(); // Load data automatically when ViewModel is created
  }
  // --- STATE VARIABLES ---
  List<Todo> _todos = [];
  bool _isLoading = false;
  String? _errorMessage;
  // --- PUBLIC GETTERS FOR THE UI ---
  List<Todo> get todos => _todos;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  // --- ACTIONS ---
  Future<void> fetchTodos() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners(); // Show loading spinner
    try {
      _todos = await _repository.getTodos();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners(); // Hide spinner, show data
    }
  }

  Future<void> addNewTodo(String title) async {
    if (title.isEmpty) return; // Prevent empty tasks
    
    // Create a temporary todo to show immediately
    final tempTodo = Todo(id: '', title: title, isCompleted: false);
    _todos.add(tempTodo);
    notifyListeners(); // Show the new task immediately
    
    // Save to Firebase in the background
    try {
      await _repository.addTodo(title);
      // Fetch to get the actual Firebase-generated ID
      await fetchTodos();
    } catch (e) {
      // If it fails, remove the temporary todo
      _todos.remove(tempTodo);
      _errorMessage = 'Failed to add task: $e';
      notifyListeners();
    }
  }

  Future<void> updateTodo(String id, bool isCompleted) async {
    // Find and update the todo immediately
    final todoIndex = _todos.indexWhere((todo) => todo.id == id);
    if (todoIndex == -1) return;
    
    // Create updated todo with new completion status
    final updatedTodo = Todo(
      id: _todos[todoIndex].id,
      title: _todos[todoIndex].title,
      isCompleted: isCompleted,
    );
    
    _todos[todoIndex] = updatedTodo;
    notifyListeners(); // Show the change immediately
    
    // Update in Firebase in the background
    try {
      await _repository.updateTodo(id, isCompleted);
    } catch (e) {
      // If it fails, revert the change
      _todos[todoIndex] = Todo(
        id: _todos[todoIndex].id,
        title: _todos[todoIndex].title,
        isCompleted: !isCompleted,
      );
      _errorMessage = 'Failed to update task: $e';
      notifyListeners();
    }
  }

  Future<void> deleteTodo(String id) async {
    // Remove from local list immediately
    final todoToDelete = _todos.firstWhere((todo) => todo.id == id);
    _todos.remove(todoToDelete);
    notifyListeners(); // Show the change immediately
    
    // Delete from Firebase in the background
    try {
      await _repository.deleteTodo(id);
    } catch (e) {
      // If it fails, add it back
      _todos.add(todoToDelete);
      _errorMessage = 'Failed to delete task: $e';
      notifyListeners();
    }
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/todo_view_model.dart';

class TodoScreen extends StatelessWidget {
  // Controller to read what the user types
  final TextEditingController _textController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    // Watch the ViewModel. If notifyListeners() is called, this widget rebuilds!
    final viewModel = context.watch<TodoViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Guided MVVM Todo List'),
        backgroundColor: Colors.blueAccent,
      ),
      body: Column(
        children: [
          _buildInputSection(viewModel),
          Expanded(child: _buildTodoList(viewModel)),
        ],
      ),
    );
  }

  // UI Part 1: The Text Field & Add Button
  Widget _buildInputSection(TodoViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _textController,
              decoration: InputDecoration(
                hintText: 'Add a new todo...',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          SizedBox(width: 10),
          ElevatedButton(
            onPressed: () {
              // Tell ViewModel to do the work!
              viewModel.addNewTodo(_textController.text);
              _textController.clear(); // Clear the text field
            },
            child: Icon(Icons.add),
          ),
        ],
      ),
    );
  }

  // UI Part 2: The List of Tasks
  Widget _buildTodoList(TodoViewModel viewModel) {
    // 1. Handle Loading State
    if (viewModel.isLoading) return Center(child: CircularProgressIndicator());

    // 2. Handle Error State
    if (viewModel.errorMessage != null)
      return Center(
        child: Text(
          viewModel.errorMessage!,
          style: TextStyle(color: Colors.red),
        ),
      );

    // 3. Handle Empty State
    if (viewModel.todos.isEmpty)
      return Center(child: Text('No tasks yet. Add one!'));

    // 4. Handle Success State
    return ListView.builder(
      itemCount: viewModel.todos.length,
      itemBuilder: (context, index) {
        final todo = viewModel.todos[index];
        return Card(
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: Checkbox(
              value: todo.isCompleted,
              onChanged: (val) {
                // Ask ViewModel to toggle
                viewModel.updateTodo(todo.id, val ?? false);
              },
            ),
            title: Text(
              todo.title,
              style: TextStyle(
                decoration: todo.isCompleted
                    ? TextDecoration.lineThrough
                    : null, // Cross out if done!
              ),
            ),

            trailing: IconButton(
              icon: Icon(Icons.delete, color: Colors.redAccent),
              onPressed: () =>
                  viewModel.deleteTodo(todo.id), // Ask ViewModel to delete
            ),
          ),
        );
      },
    );
  }
}

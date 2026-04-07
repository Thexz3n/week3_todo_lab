import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'repo/i_todo_repo.dart';
import 'repo/firebase_todo_repo.dart';
import 'viewmodels/todo_view_model.dart';
import 'view/todo_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

    // 1. Create the Repository (data layer)
  ITodoRepo repo = FirebaseTodoRepo();
  runApp(ChangeNotifierProvider(create: (context) => TodoViewModel(repo) , child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home:  TodoScreen(),
    );
  }
}
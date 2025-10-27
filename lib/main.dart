import 'package:flutter/material.dart';
import 'notification_service.dart';
import 'todo_store.dart';
import 'local_llm.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ToDoStore.init(); // Initialize Hive storage
  await NotificationService.initialize(); // Start listening notifications
  runApp(const AutoDoApp());
}

class AutoDoApp extends StatelessWidget {
  const AutoDoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AutoDo',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const ToDoScreen(),
    );
  }
}

class ToDoScreen extends StatefulWidget {
  const ToDoScreen({super.key});

  @override
  State<ToDoScreen> createState() => _ToDoScreenState();
}

class _ToDoScreenState extends State<ToDoScreen> {
  final llm = LocalLLM();
  List<String> tasks = [];

  @override
  void initState() {
    super.initState();
    _loadTasks();
    NotificationService.onMessage.listen((msg) async {
      final result = await llm.inferTask(msg);
      if (result != "IGNORE") {
        await ToDoStore.addTask(result);
        _loadTasks();
      }
    });
  }

  void _loadTasks() {
    setState(() => tasks = ToDoStore.getTasks());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("AutoDo Tasks")),
      body: tasks.isEmpty
          ? const Center(child: Text("No tasks yet"))
          : ListView.builder(
              itemCount: tasks.length,
              itemBuilder: (c, i) => ListTile(
                title: Text(tasks[i]),
              ),
            ),
    );
  }
}

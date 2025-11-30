import 'package:flutter/material.dart';
import 'package:autodo/ui/theme.dart';
import 'package:autodo/ui/home_screen.dart';
import 'package:autodo/todo_store.dart';
import 'package:autodo/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await ToDoStore.init();
  
  // Initialize Notification Service
  await NotificationService.initialize();

  runApp(const AutoDoApp());
}

class AutoDoApp extends StatelessWidget {
  const AutoDoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AutoDo AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const HomeScreen(),
    );
  }
}

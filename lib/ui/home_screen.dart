import 'package:flutter/material.dart';
import 'package:autodo/todo_store.dart';
import 'package:autodo/notification_service.dart';
import 'package:autodo/local_llm.dart';
import 'package:autodo/ui/theme.dart';
import 'package:autodo/ui/widgets/task_card.dart';
import 'dart:ui';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<String> tasks = [];
  bool isProcessing = false;
  String? currentProcessingMessage;

  @override
  void initState() {
    super.initState();
    _loadTasks();
    _listenToNotifications();
  }

  void _loadTasks() {
    setState(() {
      tasks = ToDoStore.getTasks();
    });
  }

  void _listenToNotifications() {
    NotificationService.onMessage.listen((message) async {
      setState(() {
        isProcessing = true;
        currentProcessingMessage = "Analyzing: ${message.length > 20 ? message.substring(0, 20) + '...' : message}";
      });

      final task = await LocalLLM().inferTask(message);
      print("HomeScreen: Received task from LLM: $task");

      if (task.toUpperCase() != "IGNORE" && !task.startsWith("Error")) {
        await ToDoStore.addTask(task);
        _loadTasks();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("New Task Added!"),
              backgroundColor: AppTheme.primary,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        }
      } else if (task.startsWith("Error")) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(task),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        }
      }

      if (mounted) {
        setState(() {
          isProcessing = false;
          currentProcessingMessage = null;
        });
      }
    });
  }

  void _showSettingsDialog() {
    final TextEditingController _controller = TextEditingController(text: LocalLLM().apiUrl);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text("Settings", style: TextStyle(color: AppTheme.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _controller,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: InputDecoration(
                labelText: "Ollama API URL",
                labelStyle: const TextStyle(color: AppTheme.textSecondary),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppTheme.textSecondary.withOpacity(0.3)),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: AppTheme.primary),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
            onPressed: () {
              LocalLLM().setApiUrl(_controller.text);
              Navigator.pop(context);
            },
            child: const Text("Save", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("AutoDo AI"),
        actions: [
          IconButton(
            icon: const Icon(Icons.bug_report, color: AppTheme.textPrimary),
            onPressed: () {
              NotificationService.simulateMessage("Buy milk");
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Simulated 'Buy milk'")),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: AppTheme.textPrimary),
            onPressed: _showSettingsDialog,
          ),
        ],
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(color: Colors.transparent),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.background,
              Color(0xFF1E1B4B), // Deep Indigo
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isProcessing)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.surface.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.accent.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppTheme.accent,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          currentProcessingMessage ?? "Processing...",
                          style: TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ),
              Expanded(
                child: tasks.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.auto_awesome, size: 64, color: AppTheme.textSecondary.withOpacity(0.5)),
                            const SizedBox(height: 16),
                            Text(
                              "No tasks yet",
                              style: TextStyle(color: AppTheme.textSecondary, fontSize: 18),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Waiting for WhatsApp messages...",
                              style: TextStyle(color: AppTheme.textSecondary.withOpacity(0.7)),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(top: 16, bottom: 80),
                        itemCount: tasks.length,
                        itemBuilder: (context, index) {
                          // Show newest first
                          final reverseIndex = tasks.length - 1 - index;
                          final task = tasks[reverseIndex];
                          return TaskCard(
                            task: task,
                            onDelete: () async {
                              await ToDoStore.removeTask(reverseIndex);
                              _loadTasks();
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("Task Completed!")),
                                );
                              }
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

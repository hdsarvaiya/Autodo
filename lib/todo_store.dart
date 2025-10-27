import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

class ToDoStore {
  static late Box box;

  static Future<void> init() async {
    await Hive.initFlutter();
    box = await Hive.openBox('tasks');
  }

  static Future<void> addTask(String task) async {
    await box.add(task);
  }

  static List<String> getTasks() {
    return box.values.cast<String>().toList();
  }
}

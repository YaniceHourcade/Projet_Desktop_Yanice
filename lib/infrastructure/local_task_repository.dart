import 'dart:convert';

import 'package:projet_desktop_yanice/domain/entities/task.dart';
import 'package:projet_desktop_yanice/domain/repositories/task_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';


class LocalTaskRepository implements TaskRepository {
  static const String _tasksKey = 'tasks';

  @override
  Future<List<Task>> getTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final tasksJson = prefs.getString(_tasksKey);

    if (tasksJson == null) {
      return [];
    }

    final List<dynamic> decodedTasks = jsonDecode(tasksJson);

    return decodedTasks
        .map((taskJson) => Task.fromJson(taskJson as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveTasks(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();

    final tasksJson = jsonEncode(
      tasks.map((task) => task.toJson()).toList(),
    );

    await prefs.setString(_tasksKey, tasksJson);
  }

  @override
  Future<void> addTask(Task task) async {
    final tasks = await getTasks();
    tasks.add(task);
    await saveTasks(tasks);
  }

  @override
  Future<void> updateTask(Task task) async {
    final tasks = await getTasks();

    final updatedTasks = tasks.map((currentTask) {
      if (currentTask.id == task.id) {
        return task;
      }

      return currentTask;
    }).toList();

    await saveTasks(updatedTasks);
  }

  @override
  Future<void> deleteTask(String taskId) async {
    final tasks = await getTasks();

    final updatedTasks = tasks.where((task) => task.id != taskId).toList();

    await saveTasks(updatedTasks);
  }
}
import 'package:projet_desktop_yanice/domain/entities/task.dart';

abstract class TaskRepository {
  Future<List<Task>> getTasks();

  Future<void> saveTasks(List<Task> tasks);

  Future<void> addTask(Task task);

  Future<void> updateTask(Task task);

  Future<void> deleteTask(String taskId);
}
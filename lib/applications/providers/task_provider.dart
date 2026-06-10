import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:projet_desktop_yanice/domain/entities/task.dart';
import 'package:projet_desktop_yanice/domain/entities/task_priority.dart';
import 'package:projet_desktop_yanice/domain/entities/task_status.dart';
import 'package:projet_desktop_yanice/domain/repositories/task_repository.dart';
import 'package:projet_desktop_yanice/infrastructure/local_task_repository.dart';


final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return LocalTaskRepository();
});

final taskProvider = StateNotifierProvider<TaskNotifier, List<Task>>((ref) {
  final repository = ref.watch(taskRepositoryProvider);
  return TaskNotifier(repository);
});

class TaskNotifier extends StateNotifier<List<Task>> {
  TaskNotifier(this.repository) : super([]) {
    loadTasks();
  }

  final TaskRepository repository;

  Future<void> loadTasks() async {
    state = await repository.getTasks();
  }

  Future<void> addTask({
    required String title,
    String? description,
    TaskPriority priority = TaskPriority.medium,
    TaskStatus status = TaskStatus.todo,
    DateTime? dueDate,
    String? projectId,
  }) async {
    final task = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: description,
      priority: priority,
      status: status,
      dueDate: dueDate,
      projectId: projectId,
      createdAt: DateTime.now(),
    );

    final updatedTasks = [...state, task];
    state = updatedTasks;

    await repository.saveTasks(updatedTasks);
  }

  Future<void> deleteTask(String taskId) async {
    final updatedTasks = state.where((task) => task.id != taskId).toList();
    state = updatedTasks;

    await repository.saveTasks(updatedTasks);
  }

  Future<void> updateTask(Task updatedTask) async {
    final updatedTasks = state.map((task) {
      if (task.id == updatedTask.id) {
        return updatedTask;
      }

      return task;
    }).toList();

    state = updatedTasks;

    await repository.saveTasks(updatedTasks);
  }
}
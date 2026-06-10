import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:projet_desktop_yanice/applications/providers/task_provider.dart';
import 'package:projet_desktop_yanice/presentation/widgets/task_list_view.dart';

class TodayPage extends ConsumerWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(taskProvider);
    final now = DateTime.now();

    final todayTasks = tasks.where((task) {
      final dueDate = task.dueDate;

      if (dueDate == null) {
        return false;
      }

      return dueDate.year == now.year &&
          dueDate.month == now.month &&
          dueDate.day == now.day;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Aujourd'hui"),
      ),
      body: TaskListView(
        tasks: todayTasks,
        emptyMessage: "Aucune tâche prévue aujourd'hui.",
      ),
    );
  }
}
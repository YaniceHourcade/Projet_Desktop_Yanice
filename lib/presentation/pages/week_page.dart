import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:projet_desktop_yanice/applications/providers/task_provider.dart';
import 'package:projet_desktop_yanice/presentation/widgets/task_list_view.dart';

class WeekPage extends ConsumerWidget {
  const WeekPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(taskProvider);
    final now = DateTime.now();

    final startOfWeek = DateTime(
      now.year,
      now.month,
      now.day - now.weekday + 1,
    );

    final endOfWeek = startOfWeek.add(const Duration(days: 7));

    final weekTasks = tasks.where((task) {
      final dueDate = task.dueDate;

      if (dueDate == null) {
        return false;
      }

      final dateOnly = DateTime(
        dueDate.year,
        dueDate.month,
        dueDate.day,
      );

      return dateOnly.isAtSameMomentAs(startOfWeek) ||
          dateOnly.isAfter(startOfWeek) && dateOnly.isBefore(endOfWeek);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cette semaine'),
      ),
      body: TaskListView(
        tasks: weekTasks,
        emptyMessage: 'Aucune tâche prévue cette semaine.',
      ),
    );
  }
}
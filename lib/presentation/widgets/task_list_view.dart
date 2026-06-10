import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:projet_desktop_yanice/applications/providers/search_provider.dart';
import 'package:projet_desktop_yanice/applications/providers/task_provider.dart';
import 'package:projet_desktop_yanice/domain/entities/task.dart';
import 'package:projet_desktop_yanice/domain/entities/task_priority.dart';
import 'package:projet_desktop_yanice/domain/entities/task_status.dart';

class TaskListView extends ConsumerWidget {
  const TaskListView({
    super.key,
    required this.tasks,
    this.emptyMessage = 'Aucune tâche à afficher.',
  });

  final List<Task> tasks;
  final String emptyMessage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSearchVisible = ref.watch(searchVisibleProvider);
    final searchQuery = ref.watch(searchQueryProvider).toLowerCase();

    final filteredTasks = tasks.where((task) {
      final title = task.title.toLowerCase();
      final description = task.description?.toLowerCase() ?? '';

      return title.contains(searchQuery) || description.contains(searchQuery);
    }).toList();

    return Column(
      children: [
        if (isSearchVisible)
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Rechercher une tâche',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                ref.read(searchQueryProvider.notifier).state = value;
              },
            ),
          ),
        Expanded(
          child: filteredTasks.isEmpty
              ? Center(
                  child: Text(
                    searchQuery.isEmpty
                        ? emptyMessage
                        : 'Aucune tâche trouvée.',
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(24),
                  itemCount: filteredTasks.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    return TaskListCard(task: filteredTasks[index]);
                  },
                ),
        ),
      ],
    );
  }
}

class TaskListCard extends ConsumerWidget {
  const TaskListCard({
    super.key,
    required this.task,
  });

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: ListTile(
        leading: Icon(
          _getStatusIcon(task.status),
          color: _getPriorityColor(task.priority),
        ),
        title: Text(task.title),
        subtitle: Text(
          [
            task.description,
            'Priorité : ${task.priority.label}',
            'Statut : ${task.status.label}',
            if (task.dueDate != null)
              'Échéance : ${_formatDate(task.dueDate!)}',
          ].whereType<String>().join('\n'),
        ),
        isThreeLine: true,
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: () {
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Supprimer la tâche'),
                content: Text(
                  'Voulez-vous vraiment supprimer "${task.title}" ?',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Annuler'),
                  ),
                  FilledButton(
                    onPressed: () {
                      ref.read(taskProvider.notifier).deleteTask(task.id);
                      Navigator.of(context).pop();
                    },
                    child: const Text('Supprimer'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;

    return '$day/$month/$year';
  }

  IconData _getStatusIcon(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return Icons.radio_button_unchecked;
      case TaskStatus.inProgress:
        return Icons.pending;
      case TaskStatus.done:
        return Icons.check_circle;
    }
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return Colors.green;
      case TaskPriority.medium:
        return Colors.blue;
      case TaskPriority.high:
        return Colors.orange;
      case TaskPriority.urgent:
        return Colors.red;
    }
  }
}
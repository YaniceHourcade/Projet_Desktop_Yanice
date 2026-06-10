import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:projet_desktop_yanice/applications/providers/project_provider.dart';
import 'package:projet_desktop_yanice/applications/providers/search_provider.dart';
import 'package:projet_desktop_yanice/applications/providers/task_provider.dart';
import 'package:projet_desktop_yanice/domain/entities/project.dart';
import 'package:projet_desktop_yanice/domain/entities/task.dart';
import 'package:projet_desktop_yanice/domain/entities/task_priority.dart';
import 'package:projet_desktop_yanice/domain/entities/task_status.dart';

class ProjectsPage extends ConsumerStatefulWidget {
  const ProjectsPage({super.key});

  @override
  ConsumerState<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends ConsumerState<ProjectsPage> {
  @override
  Widget build(BuildContext context) {
    final projects = ref.watch(projectProvider);
    final tasks = ref.watch(taskProvider);
    final selectedProject = ref.watch(selectedProjectProvider);

    final selectedProjectTasks = selectedProject == null
        ? <Task>[]
        : tasks.where((task) => task.projectId == selectedProject.id).toList();

    return Row(
      children: [
        SizedBox(
          width: 320,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Projets'),
              actions: [
                IconButton(
                  tooltip: 'Nouveau projet',
                  icon: const Icon(Icons.add),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => const ProjectFormDialog(),
                    );
                  },
                ),
              ],
            ),
            body: projects.isEmpty
                ? const Center(
                    child: Text('Aucun projet pour le moment.'),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: projects.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final project = projects[index];

                      final projectTasksCount = tasks
                          .where((task) => task.projectId == project.id)
                          .length;

                      final isSelected = selectedProject?.id == project.id;

                      return Card(
                        color: isSelected
                            ? Theme.of(context).colorScheme.primaryContainer
                            : null,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Color(project.color),
                          ),
                          title: Text(project.name),
                          subtitle: Text('$projectTasksCount tâche(s)'),
                          selected: isSelected,
                          onTap: () {
                            ref.read(selectedProjectProvider.notifier).state =
                                project;
                          },
                        ),
                      );
                    },
                  ),
          ),
        ),
        const VerticalDivider(width: 1),
        Expanded(
          child: selectedProject == null
              ? const _NoProjectSelected()
              : ProjectDetailView(
                  project: selectedProject,
                  tasks: selectedProjectTasks,
                ),
        ),
      ],
    );
  }
}

class _NoProjectSelected extends StatelessWidget {
  const _NoProjectSelected();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Sélectionnez un projet pour voir ses tâches.'),
    );
  }
}

class ProjectDetailView extends ConsumerWidget {
  const ProjectDetailView({
    super.key,
    required this.project,
    required this.tasks,
  });

  final Project project;
  final List<Task> tasks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSearchVisible = ref.watch(searchVisibleProvider);
    final searchQuery = ref.watch(searchQueryProvider).toLowerCase();

    final filteredTasks = tasks.where((task) {
      final title = task.title.toLowerCase();
      final description = task.description?.toLowerCase() ?? '';

      return title.contains(searchQuery) || description.contains(searchQuery);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 8,
              backgroundColor: Color(project.color),
            ),
            const SizedBox(width: 12),
            Text(project.name),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FilledButton.icon(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => TaskFormDialog(
                    forcedProjectId: project.id,
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Nouvelle tâche'),
            ),
          ),
        ],
      ),
      body: Column(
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
                ? const Center(
                    child: Text('Aucune tâche trouvée.'),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(24),
                    itemCount: filteredTasks.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return TaskCard(task: filteredTasks[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class ProjectFormDialog extends ConsumerStatefulWidget {
  const ProjectFormDialog({super.key});

  @override
  ConsumerState<ProjectFormDialog> createState() => _ProjectFormDialogState();
}

class _ProjectFormDialogState extends ConsumerState<ProjectFormDialog> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();

  Color selectedColor = Colors.blue;

  final availableColors = const [
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.red,
    Colors.purple,
    Colors.teal,
  ];

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nouveau projet'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nom du projet',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Le nom du projet est obligatoire';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                children: availableColors.map((color) {
                  final isSelected = selectedColor == color;

                  return InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      setState(() {
                        selectedColor = color;
                      });
                    },
                    child: CircleAvatar(
                      backgroundColor: color,
                      child: isSelected
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () {
            if (!formKey.currentState!.validate()) {
              return;
            }

            ref.read(projectProvider.notifier).addProject(
                  name: nameController.text.trim(),
                  color: selectedColor,
                );

            Navigator.of(context).pop();
          },
          child: const Text('Créer'),
        ),
      ],
    );
  }
}

class TaskCard extends ConsumerWidget {
  const TaskCard({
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

class TaskFormDialog extends ConsumerStatefulWidget {
  const TaskFormDialog({
    super.key,
    this.forcedProjectId,
  });

  final String? forcedProjectId;

  @override
  ConsumerState<TaskFormDialog> createState() => _TaskFormDialogState();
}

class _TaskFormDialogState extends ConsumerState<TaskFormDialog> {
  final formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  TaskPriority selectedPriority = TaskPriority.medium;
  TaskStatus selectedStatus = TaskStatus.todo;
  String? selectedProjectId;
  DateTime? selectedDueDate;

  @override
  void initState() {
    super.initState();
    selectedProjectId = widget.forcedProjectId;
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final projects = ref.watch(projectProvider);
    final shouldShowProjectSelector = widget.forcedProjectId == null;

    return AlertDialog(
      title: const Text('Nouvelle tâche'),
      content: SizedBox(
        width: 500,
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Titre',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Le titre est obligatoire';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: () async {
                    final pickedDate = await showDatePicker(
                      context: context,
                      initialDate: selectedDueDate ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );

                    if (pickedDate != null) {
                      setState(() {
                        selectedDueDate = pickedDate;
                      });
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: "Date d'échéance",
                      border: OutlineInputBorder(),
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      selectedDueDate == null
                          ? 'Aucune date'
                          : _formatDate(selectedDueDate!),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (shouldShowProjectSelector) ...[
                  DropdownButtonFormField<String>(
                    value: selectedProjectId,
                    decoration: const InputDecoration(
                      labelText: 'Projet associé',
                      border: OutlineInputBorder(),
                    ),
                    items: projects.map((project) {
                      return DropdownMenuItem(
                        value: project.id,
                        child: Text(project.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedProjectId = value;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez sélectionner un projet';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                ],
                DropdownButtonFormField<TaskPriority>(
                  value: selectedPriority,
                  decoration: const InputDecoration(
                    labelText: 'Priorité',
                    border: OutlineInputBorder(),
                  ),
                  items: TaskPriority.values.map((priority) {
                    return DropdownMenuItem(
                      value: priority,
                      child: Text(priority.label),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedPriority = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<TaskStatus>(
                  value: selectedStatus,
                  decoration: const InputDecoration(
                    labelText: 'Statut',
                    border: OutlineInputBorder(),
                  ),
                  items: TaskStatus.values.map((status) {
                    return DropdownMenuItem(
                      value: status,
                      child: Text(status.label),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        selectedStatus = value;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: projects.isEmpty && shouldShowProjectSelector
              ? null
              : () {
                  if (!formKey.currentState!.validate()) {
                    return;
                  }

                  ref.read(taskProvider.notifier).addTask(
                        title: titleController.text.trim(),
                        description: descriptionController.text.trim().isEmpty
                            ? null
                            : descriptionController.text.trim(),
                        priority: selectedPriority,
                        status: selectedStatus,
                        dueDate: selectedDueDate,
                        projectId: selectedProjectId,
                      );

                  Navigator.of(context).pop();
                },
          child: const Text('Créer'),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;

    return '$day/$month/$year';
  }
}
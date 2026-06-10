import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:projet_desktop_yanice/applications/providers/task_provider.dart';
import 'package:projet_desktop_yanice/domain/entities/task.dart';
import 'package:projet_desktop_yanice/domain/repositories/task_repository.dart';

import 'task_provider_test.mocks.dart';

@GenerateMocks([TaskRepository])
void main() {
  test('TaskProvider ajoute une tâche et sauvegarde via le repository mocké',
      () async {
    final repository = MockTaskRepository();

    when(repository.getTasks()).thenAnswer((_) async => []);
    when(repository.saveTasks(any)).thenAnswer((_) async {});

    final container = ProviderContainer(
      overrides: [
        taskRepositoryProvider.overrideWithValue(repository),
      ],
    );

    addTearDown(container.dispose);

    await container.read(taskProvider.notifier).loadTasks();

    await container.read(taskProvider.notifier).addTask(
          title: 'Nouvelle tâche test',
          description: 'Créée depuis le test provider',
          projectId: 'project-1',
        );

    final tasks = container.read(taskProvider);

    expect(tasks.length, 1);
    expect(tasks.first.title, 'Nouvelle tâche test');
    expect(tasks.first.projectId, 'project-1');

    final capturedTasks = verify(
      repository.saveTasks(captureAny),
    ).captured.single as List<Task>;

    expect(capturedTasks.length, 1);
    expect(capturedTasks.first.title, 'Nouvelle tâche test');
  });
}
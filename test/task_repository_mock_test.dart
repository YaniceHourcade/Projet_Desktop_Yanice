import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:projet_desktop_yanice/domain/entities/task.dart';
import 'package:projet_desktop_yanice/domain/entities/task_priority.dart';
import 'package:projet_desktop_yanice/domain/entities/task_status.dart';
import 'package:projet_desktop_yanice/domain/repositories/task_repository.dart';

import 'task_repository_mock_test.mocks.dart';

@GenerateMocks([TaskRepository])
void main() {
  test('Repository mocké retourne une liste de tâches', () async {
    final repository = MockTaskRepository();

    final task = Task(
      id: '1',
      title: 'Tâche test',
      description: 'Description de test',
      priority: TaskPriority.high,
      status: TaskStatus.todo,
      dueDate: DateTime(2026, 1, 1),
      projectId: 'project-1',
      createdAt: DateTime(2026, 1, 1),
    );

    when(repository.getTasks()).thenAnswer((_) async => [task]);

    final result = await repository.getTasks();

    expect(result.length, 1);
    expect(result.first.title, 'Tâche test');
    expect(result.first.priority, TaskPriority.high);
    expect(result.first.projectId, 'project-1');

    verify(repository.getTasks()).called(1);
  });
}
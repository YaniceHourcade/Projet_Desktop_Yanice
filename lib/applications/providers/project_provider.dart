import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:projet_desktop_yanice/domain/entities/project.dart';
import 'package:projet_desktop_yanice/domain/repositories/project_repository.dart';
import 'package:projet_desktop_yanice/infrastructure/local_project_repository.dart';

final selectedProjectProvider = StateProvider<Project?>((ref) => null);

final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  return LocalProjectRepository();
});

final projectProvider = StateNotifierProvider<ProjectNotifier, List<Project>>((ref) {
  final repository = ref.watch(projectRepositoryProvider);
  return ProjectNotifier(repository);
});

class ProjectNotifier extends StateNotifier<List<Project>> {
  ProjectNotifier(this.repository) : super([]) {
    loadProjects();
  }

  final ProjectRepository repository;

  Future<void> loadProjects() async {
    state = await repository.getProjects();
  }

  Future<void> addProject({
    required String name,
    required Color color,
  }) async {
    final project = Project(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      color: color.toARGB32(),
    );

    final updatedProjects = [...state, project];
    state = updatedProjects;

    await repository.saveProjects(updatedProjects);
  }

  Future<void> updateProject(Project updatedProject) async {
    final updatedProjects = state.map((project) {
      if (project.id == updatedProject.id) {
        return updatedProject;
      }

      return project;
    }).toList();

    state = updatedProjects;
    await repository.saveProjects(updatedProjects);
  }

  Future<void> deleteProject(String projectId) async {
    final updatedProjects = state
        .where((project) => project.id != projectId)
        .toList();

    state = updatedProjects;
    await repository.saveProjects(updatedProjects);
  }
}
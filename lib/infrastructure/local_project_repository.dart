import 'dart:convert';

import 'package:projet_desktop_yanice/domain/entities/project.dart';
import 'package:projet_desktop_yanice/domain/repositories/project_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';


class LocalProjectRepository implements ProjectRepository {
  static const String _projectsKey = 'projects';

  @override
  Future<List<Project>> getProjects() async {
    final prefs = await SharedPreferences.getInstance();
    final projectsJson = prefs.getString(_projectsKey);

    if (projectsJson == null) {
      return [];
    }

    final List<dynamic> decodedProjects = jsonDecode(projectsJson);

    return decodedProjects
        .map(
          (projectJson) =>
              Project.fromJson(projectJson as Map<String, dynamic>),
        )
        .toList();
  }

  @override
  Future<void> saveProjects(List<Project> projects) async {
    final prefs = await SharedPreferences.getInstance();

    final projectsJson = jsonEncode(
      projects.map((project) => project.toJson()).toList(),
    );

    await prefs.setString(_projectsKey, projectsJson);
  }

  @override
  Future<void> addProject(Project project) async {
    final projects = await getProjects();
    projects.add(project);
    await saveProjects(projects);
  }

  @override
  Future<void> updateProject(Project project) async {
    final projects = await getProjects();

    final updatedProjects = projects.map((currentProject) {
      if (currentProject.id == project.id) {
        return project;
      }

      return currentProject;
    }).toList();

    await saveProjects(updatedProjects);
  }

  @override
  Future<void> deleteProject(String projectId) async {
    final projects = await getProjects();

    final updatedProjects = projects
        .where((project) => project.id != projectId)
        .toList();

    await saveProjects(updatedProjects);
  }
}
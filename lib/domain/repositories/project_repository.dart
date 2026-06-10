import 'package:projet_desktop_yanice/domain/entities/project.dart';

abstract class ProjectRepository {
  Future<List<Project>> getProjects();

  Future<void> saveProjects(List<Project> projects);

  Future<void> addProject(Project project);

  Future<void> updateProject(Project project);

  Future<void> deleteProject(String projectId);
}
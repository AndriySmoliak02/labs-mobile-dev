import 'package:lab_06/domain/remote_task.dart';

abstract interface class TaskRepository {
  Future<TaskFeed> fetchTasks();

  Future<void> saveTasks(List<RemoteTask> tasks);
}

class TaskFeed {
  TaskFeed({required List<RemoteTask> tasks, required this.isCached})
    : tasks = List<RemoteTask>.unmodifiable(tasks);

  final List<RemoteTask> tasks;
  final bool isCached;
}

class TaskRepositoryException implements Exception {
  const TaskRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

import 'package:lab_07/domain/remote_task.dart';

enum TaskStatus { initial, loading, loaded, failure }

class TaskState {
  TaskState({
    this.status = TaskStatus.initial,
    List<RemoteTask> tasks = const <RemoteTask>[],
    this.isCached = false,
    this.error,
  }) : tasks = List<RemoteTask>.unmodifiable(tasks);

  final TaskStatus status;
  final List<RemoteTask> tasks;
  final bool isCached;
  final String? error;

  TaskState copyWith({
    TaskStatus? status,
    List<RemoteTask>? tasks,
    bool? isCached,
    String? error,
    bool clearError = false,
  }) {
    return TaskState(
      status: status ?? this.status,
      tasks: tasks ?? this.tasks,
      isCached: isCached ?? this.isCached,
      error: clearError ? null : error ?? this.error,
    );
  }
}

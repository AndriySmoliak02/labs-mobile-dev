import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab_06/domain/remote_task.dart';
import 'package:lab_06/domain/task_repository.dart';
import 'package:lab_06/logic/tasks/task_state.dart';

class TaskCubit extends Cubit<TaskState> {
  TaskCubit(this._repository) : super(TaskState());

  final TaskRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: TaskStatus.loading, clearError: true));
    try {
      final feed = await _repository.fetchTasks();
      emit(
        TaskState(
          status: TaskStatus.loaded,
          tasks: feed.tasks,
          isCached: feed.isCached,
        ),
      );
    } on TaskRepositoryException catch (error) {
      emit(state.copyWith(status: TaskStatus.failure, error: error.message));
    }
  }

  Future<void> addTask(String title) async {
    final nextId =
        state.tasks.fold<int>(
          0,
          (largest, task) => task.id > largest ? task.id : largest,
        ) +
        1;
    await _save(<RemoteTask>[
      ...state.tasks,
      RemoteTask(id: nextId, title: title, completed: false),
    ]);
  }

  Future<void> updateTask(RemoteTask updated) async {
    final tasks = state.tasks
        .map((task) => task.id == updated.id ? updated : task)
        .toList();
    await _save(tasks);
  }

  Future<void> toggleTask(int id, bool completed) async {
    final tasks = state.tasks
        .map(
          (task) => task.id == id ? task.copyWith(completed: completed) : task,
        )
        .toList();
    await _save(tasks);
  }

  Future<void> deleteTask(int id) async {
    final tasks = state.tasks.where((task) => task.id != id).toList();
    await _save(tasks);
  }

  Future<void> _save(List<RemoteTask> tasks) async {
    try {
      await _repository.saveTasks(tasks);
      emit(TaskState(status: TaskStatus.loaded, tasks: tasks, isCached: true));
    } on TaskRepositoryException catch (error) {
      emit(state.copyWith(error: error.message));
    }
  }
}

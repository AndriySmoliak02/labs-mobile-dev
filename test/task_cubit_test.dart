import 'package:flutter_test/flutter_test.dart';
import 'package:lab_06/domain/remote_task.dart';
import 'package:lab_06/domain/task_repository.dart';
import 'package:lab_06/logic/tasks/task_cubit.dart';
import 'package:lab_06/logic/tasks/task_state.dart';

void main() {
  test('CRUD actions emit updated immutable state and persist it', () async {
    final repository = FakeTaskRepository();
    final cubit = TaskCubit(repository);

    await cubit.load();
    expect(cubit.state.status, TaskStatus.loaded);
    expect(cubit.state.tasks, hasLength(1));

    await cubit.addTask('New task');
    final created = cubit.state.tasks.last;
    expect(created.title, 'New task');
    expect(repository.saved, contains(created));

    await cubit.toggleTask(created.id, true);
    expect(cubit.state.tasks.last.completed, isTrue);

    await cubit.updateTask(created.copyWith(title: 'Updated task'));
    expect(cubit.state.tasks.last.title, 'Updated task');

    await cubit.deleteTask(created.id);
    expect(cubit.state.tasks, hasLength(1));
    await cubit.close();
  });
}

class FakeTaskRepository implements TaskRepository {
  List<RemoteTask> saved = <RemoteTask>[];

  @override
  Future<TaskFeed> fetchTasks() async => TaskFeed(
    tasks: const <RemoteTask>[
      RemoteTask(id: 1, title: 'Cached task', completed: false),
    ],
    isCached: true,
  );

  @override
  Future<void> saveTasks(List<RemoteTask> tasks) async {
    saved = List<RemoteTask>.unmodifiable(tasks);
  }
}

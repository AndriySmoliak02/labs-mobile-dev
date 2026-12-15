import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab_06/logic/tasks/task_cubit.dart';
import 'package:lab_06/logic/tasks/task_state.dart';
import 'package:lab_06/screens/widgets/task_tile.dart';
import 'package:material_ui/material_ui.dart';

class TaskListSection extends StatelessWidget {
  const TaskListSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TaskCubit, TaskState>(
      listenWhen: (previous, current) => current.error != previous.error,
      listener: (context, state) {
        if (state.error != null) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.error!)));
        }
      },
      builder: (context, state) {
        return Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Завдання',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          state.isCached
                              ? 'Локальний кеш'
                              : 'REST API · доступні офлайн',
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Оновити',
                    onPressed: () => context.read<TaskCubit>().load(),
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
            ),
            Expanded(child: _buildTasks(context, state)),
          ],
        );
      },
    );
  }

  Widget _buildTasks(BuildContext context, TaskState state) {
    if (state.status == TaskStatus.loading ||
        state.status == TaskStatus.initial) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.status == TaskStatus.failure) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(state.error ?? 'Не вдалося завантажити дані.'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => context.read<TaskCubit>().load(),
                child: const Text('Спробувати ще раз'),
              ),
            ],
          ),
        ),
      );
    }
    if (state.tasks.isEmpty) {
      return const Center(child: Text('Завдань поки немає.'));
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 360,
        mainAxisExtent: 220,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: state.tasks.length,
      itemBuilder: (context, index) => TaskTile(task: state.tasks[index]),
    );
  }
}

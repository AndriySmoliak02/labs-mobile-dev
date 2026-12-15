import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lab_06/domain/remote_task.dart';
import 'package:lab_06/logic/tasks/task_cubit.dart';
import 'package:lab_06/screens/widgets/task_editor_dialog.dart';
import 'package:material_ui/material_ui.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({required this.task, super.key});

  final RemoteTask task;

  Future<void> _edit(BuildContext context) async {
    final title = await showDialog<String>(
      context: context,
      builder: (_) => TaskEditorDialog(initialTitle: task.title),
    );
    if (title != null && context.mounted) {
      await context.read<TaskCubit>().updateTask(task.copyWith(title: title));
    }
  }

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Видалити завдання?'),
        content: Text('«${task.title}» буде видалено з локального списку.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Видалити'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<TaskCubit>().deleteTask(task.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                CircleAvatar(
                  backgroundColor: colors.primary.withValues(alpha: 0.1),
                  foregroundColor: colors.primary,
                  child: Icon(
                    task.completed ? Icons.task_alt : Icons.checklist_rounded,
                  ),
                ),
                const Spacer(),
                Checkbox(
                  value: task.completed,
                  onChanged: (value) {
                    context.read<TaskCubit>().toggleTask(
                      task.id,
                      value ?? false,
                    );
                  },
                ),
                PopupMenuButton<String>(
                  tooltip: 'Дії із завданням',
                  onSelected: (action) {
                    if (action == 'edit') _edit(context);
                    if (action == 'delete') _delete(context);
                  },
                  itemBuilder: (_) => const <PopupMenuEntry<String>>[
                    PopupMenuItem(value: 'edit', child: Text('Редагувати')),
                    PopupMenuItem(value: 'delete', child: Text('Видалити')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Завдання #${task.id}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Text(
                task.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Icon(
                  task.completed
                      ? Icons.check_circle_outline
                      : Icons.radio_button_unchecked,
                  size: 18,
                  color: colors.primary,
                ),
                const SizedBox(width: 8),
                Text(task.completed ? 'Виконано' : 'У процесі'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

class TaskEditorDialog extends StatelessWidget {
  const TaskEditorDialog({this.initialTitle, super.key});

  final String? initialTitle;

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    var title = initialTitle ?? '';
    return AlertDialog(
      title: Text(
        initialTitle == null ? 'Нове завдання' : 'Редагувати завдання',
      ),
      content: Form(
        key: formKey,
        child: TextFormField(
          initialValue: initialTitle,
          autofocus: true,
          maxLength: 100,
          decoration: const InputDecoration(labelText: 'Назва'),
          onSaved: (value) => title = value?.trim() ?? '',
          validator: (value) => value == null || value.trim().isEmpty
              ? 'Введіть назву завдання.'
              : null,
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Скасувати'),
        ),
        FilledButton(
          onPressed: () {
            if (!formKey.currentState!.validate()) return;
            formKey.currentState!.save();
            Navigator.pop(context, title);
          },
          child: const Text('Зберегти'),
        ),
      ],
    );
  }
}

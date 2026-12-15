class RemoteTask {
  const RemoteTask({
    required this.id,
    required this.title,
    required this.completed,
  });

  final int id;
  final String title;
  final bool completed;

  RemoteTask copyWith({String? title, bool? completed}) => RemoteTask(
    id: id,
    title: title ?? this.title,
    completed: completed ?? this.completed,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'title': title,
    'completed': completed,
  };

  factory RemoteTask.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final title = json['title'];
    final completed = json['completed'];
    if (id is! int || title is! String || completed is! bool) {
      throw const FormatException('Invalid task record.');
    }
    return RemoteTask(id: id, title: title, completed: completed);
  }
}

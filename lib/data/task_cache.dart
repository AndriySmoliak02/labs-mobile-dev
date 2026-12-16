import 'package:lab_07/domain/remote_task.dart';

abstract interface class TaskCache {
  Future<List<RemoteTask>?> read();

  Future<void> write(List<RemoteTask> tasks);
}

class TaskCacheException implements Exception {
  const TaskCacheException(this.message);

  final String message;

  @override
  String toString() => message;
}

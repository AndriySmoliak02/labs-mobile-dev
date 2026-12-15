import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:lab_07/data/task_cache.dart';
import 'package:lab_07/domain/remote_task.dart';
import 'package:lab_07/domain/task_repository.dart';

class HttpTaskRepository implements TaskRepository {
  HttpTaskRepository(this._client, this._cache);

  static final _endpoint = Uri.https(
    'jsonplaceholder.typicode.com',
    '/todos',
    <String, String>{'_limit': '12'},
  );

  final http.Client _client;
  final TaskCache _cache;

  @override
  Future<TaskFeed> fetchTasks() async {
    final List<RemoteTask> tasks;
    try {
      tasks = await _fetchRemoteTasks();
    } on TaskRepositoryException catch (error) {
      return _cachedOrThrow(error);
    } on http.ClientException {
      return _cachedOrThrow(
        const TaskRepositoryException('Не вдалося з’єднатися із сервером.'),
      );
    } on SocketException {
      return _cachedOrThrow(
        const TaskRepositoryException('Немає доступу до мережі.'),
      );
    } on TimeoutException {
      return _cachedOrThrow(
        const TaskRepositoryException('Час очікування відповіді минув.'),
      );
    } on FormatException {
      return _cachedOrThrow(
        const TaskRepositoryException('Сервер повернув некоректні дані.'),
      );
    }
    await saveTasks(tasks);
    return TaskFeed(tasks: tasks, isCached: false);
  }

  Future<List<RemoteTask>> _fetchRemoteTasks() async {
    final response = await _client
        .get(_endpoint)
        .timeout(const Duration(seconds: 10));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw TaskRepositoryException(
        'Сервер повернув помилку HTTP ${response.statusCode}.',
      );
    }
    return _decode(response.bodyBytes);
  }

  @override
  Future<void> saveTasks(List<RemoteTask> tasks) async {
    try {
      await _cache.write(tasks);
    } on TaskCacheException catch (error) {
      throw TaskRepositoryException(error.message);
    }
  }

  List<RemoteTask> _decode(List<int> body) {
    final decoded = jsonDecode(utf8.decode(body));
    if (decoded is! List<Object?>) {
      throw const FormatException('Expected a task list.');
    }
    return decoded
        .map((item) {
          if (item is! Map<String, Object?>) {
            throw const FormatException('Invalid task record.');
          }
          return RemoteTask.fromJson(item);
        })
        .toList(growable: false);
  }

  Future<TaskFeed> _cachedOrThrow(TaskRepositoryException cause) async {
    final List<RemoteTask>? cached;
    try {
      cached = await _cache.read();
    } on TaskCacheException catch (error) {
      throw TaskRepositoryException(error.message);
    }
    if (cached == null || cached.isEmpty) throw cause;
    return TaskFeed(tasks: cached, isCached: true);
  }
}

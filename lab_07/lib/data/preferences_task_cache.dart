import 'dart:convert';

import 'package:lab_07/data/task_cache.dart';
import 'package:lab_07/domain/remote_task.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesTaskCache implements TaskCache {
  PreferencesTaskCache(this._preferences);

  static const _key = 'lab06.remote-tasks';
  final SharedPreferences _preferences;

  @override
  Future<List<RemoteTask>?> read() async {
    final value = _preferences.getString(_key);
    if (value == null) return null;
    try {
      final decoded = jsonDecode(value);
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
    } on FormatException {
      throw const TaskCacheException(
        'Локальний кеш пошкоджений. Оновіть дані за наявності мережі.',
      );
    }
  }

  @override
  Future<void> write(List<RemoteTask> tasks) async {
    final saved = await _preferences.setString(
      _key,
      jsonEncode(tasks.map((task) => task.toJson()).toList()),
    );
    if (!saved) throw const TaskCacheException('Не вдалося зберегти кеш.');
  }
}

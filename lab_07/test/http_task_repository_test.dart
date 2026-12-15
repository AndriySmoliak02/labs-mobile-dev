import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab_07/data/http_task_repository.dart';
import 'package:lab_07/data/task_cache.dart';
import 'package:lab_07/domain/remote_task.dart';
import 'package:lab_07/domain/task_repository.dart';

void main() {
  test('fetches API data and caches the result', () async {
    final cache = MemoryTaskCache();
    final repository = HttpTaskRepository(
      MockClient((_) async => http.Response(_body, 200)),
      cache,
    );

    final feed = await repository.fetchTasks();

    expect(feed.isCached, isFalse);
    expect(feed.tasks.single.title, 'Turn on the lights');
    expect(cache.tasks, feed.tasks);
  });

  test('falls back to cache when the server returns an error', () async {
    final cache = MemoryTaskCache()..tasks = <RemoteTask>[_task];
    final repository = HttpTaskRepository(
      MockClient((_) async => http.Response('unavailable', 503)),
      cache,
    );

    final feed = await repository.fetchTasks();

    expect(feed.isCached, isTrue);
    expect(feed.tasks, <RemoteTask>[_task]);
  });

  test('reports HTTP status when offline cache is empty', () async {
    final repository = HttpTaskRepository(
      MockClient((_) async => http.Response('unavailable', 503)),
      MemoryTaskCache(),
    );

    await expectLater(
      repository.fetchTasks(),
      throwsA(
        isA<TaskRepositoryException>().having(
          (error) => error.message,
          'message',
          contains('HTTP 503'),
        ),
      ),
    );
  });

  test(
    'surfaces local cache write failures after a successful response',
    () async {
      final repository = HttpTaskRepository(
        MockClient((_) async => http.Response(_body, 200)),
        MemoryTaskCache()..failWrites = true,
      );

      await expectLater(
        repository.fetchTasks(),
        throwsA(
          isA<TaskRepositoryException>().having(
            (error) => error.message,
            'message',
            'Cache write failed.',
          ),
        ),
      );
    },
  );
}

const _task = RemoteTask(id: 1, title: 'Turn on the lights', completed: false);
const _body = '[{"id":1,"title":"Turn on the lights","completed":false}]';

class MemoryTaskCache implements TaskCache {
  List<RemoteTask>? tasks;
  bool failWrites = false;

  @override
  Future<List<RemoteTask>?> read() async => tasks;

  @override
  Future<void> write(List<RemoteTask> value) async {
    if (failWrites) throw const TaskCacheException('Cache write failed.');
    tasks = value;
  }
}

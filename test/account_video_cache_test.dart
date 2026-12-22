import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/utils/account_video_cache.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late CacheManager manager;
  late AccountVideoCache cache;
  var requests = 0;
  late Future<http.Response> Function(http.Request) respond;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('account_video_test_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => directory.path,
        );
    requests = 0;
    final service = HttpFileService(
      httpClient: MockClient((request) {
        requests++;
        return respond(request);
      }),
    )..concurrentFetches = 2;
    final key = directory.path.split('/').last;
    manager = CacheManager(
      Config(
        key,
        repo: JsonCacheInfoRepository(databaseName: key),
        fileSystem: IOFileSystem(key),
        fileService: service,
        maxNrOfCacheObjects: 12,
        stalePeriod: const Duration(days: 3),
      ),
    );
    cache = AccountVideoCache(manager);
  });
  tearDown(() async {
    await manager.dispose();
    if (directory.existsSync()) {
      directory.deleteSync(recursive: true);
    }
  });

  http.Response videoResponse(List<int> bytes) => http.Response.bytes(
    bytes,
    200,
    headers: {'content-type': 'video/mp4', 'cache-control': 'max-age=3600'},
  );

  test('prefetch and playback share a download and reuse the file offline', () async {
    final started = Completer<void>();
    final download = Completer<http.Response>();
    respond = (_) {
      started.complete();
      return download.future;
    };
    final prefetch = cache.prefetch('/media/account.mp4');
    await started.future;
    final playback = cache.fileFor('/media/account.mp4');
    download.complete(videoResponse([0, 1, 2, 3, 4]));
    await prefetch;
    final file = await playback;
    expect(await file.readAsBytes(), [0, 1, 2, 3, 4]);
    expect(requests, 1);

    respond = (_) async => throw const SocketException('offline');
    // A new service instance must find the persistent cache, not an old Future.
    final cached = await AccountVideoCache(manager)
        .fileFor('/media/account.mp4');
    expect(await cached.readAsBytes(), [0, 1, 2, 3, 4]);
    expect(requests, 1);
  });

  test('a failed background prefetch can be retried by playback', () async {
    respond = (_) async => throw const SocketException('offline');
    await cache.prefetch('/media/retry.mp4');
    respond = (_) async => videoResponse([5, 6, 7]);
    final file = await cache.fileFor('/media/retry.mp4');
    expect(await file.readAsBytes(), [5, 6, 7]);
    expect(requests, 2);
  });

  test('empty downloads are removed so the next open can retry', () async {
    respond = (_) async => videoResponse([]);
    await expectLater(
      cache.fileFor('/media/empty.mp4'),
      throwsA(isA<FileSystemException>()),
    );
    respond = (_) async => videoResponse([8, 9]);
    expect(await (await cache.fileFor('/media/empty.mp4')).readAsBytes(), [
      8,
      9,
    ]);
    expect(requests, 2);
  });

  test(
    'streaming manifests and invalid URLs never become local video files',
    () async {
      respond = (_) async => videoResponse([1]);
      await expectLater(cache.fileFor(''), throwsFormatException);
      await expectLater(
        cache.fileFor('https://video.example/live.m3u8'),
        throwsUnsupportedError,
      );
      expect(requests, 0);
    },
  );
}

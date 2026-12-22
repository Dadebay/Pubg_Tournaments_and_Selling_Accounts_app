import 'dart:io';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import 'media_url.dart';

/// A separate disk cache shared by account previews and the full-screen player.
class AccountVideoCache {
  AccountVideoCache(this._manager);

  static final AccountVideoCache instance = AccountVideoCache(
    CacheManager(
      Config(
        'accountVideos',
        stalePeriod: const Duration(days: 3),
        maxNrOfCacheObjects: 12,
        fileService: HttpFileService()..concurrentFetches = 2,
      ),
    ),
  );

  final BaseCacheManager _manager;
  final Map<String, Future<File>> _pending = {};

  Future<File> fileFor(String? value) {
    final url = mediaUrl(value);
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !uri.hasAuthority ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      return Future.error(const FormatException('Invalid video URL'));
    }
    // A streaming manifest needs its remote segments; it is not a local video.
    if (uri.path.endsWith('.m3u8') || uri.path.endsWith('.mpd')) {
      return Future.error(UnsupportedError('Streaming manifest'));
    }
    return _pending.putIfAbsent(url, () async {
      try {
        final file = await _manager
            .getSingleFile(url)
            .timeout(const Duration(seconds: 90));
        if (!file.existsSync() || file.lengthSync() == 0) {
          await _manager.removeFile(url);
          throw const FileSystemException('Empty video download');
        }
        return file;
      } finally {
        // This only removes a map entry; its Future is already observed by callers.
        // ignore: unawaited_futures
        _pending.remove(url);
      }
    });
  }

  /// A failed background download can be retried when the player opens.
  Future<void> prefetch(String? value) async {
    if (mediaUrl(value).isEmpty) {
      return;
    }
    try {
      await fileFor(value);
    } catch (_) {
      // Prefetch must not interrupt the account list or its images.
    }
  }

  Future<void> remove(String? value) async {
    try {
      await _manager.removeFile(mediaUrl(value));
    } catch (_) {
      // Cache cleanup must not prevent the network playback fallback.
    }
  }
}

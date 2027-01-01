// Avatars and custom emoji, each fetched once: their address changes with the
// picture, so what came from it stays right for good. Kept in the app's cache
// folder, which the system or a person may empty at any time.

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'api.dart';

class PictureStore {
  PictureStore({Future<Directory> Function()? folder})
    : _place = folder ?? _cacheFolder;

  /// Pictures nobody has changed in this long are fetched again, so that those
  /// of people long gone don't pile up.
  static const _age = Duration(days: 90);

  final Future<Directory> Function() _place;
  late final Future<Directory?> _folder = _open();
  HttpClient _client = pooledClient();

  /// On their way, for whoever asks meanwhile.
  final Map<Uri, Future<Uint8List>> _coming = {};

  static Future<Directory> _cacheFolder() async =>
      Directory('${(await getApplicationCacheDirectory()).path}/pictures');

  /// `null` where nothing can be kept: pictures then come from the server.
  Future<Directory?> _open() async {
    try {
      final folder = await _place();
      await folder.create(recursive: true);
      final old = DateTime.now().subtract(_age);
      await for (final file in folder.list()) {
        if ((await file.stat()).modified.isBefore(old)) await file.delete();
      }
      return folder;
    } catch (e) {
      debugPrint('pictures are not kept: $e');
      return null;
    }
  }

  /// See [Api.reconnect].
  void reconnect() {
    final old = _client;
    _client = pooledClient();
    old.close();
  }

  File _file(Directory folder, Uri url) =>
      File('${folder.path}/${Uri.encodeComponent('$url')}');

  /// Lets go of what came from [url]: it was no picture after all.
  Future<void> forget(Uri url) async {
    final folder = await _folder;
    if (folder == null) return;
    try {
      await _file(folder, url).delete();
    } on FileSystemException catch (e) {
      debugPrint('cannot forget a picture: $e');
    }
  }

  Future<Uint8List> bytes(Uri url) =>
      _coming[url] ??= _bring(url).whenComplete(() {
        _coming.remove(url);
      });

  Future<Uint8List> _bring(Uri url) async {
    final folder = await _folder;
    final file = folder == null ? null : _file(folder, url);
    try {
      if (file != null && await file.exists()) return await file.readAsBytes();
    } on FileSystemException catch (e) {
      debugPrint('cannot read a kept picture: $e');
    }
    final bytes = await _fetch(url);
    if (file == null) return bytes;
    try {
      // Whole or not at all.
      final part = await File('${file.path}.part').writeAsBytes(bytes);
      await part.rename(file.path);
    } on FileSystemException catch (e) {
      debugPrint('cannot keep a picture: $e');
    }
    return bytes;
  }

  Future<Uint8List> _fetch(Uri url) {
    HttpClientRequest? request;
    Future<Uint8List> ask() async {
      final response = await (request = await _client.getUrl(url)).close();
      final bytes = await consolidateHttpClientResponseBytes(response);
      // A proxy's page may come in its place, and with a 200.
      final type = response.headers.contentType?.primaryType;
      if (response.statusCode != HttpStatus.ok ||
          type != 'image' ||
          bytes.isEmpty) {
        throw HttpException(
          'no picture: ${response.statusCode}, $type',
          uri: url,
        );
      }
      return bytes;
    }

    return ask().timeout(
      const Duration(seconds: 30),
      onTimeout: () {
        // Or it would keep its place among the few connections.
        request?.abort();
        throw HttpException('no picture in time', uri: url);
      },
    );
  }
}

/// The app's one store.
final pictureStore = PictureStore();

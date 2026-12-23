// Keeping a chat picture: on the desktop wherever the person picks, on
// Android in the gallery, where MainActivity.kt puts it.

import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';

const _channel = MethodChannel('net.wiseless.wisetalk/pictures');

final bool canSavePictures = !Platform.isIOS;

/// A file name for a picture sent at [sentAt] of the media type [type].
String pictureName(DateTime sentAt, String type) {
  final time = sentAt.toIso8601String().split('.').first;
  final extension = switch (type) {
    'image/png' => 'png',
    'image/gif' => 'gif',
    'image/webp' => 'webp',
    _ => 'jpg',
  };
  return 'wisetalk-${time.replaceAll(':', '-')}.$extension';
}

/// False when the person picked no place for it.
Future<bool> savePicture(Uint8List bytes, String name, String type) async {
  if (Platform.isAndroid) {
    await _channel.invokeMethod<void>('save', {
      'bytes': bytes,
      'name': name,
      'type': type,
    });
    return true;
  }
  final place = await getSaveLocation(suggestedName: name);
  if (place == null) return false;
  await File(place.path).writeAsBytes(bytes);
  return true;
}

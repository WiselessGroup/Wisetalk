// A picture that Flutter's cache knows by a name instead of by its bytes: that
// cache would hold on to the bytes for as long as to what it decoded.

import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

@immutable
class NamedImage extends ImageProvider<NamedImage> {
  const NamedImage(this.name, this.load);

  /// Another picture has another name.
  final String name;

  final Future<Uint8List> Function() load;

  @override
  Future<NamedImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(NamedImage key, ImageDecoderCallback decode) =>
      MultiFrameImageStreamCompleter(
        codec: _decoded(decode),
        scale: 1,
        debugLabel: name,
      );

  Future<ui.Codec> _decoded(ImageDecoderCallback decode) async {
    try {
      return await decode(await ui.ImmutableBuffer.fromUint8List(await load()));
    } catch (_) {
      // Asked for again the next time it shows. The cache learns of it only
      // after this call began.
      scheduleMicrotask(() => PaintingBinding.instance.imageCache.evict(this));
      rethrow;
    }
  }

  @override
  bool operator ==(Object other) => other is NamedImage && other.name == name;

  @override
  int get hashCode => name.hashCode;
}

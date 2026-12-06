// ignore_for_file: avoid_redundant_argument_values

import 'package:blurhash_dart/blurhash_dart.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// {@template video_thumbnail_plus}
/// A package that manages video thumbnail.
/// {@endtemplate}
class BlurHashPlus {
  const BlurHashPlus._();

  /// Returns a [String] blurhash encoded value off the main thread.
  static Future<String> blurHashEncode(Uint8List bytes) =>
      compute(_blurHashEncode, bytes);
}

String _blurHashEncode(Uint8List bytes) {
  final image = img.decodeImage(bytes)!;
  return BlurHash.encode(image, numCompX: 4, numCompY: 3).hash;
}

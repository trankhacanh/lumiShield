import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:gal/gal.dart'; // ← đổi import
import 'package:path_provider/path_provider.dart';
import 'package:stories_editor/src/presentation/utils/image_compress.dart';

Future<dynamic> takePicture({
  required GlobalKey contentKey,
  required BuildContext context,
  required bool saveToGallery,
}) async {
  try {
    final boundary =
        contentKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;

    final image = await boundary?.toImage(pixelRatio: 3.0);

    final byteData = await image?.toByteData(format: ui.ImageByteFormat.png);
    final pngBytes = byteData?.buffer.asUint8List();
    final compressedBytes = await ImageCompress.compressByte(pngBytes);

    /// create file
    final dir = (await getApplicationDocumentsDirectory()).path;
    final imagePath = '$dir/${DateTime.now()}.png';
    final capturedFile = File(imagePath);
    await capturedFile.writeAsBytes(compressedBytes!);

    if (saveToGallery) {
      await Gal.putImageBytes(
        // ← đổi từ ImageGallerySaver.saveImage
        pngBytes!,
        name: '${DateTime.now()}.png',
      );
      return true; 
    } else {
      return imagePath;
    }
  } catch (e) {
    return false;
  }
}

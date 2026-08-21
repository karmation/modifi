import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

class WatermarkService {
  Future<List<int>?> applyTextWatermark(String imagePath, String text, int opacity) async {
    return compute(_isolateTextWatermark, _WatermarkArgs(imagePath, text, opacity));
  }
}

class _WatermarkArgs {
  final String path;
  final String text;
  final int opacity;
  _WatermarkArgs(this.path, this.text, this.opacity);
}

List<int>? _isolateTextWatermark(_WatermarkArgs args) {
  final bytes = File(args.path).readAsBytesSync();
  final image = img.decodeImage(bytes);
  if (image == null) return null;

  // Draw text at bottom right using image package
  // Note: the image package has basic bitmap fonts.
  img.drawString(
    image,
    args.text,
    font: img.arial24,
    x: image.width - (args.text.length * 15) - 20, // Rough estimate
    y: image.height - 40,
    color: img.ColorRgba8(255, 255, 255, (args.opacity * 2.55).toInt()), // 0-100 to 0-255
  );

  return img.encodeJpg(image, quality: 90);
}

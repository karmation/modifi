import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';
import '../core/image_codec.dart';

class UpscaleService {
  Interpreter? _interpreter;
  bool _isInitialized = false;

  Future<void> initialize() async {
    try {
      _interpreter = await Interpreter.fromAsset('assets/esrgan_lite.tflite');
      _isInitialized = true;
    } catch (e) {
      debugPrint('Failed to load AI model (will use bicubic fallback): $e');
      _isInitialized = false;
    }
  }

  Future<List<int>?> upscaleImage(String imagePath, int scaleFactor, ImageFormat format) async {
    if (!_isInitialized || _interpreter == null) {
      return _fallbackUpscale(imagePath, scaleFactor, format);
    }

    try {
      // TODO: When real ESRGAN model is bundled, implement tensor I/O here:
      // 1. Decode image to bytes
      // 2. Preprocess to tensor [1, H, W, 3] normalized to [0,1]
      // 3. _interpreter!.run(input, output)
      // 4. Postprocess output tensor to image bytes
      throw Exception('Placeholder model — falling back to bicubic');
    } catch (e) {
      debugPrint('Inference failed, using bicubic fallback: $e');
      return _fallbackUpscale(imagePath, scaleFactor, format);
    }
  }

  Future<List<int>?> _fallbackUpscale(
      String imagePath, int scaleFactor, ImageFormat format) async {
    return compute(_fallbackIsolate, _FallbackArgs(imagePath, scaleFactor, format));
  }
}

class _FallbackArgs {
  final String path;
  final int scale;
  final ImageFormat format;
  _FallbackArgs(this.path, this.scale, this.format);
}

List<int>? _fallbackIsolate(_FallbackArgs args) {
  final bytes = File(args.path).readAsBytesSync();
  final image = img.decodeImage(bytes);
  if (image == null) return null;

  final resized = img.copyResize(
    image,
    width: image.width * args.scale,
    height: image.height * args.scale,
    interpolation: img.Interpolation.cubic,
  );

  switch (args.format) {
    case ImageFormat.png:
      return img.encodePng(resized);
    default:
      return img.encodeJpg(resized, quality: 100);
  }
}

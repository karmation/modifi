import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image/image.dart' as img;

enum ImageFormat { jpeg, png, webp, heic, gif, bmp, tiff }

abstract class ImageCodec {
  Future<List<int>?> compress({
    required String imagePath,
    required int quality,
    required ImageFormat format,
    bool keepMetadata = false,
  });

  Future<List<int>?> resize({
    required String imagePath,
    required int width,
    required int height,
    required ImageFormat format,
    bool keepMetadata = false,
  });
}

class NativeImageCodec implements ImageCodec {
  @override
  Future<List<int>?> compress({
    required String imagePath,
    required int quality,
    required ImageFormat format,
    bool keepMetadata = false,
  }) async {
    final formatMap = {
      ImageFormat.jpeg: CompressFormat.jpeg,
      ImageFormat.png: CompressFormat.png,
      ImageFormat.webp: CompressFormat.webp,
      ImageFormat.heic: CompressFormat.heic,
    };
    
    final compressFormat = formatMap[format];
    if (compressFormat == null) throw UnsupportedError('Format not supported by native codec');

    return await FlutterImageCompress.compressWithFile(
      imagePath,
      quality: quality,
      format: compressFormat,
      keepExif: keepMetadata,
    );
  }

  @override
  Future<List<int>?> resize({
    required String imagePath,
    required int width,
    required int height,
    required ImageFormat format,
    bool keepMetadata = false,
  }) async {
     final formatMap = {
      ImageFormat.jpeg: CompressFormat.jpeg,
      ImageFormat.png: CompressFormat.png,
      ImageFormat.webp: CompressFormat.webp,
      ImageFormat.heic: CompressFormat.heic,
    };
    
    final compressFormat = formatMap[format];
    if (compressFormat == null) throw UnsupportedError('Format not supported by native codec');

    return await FlutterImageCompress.compressWithFile(
      imagePath,
      minWidth: width,
      minHeight: height,
      quality: 100, // keep max quality for simple resize
      format: compressFormat,
      keepExif: keepMetadata,
    );
  }
}

class _CompressArgs {
  final String imagePath;
  final int quality;
  final ImageFormat format;
  _CompressArgs(this.imagePath, this.quality, this.format);
}

class _ResizeArgs {
  final String imagePath;
  final int width;
  final int height;
  final ImageFormat format;
  _ResizeArgs(this.imagePath, this.width, this.height, this.format);
}

List<int>? _isolateCompress(_CompressArgs args) {
  final bytes = File(args.imagePath).readAsBytesSync();
  final image = img.decodeImage(bytes);
  if (image == null) return null;

  switch (args.format) {
    case ImageFormat.jpeg:
      return img.encodeJpg(image, quality: args.quality);
    case ImageFormat.png:
      return img.encodePng(image);
    case ImageFormat.gif:
      return img.encodeGif(image);
    case ImageFormat.bmp:
      return img.encodeBmp(image);
    case ImageFormat.tiff:
      return img.encodeTiff(image);
    default:
      return null;
  }
}

List<int>? _isolateResize(_ResizeArgs args) {
  final bytes = File(args.imagePath).readAsBytesSync();
  final image = img.decodeImage(bytes);
  if (image == null) return null;

  final resized = img.copyResize(image, width: args.width, height: args.height);
  
  switch (args.format) {
    case ImageFormat.jpeg:
      return img.encodeJpg(resized, quality: 100);
    case ImageFormat.png:
      return img.encodePng(resized);
    case ImageFormat.gif:
      return img.encodeGif(resized);
    case ImageFormat.bmp:
      return img.encodeBmp(resized);
    case ImageFormat.tiff:
      return img.encodeTiff(resized);
    default:
      return null;
  }
}

class DartImageCodec implements ImageCodec {
  @override
  Future<List<int>?> compress({
    required String imagePath,
    required int quality,
    required ImageFormat format,
    bool keepMetadata = false,
  }) async {
    return compute(_isolateCompress, _CompressArgs(imagePath, quality, format));
  }

  @override
  Future<List<int>?> resize({
    required String imagePath,
    required int width,
    required int height,
    required ImageFormat format,
    bool keepMetadata = false,
  }) async {
    return compute(_isolateResize, _ResizeArgs(imagePath, width, height, format));
  }
}

class ImageProcessor {
  static final _nativeFormats = {ImageFormat.jpeg, ImageFormat.png, ImageFormat.webp, ImageFormat.heic};

  static ImageCodec getCodecForFormat(ImageFormat format) {
    if (_nativeFormats.contains(format)) {
      return NativeImageCodec();
    }
    return DartImageCodec();
  }
}

import 'dart:io';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Recognized word with its bounding box in the image coordinate space.
class OcrWord {
  final String text;
  final Rect boundingBox; // image pixels
  OcrWord(this.text, this.boundingBox);
}

/// Service wrapping google_mlkit_text_recognition.
/// All heavy processing is called in the UI-async context (MLKit's own threading).
class OcrService {
  final _recognizer = TextRecognizer(script: TextRecognitionScript.latin);

  /// Process an image file and return all recognized words with positions.
  Future<List<OcrWord>> recognizeFile(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);
    final recognized = await _recognizer.processImage(inputImage);

    final words = <OcrWord>[];
    for (final block in recognized.blocks) {
      for (final line in block.lines) {
        for (final element in line.elements) {
          if (element.text.trim().isNotEmpty && element.boundingBox != null) {
            words.add(OcrWord(element.text, element.boundingBox!));
          }
        }
      }
    }
    return words;
  }

  /// Map image-space [OcrWord] bounding boxes to PDF point-space.
  ///
  /// [imageWidth]/[imageHeight]: captured image size in pixels.
  /// [pdfWidth]/[pdfHeight]: target PDF page size in points (1pt = 1/72").
  static List<OcrWord> mapToPdfSpace(
    List<OcrWord> words, {
    required double imageWidth,
    required double imageHeight,
    required double pdfWidth,
    required double pdfHeight,
  }) {
    final xScale = pdfWidth / imageWidth;
    final yScale = pdfHeight / imageHeight;
    return words.map((w) {
      return OcrWord(
        w.text,
        Rect.fromLTWH(
          w.boundingBox.left * xScale,
          w.boundingBox.top * yScale,
          w.boundingBox.width * xScale,
          w.boundingBox.height * yScale,
        ),
      );
    }).toList();
  }

  void dispose() => _recognizer.close();
}

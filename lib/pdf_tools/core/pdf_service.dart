import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:pdfrx/pdfrx.dart' as pdfrx;
import 'package:image/image.dart' as img;

// === Argument classes for compute() calls ===

class _MergeArgs {
  final List<String> paths;
  _MergeArgs(this.paths);
}

class _SplitArgs {
  final String path;
  final List<List<int>> ranges;
  _SplitArgs(this.path, this.ranges);
}

class _PageSelectionArgs {
  final String path;
  final List<int> pageIndices;
  _PageSelectionArgs(this.path, this.pageIndices);
}

class _RotateArgs {
  final String path;
  final Map<int, int> rotations; // pageIndex -> degrees
  _RotateArgs(this.path, this.rotations);
}

class _ReorderArgs {
  final String path;
  final List<int> newOrder;
  _ReorderArgs(this.path, this.newOrder);
}

class _CompressPdfArgs {
  final String path;
  final int imageQuality;
  _CompressPdfArgs(this.path, this.imageQuality);
}

class _ImagesToPdfArgs {
  final List<String> imagePaths;
  final String pageSize;
  final String orientation;
  _ImagesToPdfArgs(this.imagePaths, this.pageSize, this.orientation);
}

// === Isolate top-level functions (must be top-level for compute()) ===

Future<List<int>?> _isolateMerge(_MergeArgs args) async {
  final merged = PdfDocument();
  for (final path in args.paths) {
    final bytes = File(path).readAsBytesSync();
    final doc = PdfDocument(inputBytes: bytes);
    for (int i = 0; i < doc.pages.count; i++) {
      final template = doc.pages[i].createTemplate();
      final newPage = merged.pages.add();
      newPage.graphics.drawPdfTemplate(template, const Offset(0, 0));
    }
    doc.dispose();
  }
  final result = await merged.save();
  merged.dispose();
  return result;
}

Future<List<List<int>>> _isolateSplit(_SplitArgs args) async {
  final bytes = File(args.path).readAsBytesSync();
  final results = <List<int>>[];
  for (final range in args.ranges) {
    final src = PdfDocument(inputBytes: bytes);
    final out = PdfDocument();
    final start = range[0].clamp(0, src.pages.count - 1);
    final end = range[1].clamp(0, src.pages.count - 1);
    for (int i = start; i <= end; i++) {
      final template = src.pages[i].createTemplate();
      final newPage = out.pages.add();
      newPage.graphics.drawPdfTemplate(template, const Offset(0, 0));
    }
    results.add(await out.save());
    out.dispose();
    src.dispose();
  }
  return results;
}

Future<List<int>?> _isolateRemovePages(_PageSelectionArgs args) async {
  final bytes = File(args.path).readAsBytesSync();
  final src = PdfDocument(inputBytes: bytes);
  final out = PdfDocument();
  final toRemove = args.pageIndices.toSet();
  for (int i = 0; i < src.pages.count; i++) {
    if (!toRemove.contains(i)) {
      final template = src.pages[i].createTemplate();
      final newPage = out.pages.add();
      newPage.graphics.drawPdfTemplate(template, const Offset(0, 0));
    }
  }
  final result = await out.save();
  src.dispose();
  out.dispose();
  return result;
}

Future<List<int>?> _isolateExtractPages(_PageSelectionArgs args) async {
  final bytes = File(args.path).readAsBytesSync();
  final src = PdfDocument(inputBytes: bytes);
  final out = PdfDocument();
  final toExtract = args.pageIndices.toSet();
  for (int i = 0; i < src.pages.count; i++) {
    if (toExtract.contains(i)) {
      final template = src.pages[i].createTemplate();
      final newPage = out.pages.add();
      newPage.graphics.drawPdfTemplate(template, const Offset(0, 0));
    }
  }
  final result = await out.save();
  src.dispose();
  out.dispose();
  return result;
}

Future<List<int>?> _isolateReorderPages(_ReorderArgs args) async {
  final bytes = File(args.path).readAsBytesSync();
  final src = PdfDocument(inputBytes: bytes);
  final out = PdfDocument();
  for (final idx in args.newOrder) {
    if (idx < src.pages.count) {
      final template = src.pages[idx].createTemplate();
      final newPage = out.pages.add();
      newPage.graphics.drawPdfTemplate(template, const Offset(0, 0));
    }
  }
  final result = await out.save();
  src.dispose();
  out.dispose();
  return result;
}

Future<List<int>?> _isolateRotatePages(_RotateArgs args) async {
  final bytes = File(args.path).readAsBytesSync();
  final doc = PdfDocument(inputBytes: bytes);
  for (final entry in args.rotations.entries) {
    final idx = entry.key;
    final deg = entry.value;
    if (idx < doc.pages.count) {
      PdfPageRotateAngle angle;
      switch (deg) {
        case 90:
          angle = PdfPageRotateAngle.rotateAngle90;
        case 180:
          angle = PdfPageRotateAngle.rotateAngle180;
        case 270:
          angle = PdfPageRotateAngle.rotateAngle270;
        default:
          angle = PdfPageRotateAngle.rotateAngle0;
      }
      doc.pages[idx].rotation = angle;
    }
  }
  final result = await doc.save();
  doc.dispose();
  return result;
}

Future<List<int>?> _isolateCompressPdf(_CompressPdfArgs args) async {
  // Basic: load and re-save (Syncfusion applies structural optimization on save).
  // Advanced image re-encoding requires the full Syncfusion license (PdfImageExtractor).
  final bytes = File(args.path).readAsBytesSync();
  final doc = PdfDocument(inputBytes: bytes);
  final result = await doc.save();
  doc.dispose();
  return result;
}

Future<List<int>?> _isolateRepairPdf(String path) async {
  try {
    final bytes = File(path).readAsBytesSync();
    final doc = PdfDocument(inputBytes: bytes);
    final result = await doc.save();
    doc.dispose();
    return result;
  } catch (_) {
    return null; // Irrecoverable corruption
  }
}

Future<List<int>?> _isolateImagesToPdf(_ImagesToPdfArgs args) async {
  final doc = PdfDocument();

  for (final imgPath in args.imagePaths) {
    final imgBytes = File(imgPath).readAsBytesSync();
    final pdfBitmap = PdfBitmap(imgBytes);

    // Set page size for this page before adding
    switch (args.pageSize) {
      case 'letter':
        doc.pageSettings.size = PdfPageSize.letter;
      case 'fit':
        doc.pageSettings.size = Size(
          pdfBitmap.width.toDouble(),
          pdfBitmap.height.toDouble(),
        );
      default: // 'a4'
        doc.pageSettings.size = PdfPageSize.a4;
    }

    doc.pageSettings.orientation = args.orientation == 'landscape'
        ? PdfPageOrientation.landscape
        : PdfPageOrientation.portrait;

    final page = doc.pages.add();
    final clientSize = page.getClientSize();
    page.graphics.drawImage(
      pdfBitmap,
      Rect.fromLTWH(0, 0, clientSize.width, clientSize.height),
    );
  }

  final result = await doc.save();
  doc.dispose();
  return result;
}

// === Public PdfService — all screens call ONLY these static methods ===

class PdfService {
  static Future<List<int>?> mergePdfs(List<String> paths) =>
      compute(_isolateMerge, _MergeArgs(paths));

  static Future<List<List<int>>> splitPdf(String path, List<List<int>> ranges) =>
      compute(_isolateSplit, _SplitArgs(path, ranges));

  static Future<List<int>?> removePages(String path, List<int> pageIndices) =>
      compute(_isolateRemovePages, _PageSelectionArgs(path, pageIndices));

  static Future<List<int>?> extractPages(String path, List<int> pageIndices) =>
      compute(_isolateExtractPages, _PageSelectionArgs(path, pageIndices));

  static Future<List<int>?> reorderPages(String path, List<int> newOrder) =>
      compute(_isolateReorderPages, _ReorderArgs(path, newOrder));

  static Future<List<int>?> rotatePages(String path, Map<int, int> rotations) =>
      compute(_isolateRotatePages, _RotateArgs(path, rotations));

  static Future<List<int>?> compressPdf(String path, int imageQuality) =>
      compute(_isolateCompressPdf, _CompressPdfArgs(path, imageQuality));

  static Future<List<int>?> repairPdf(String path) =>
      compute(_isolateRepairPdf, path);


  static Future<List<int>?> imagesToPdf(
          List<String> imagePaths, String pageSize, String orientation) =>
      compute(_isolateImagesToPdf, _ImagesToPdfArgs(imagePaths, pageSize, orientation));

  // ── M5: Render-based image recompression (works for scanned PDFs) ──────────
  // pdfrx rendering MUST stay on the main async thread (Flutter engine context).
  // JPEG encoding is offloaded to compute().
  static Future<List<int>?> compressPdfWithReencoding(
    String path, {
    required int dpi,
    required int jpegQuality,
    void Function(int current, int total)? onProgress,
  }) async {
    final doc = await pdfrx.PdfDocument.openFile(path);
    final pageCount = doc.pages.length;
    final pageJpegs = <_EncodedPage>[];

    for (int i = 0; i < pageCount; i++) {
      onProgress?.call(i, pageCount);
      final page = doc.pages[i];
      final scale = dpi / 72.0;
      final w = (page.width * scale).toInt().clamp(1, 8000);
      final h = (page.height * scale).toInt().clamp(1, 8000);
      final pageImage = await page.render(width: w, height: h);
      if (pageImage != null) {
        final pixels = pageImage.pixels; // Uint8List RGBA
        final jpeg = await compute(
          _encodeJpegFromRgba,
          _JpegEncodeArgs(
            pixels: pixels,
            width: pageImage.width,
            height: pageImage.height,
            quality: jpegQuality,
          ),
        );
        pageImage.dispose();
        pageJpegs.add(_EncodedPage(jpeg, page.width, page.height));
      }
    }
    doc.dispose();

    // Rebuild PDF from compressed JPEGs in background isolate
    return compute(_buildPdfFromEncodedPages, pageJpegs);
  }

  // ── M5: Security ─────────────────────────────────────────────────────────
  static Future<List<int>?> protectPdf(
    String path, {
    required String userPassword,
    required String ownerPassword,
    bool allowPrint = true,
    bool allowCopy = false,
    bool allowEdit = false,
  }) =>
      compute(
        _isolateProtect,
        _ProtectArgs(path, userPassword, ownerPassword, allowPrint, allowCopy, allowEdit),
      );

  /// Returns null if [password] is wrong; returns unprotected bytes on success.
  static Future<List<int>?> unlockPdf(String path, String password) =>
      compute(_isolateUnlock, _UnlockArgs(path, password));

  // ── M5: Redaction (render-based = true content removal) ──────────────────
  // Renders each page to a bitmap, paints black boxes over redact regions,
  // then rebuilds PDF from the redacted bitmaps.  Since the original page
  // content is replaced entirely with a JPEG, no underlying text survives.
  static Future<List<int>?> redactPdf(
    String path,
    List<RedactRegion> regions, {
    int dpi = 150,
    void Function(int current, int total)? onProgress,
  }) async {
    final doc = await pdfrx.PdfDocument.openFile(path);
    final pageCount = doc.pages.length;
    final pageJpegs = <_EncodedPage>[];

    for (int i = 0; i < pageCount; i++) {
      onProgress?.call(i, pageCount);
      final page = doc.pages[i];
      final scale = dpi / 72.0;
      final w = (page.width * scale).toInt().clamp(1, 8000);
      final h = (page.height * scale).toInt().clamp(1, 8000);
      final pageImage = await page.render(width: w, height: h);
      if (pageImage != null) {
        final pageRegions = regions.where((r) => r.pageIndex == i).toList();
        final jpeg = await compute(
          _applyRedactionAndEncode,
          _RedactEncodeArgs(
            pixels: pageImage.pixels,
            width: pageImage.width,
            height: pageImage.height,
            regions: pageRegions,
          ),
        );
        pageImage.dispose();
        pageJpegs.add(_EncodedPage(jpeg, page.width, page.height));
      }
    }
    doc.dispose();
    return compute(_buildPdfFromEncodedPages, pageJpegs);
  }

  // ── M5: Signature stamping ────────────────────────────────────────────────
  static Future<List<int>?> signPdf(
    String path, {
    required Uint8List signatureImageBytes,
    required int pageIndex,
    required Rect placement, // in PDF points, from top-left
  }) =>
      compute(
        _isolateSign,
        _SignArgs(path, signatureImageBytes, pageIndex, placement),
      );
}

// ════════════════════════════════════════════════════════════════════════════
// M5 argument classes
// ════════════════════════════════════════════════════════════════════════════

class RedactRegion {
  final int pageIndex;
  final double x, y, w, h; // normalised 0..1 relative to page size
  const RedactRegion(this.pageIndex, this.x, this.y, this.w, this.h);
}

class _EncodedPage {
  final List<int> jpeg;
  final double pdfWidth;  // original PDF points
  final double pdfHeight;
  _EncodedPage(this.jpeg, this.pdfWidth, this.pdfHeight);
}

class _JpegEncodeArgs {
  final Uint8List pixels;
  final int width;
  final int height;
  final int quality;
  _JpegEncodeArgs({
    required this.pixels,
    required this.width,
    required this.height,
    required this.quality,
  });
}

class _RedactEncodeArgs {
  final Uint8List pixels;
  final int width;
  final int height;
  final List<RedactRegion> regions;
  _RedactEncodeArgs({
    required this.pixels,
    required this.width,
    required this.height,
    required this.regions,
  });
}

class _ProtectArgs {
  final String path;
  final String userPassword;
  final String ownerPassword;
  final bool allowPrint;
  final bool allowCopy;
  final bool allowEdit;
  _ProtectArgs(this.path, this.userPassword, this.ownerPassword,
      this.allowPrint, this.allowCopy, this.allowEdit);
}

class _UnlockArgs {
  final String path;
  final String password;
  _UnlockArgs(this.path, this.password);
}

class _SignArgs {
  final String path;
  final Uint8List signatureBytes;
  final int pageIndex;
  final Rect placement;
  _SignArgs(this.path, this.signatureBytes, this.pageIndex, this.placement);
}

// ════════════════════════════════════════════════════════════════════════════
// M5 top-level isolate functions
// ════════════════════════════════════════════════════════════════════════════

List<int> _encodeJpegFromRgba(_JpegEncodeArgs args) {
  final image = img.Image.fromBytes(
    width: args.width,
    height: args.height,
    bytes: args.pixels.buffer,
    numChannels: 4,
    order: img.ChannelOrder.rgba,
  );
  return img.encodeJpg(image, quality: args.quality);
}

List<int> _applyRedactionAndEncode(_RedactEncodeArgs args) {
  final image = img.Image.fromBytes(
    width: args.width,
    height: args.height,
    bytes: args.pixels.buffer,
    numChannels: 4,
    order: img.ChannelOrder.rgba,
  );
  for (final r in args.regions) {
    final x1 = (r.x * args.width).toInt();
    final y1 = (r.y * args.height).toInt();
    final x2 = x1 + (r.w * args.width).toInt();
    final y2 = y1 + (r.h * args.height).toInt();
    img.fillRect(
      image,
      x1: x1.clamp(0, args.width - 1),
      y1: y1.clamp(0, args.height - 1),
      x2: x2.clamp(0, args.width),
      y2: y2.clamp(0, args.height),
      color: img.ColorRgb8(0, 0, 0),
    );
  }
  return img.encodeJpg(image, quality: 95);
}

Future<List<int>?> _buildPdfFromEncodedPages(List<_EncodedPage> pages) async {
  final doc = PdfDocument();
  for (final p in pages) {
    doc.pageSettings.size = Size(p.pdfWidth, p.pdfHeight);
    doc.pageSettings.margins.all = 0;
    final page = doc.pages.add();
    final clientSize = page.getClientSize();
    page.graphics.drawImage(
      PdfBitmap(p.jpeg),
      Rect.fromLTWH(0, 0, clientSize.width, clientSize.height),
    );
  }
  final result = await doc.save();
  doc.dispose();
  return result;
}

Future<List<int>?> _isolateProtect(_ProtectArgs args) async {
  final bytes = File(args.path).readAsBytesSync();
  final doc = PdfDocument(inputBytes: bytes);

  doc.security.algorithm = PdfEncryptionAlgorithm.aesx256Bit;
  doc.security.userPassword = args.userPassword;
  doc.security.ownerPassword = args.ownerPassword.isNotEmpty
      ? args.ownerPassword
      : '${args.userPassword}_owner';

  // Build permission flags
  final perms = <PdfPermissionsFlags>[];
  if (args.allowPrint) perms.add(PdfPermissionsFlags.print);
  if (args.allowCopy) perms.add(PdfPermissionsFlags.copyContent);
  if (args.allowEdit) {
    perms.add(PdfPermissionsFlags.editContent);
    perms.add(PdfPermissionsFlags.fillFields);
  }
  if (perms.isNotEmpty) doc.security.permissions.addAll(perms);

  final result = await doc.save();
  doc.dispose();
  return result;
}

Future<List<int>?> _isolateUnlock(_UnlockArgs args) async {
  try {
    final bytes = File(args.path).readAsBytesSync();
    final doc = PdfDocument(inputBytes: bytes, password: args.password);
    // Clear security by saving without passwords
    doc.security.userPassword = '';
    doc.security.ownerPassword = '';
    final result = await doc.save();
    doc.dispose();
    return result;
  } catch (_) {
    return null; // Wrong password or not encrypted
  }
}

Future<List<int>?> _isolateSign(_SignArgs args) async {
  final bytes = File(args.path).readAsBytesSync();
  final doc = PdfDocument(inputBytes: bytes);

  if (args.pageIndex < doc.pages.count) {
    final page = doc.pages[args.pageIndex];
    final bitmap = PdfBitmap(args.signatureBytes);
    page.graphics.drawImage(
      bitmap,
      Rect.fromLTWH(
        args.placement.left,
        args.placement.top,
        args.placement.width,
        args.placement.height,
      ),
    );
  }

  final result = await doc.save();
  doc.dispose();
  return result;
}

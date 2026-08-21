import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart' as pdfrx;
import 'package:image/image.dart' as img;

// ─── Diff compute args ────────────────────────────────────────────────────────

class _DiffArgs {
  final Uint8List pixelsA;
  final Uint8List pixelsB;
  final int width;
  final int height;
  _DiffArgs(this.pixelsA, this.pixelsB, this.width, this.height);
}

Uint8List _computePixelDiff(_DiffArgs args) {
  final out = Uint8List(args.width * args.height * 4);
  for (int i = 0; i < args.width * args.height; i++) {
    final idx = i * 4;
    final rA = args.pixelsA[idx];
    final gA = args.pixelsA[idx + 1];
    final bA = args.pixelsA[idx + 2];
    final rB = args.pixelsB[idx];
    final gB = args.pixelsB[idx + 1];
    final bB = args.pixelsB[idx + 2];
    final diff = ((rA - rB).abs() + (gA - gB).abs() + (bA - bB).abs()) ~/ 3;
    if (diff > 15) {
      // Changed region: highlight red
      out[idx] = 220;
      out[idx + 1] = 30;
      out[idx + 2] = 30;
      out[idx + 3] = 180;
    } else {
      // Unchanged: semi-transparent grey
      out[idx] = rA;
      out[idx + 1] = gA;
      out[idx + 2] = bA;
      out[idx + 3] = 100;
    }
  }
  return out;
}

// ─── Screen ───────────────────────────────────────────────────────────────────

class CompareScreen extends ConsumerStatefulWidget {
  const CompareScreen({super.key});

  @override
  ConsumerState<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends ConsumerState<CompareScreen> {
  File? _fileA;
  File? _fileB;
  int _pageIndex = 0;
  bool _isRendering = false;

  pdfrx.PdfDocument? _docA;
  pdfrx.PdfDocument? _docB;
  int _totalPages = 0;

  Uint8List? _imgBytesA;
  Uint8List? _imgBytesB;
  Uint8List? _diffOverlay;
  bool _showDiff = false;

  Future<void> _pickFile(bool isA) async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null && result.files.single.path != null) {
      final doc = await pdfrx.PdfDocument.openFile(result.files.single.path!);
      if (isA) {
        _docA?.dispose();
        setState(() {
          _fileA = File(result.files.single.path!);
          _docA = doc;
          _pageIndex = 0;
          _imgBytesA = null;
          _imgBytesB = null;
          _diffOverlay = null;
        });
      } else {
        _docB?.dispose();
        setState(() {
          _fileB = File(result.files.single.path!);
          _docB = doc;
          _pageIndex = 0;
          _imgBytesA = null;
          _imgBytesB = null;
          _diffOverlay = null;
        });
      }
      // Compute total comparable pages
      if (_docA != null && _docB != null) {
        setState(() => _totalPages = _docA!.pages.length > _docB!.pages.length
            ? _docA!.pages.length
            : _docB!.pages.length);
      }
    }
  }

  Future<void> _renderAndDiff() async {
    if (_docA == null || _docB == null) return;
    setState(() {
      _isRendering = true;
      _diffOverlay = null;
    });

    const dpi = 100.0;
    const scale = dpi / 72.0;

    try {
      final hasPageA = _pageIndex < _docA!.pages.length;
      final hasPageB = _pageIndex < _docB!.pages.length;

      pdfrx.PdfPage? pageA = hasPageA ? _docA!.pages[_pageIndex] : null;
      pdfrx.PdfPage? pageB = hasPageB ? _docB!.pages[_pageIndex] : null;

      // Determine dimensions (use the one that exists, or default if neither)
      int w = 595 * scale.toInt();
      int h = 842 * scale.toInt();
      if (pageA != null) {
        w = (pageA.width * scale).toInt();
        h = (pageA.height * scale).toInt();
      } else if (pageB != null) {
        w = (pageB.width * scale).toInt();
        h = (pageB.height * scale).toInt();
      }

      final renderA = hasPageA ? await pageA!.render(width: w, height: h) : null;
      final renderB = hasPageB ? await pageB!.render(width: w, height: h) : null;

      // Create white pixel buffer for missing pages
      final whitePixels = Uint8List(w * h * 4);
      whitePixels.fillRange(0, whitePixels.length, 255);

      final pixelsA = renderA?.pixels ?? whitePixels;
      final pixelsB = renderB?.pixels ?? whitePixels;

      final imgA = img.Image.fromBytes(width: w, height: h, bytes: pixelsA.buffer, numChannels: 4);
      final imgB = img.Image.fromBytes(width: w, height: h, bytes: pixelsB.buffer, numChannels: 4);
      final pngA = Uint8List.fromList(img.encodePng(imgA));
      final pngB = Uint8List.fromList(img.encodePng(imgB));

      final diff = await compute(
        _computePixelDiff,
        _DiffArgs(pixelsA, pixelsB, w, h),
      );

      renderA?.dispose();
      renderB?.dispose();

      setState(() {
        _imgBytesA = pngA;
        _imgBytesB = pngB;
        _diffOverlay = diff;
      });
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      if (mounted) setState(() => _isRendering = false);
    }
  }

  @override
  void dispose() {
    _docA?.dispose();
    _docB?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare PDFs'),
        actions: [
          if (_imgBytesA != null)
            TextButton.icon(
              onPressed: () => setState(() => _showDiff = !_showDiff),
              icon: Icon(_showDiff ? Icons.compare : Icons.difference,
                  color: Colors.white),
              label: Text(_showDiff ? 'Side-by-side' : 'Diff overlay',
                  style: const TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: Column(
        children: [
          // File pickers
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(child: _FilePickerCard(
                  file: _fileA,
                  label: 'PDF A',
                  color: Colors.blue,
                  onTap: () => _pickFile(true),
                )),
                const SizedBox(width: 8),
                Expanded(child: _FilePickerCard(
                  file: _fileB,
                  label: 'PDF B',
                  color: Colors.orange,
                  onTap: () => _pickFile(false),
                )),
              ],
            ),
          ),
          // Render button + page nav
          if (_fileA != null && _fileB != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(
                children: [
                  if (_totalPages > 1) ...[
                    IconButton(
                      icon: const Icon(Icons.chevron_left),
                      onPressed: _pageIndex > 0
                          ? () => setState(() { _pageIndex--; _imgBytesA = null; })
                          : null,
                    ),
                    Text('Page ${_pageIndex + 1}/$_totalPages'),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      onPressed: _pageIndex < _totalPages - 1
                          ? () => setState(() { _pageIndex++; _imgBytesA = null; })
                          : null,
                    ),
                  ],
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: _isRendering ? null : _renderAndDiff,
                    icon: _isRendering
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.compare_arrows),
                    label: Text(_isRendering ? 'Rendering…' : 'Compare'),
                  ),
                ],
              ),
            ),
          // Content area
          Expanded(
            child: _imgBytesA == null
                ? _buildEmpty()
                : _showDiff
                    ? _buildDiffView()
                    : _buildSideBySide(),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    if (_fileA == null || _fileB == null) {
      return const Center(child: Text('Select both PDFs above, then tap Compare', style: TextStyle(color: Colors.grey)));
    }
    return const Center(child: Text('Tap Compare to render the current page', style: TextStyle(color: Colors.grey)));
  }

  Widget _buildSideBySide() {
    return Row(
      children: [
        Expanded(child: _buildPageView(_imgBytesA!, 'PDF A', Colors.blue)),
        Container(width: 1, color: Colors.grey.shade300),
        Expanded(child: _buildPageView(_imgBytesB!, 'PDF B', Colors.orange)),
      ],
    );
  }

  Widget _buildPageView(Uint8List bytes, String label, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 4),
          color: color.withOpacity(0.08),
          child: Center(child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold))),
        ),
        Expanded(child: InteractiveViewer(child: Image.memory(bytes, fit: BoxFit.contain))),
      ],
    );
  }

  Widget _buildDiffView() {
    if (_diffOverlay == null) return const Center(child: CircularProgressIndicator());
    // Decode and display the diff overlay on top of image A
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.all(8),
          child: Text('🔴 Red = changed regions', style: TextStyle(fontSize: 12, color: Colors.red)),
        ),
        Expanded(
          child: InteractiveViewer(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.memory(_imgBytesA!, fit: BoxFit.contain),
                _RawOverlayPainter(
                  pixels: _diffOverlay!,
                  width: _docA!.pages[_pageIndex].width.toInt(),
                  height: _docA!.pages[_pageIndex].height.toInt(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Sub-widgets ──────────────────────────────────────────────────────────────

class _FilePickerCard extends StatelessWidget {
  final File? file;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _FilePickerCard({
    required this.file,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Column(
            children: [
              Icon(Icons.picture_as_pdf, color: color),
              const SizedBox(height: 4),
              Text(
                file == null ? label : file!.path.split('/').last,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: file == null ? Colors.grey : null),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RawOverlayPainter extends StatelessWidget {
  final Uint8List pixels;
  final int width;
  final int height;

  const _RawOverlayPainter({
    required this.pixels,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _OverlayCustomPainter(pixels, width, height));
  }
}

class _OverlayCustomPainter extends CustomPainter {
  final Uint8List pixels;
  final int imgW;
  final int imgH;

  _OverlayCustomPainter(this.pixels, this.imgW, this.imgH);

  @override
  void paint(Canvas canvas, Size size) {
    // For each changed pixel, draw a coloured rect
    // This is O(n) pixels — fast enough for 100DPI pages
    final scaleX = size.width / imgW;
    final scaleY = size.height / imgH;
    final paint = Paint();

    for (int i = 0; i < imgW * imgH; i++) {
      final idx = i * 4;
      final a = pixels[idx + 3];
      if (a > 160) {
        // Changed pixel
        final x = (i % imgW) * scaleX;
        final y = (i ~/ imgW) * scaleY;
        paint.color = Color.fromARGB(a, pixels[idx], pixels[idx + 1], pixels[idx + 2]);
        canvas.drawRect(Rect.fromLTWH(x, y, scaleX + 0.5, scaleY + 0.5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_OverlayCustomPainter old) => pixels != old.pixels;
}

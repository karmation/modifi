import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdfrx/pdfrx.dart' as pdfrx;
import '../core/pdf_service.dart';
import '../core/widgets/page_thumbnail_grid.dart';
import '../../core/file_utils.dart';

class RedactScreen extends ConsumerStatefulWidget {
  const RedactScreen({super.key});

  @override
  ConsumerState<RedactScreen> createState() => _RedactScreenState();
}

class _RedactScreenState extends ConsumerState<RedactScreen> {
  File? _file;
  bool _isProcessing = false;
  int _selectedPage = 0;
  int _totalPages = 0;
  String _progressMsg = '';
  pdfrx.PdfDocument? _document;

  // Regions: indexed by page, list of normalised Rects
  final Map<int, List<Rect>> _regions = {};

  // Drawing state for current page overlay
  Rect? _currentDraw;
  Offset? _dragStart;
  bool _hasWarned = false;

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null && result.files.single.path != null) {
      final doc = await pdfrx.PdfDocument.openFile(result.files.single.path!);
      setState(() {
        _file = File(result.files.single.path!);
        _totalPages = doc.pages.length;
        _selectedPage = 0;
        _regions.clear();
        _hasWarned = false;
        _document = doc;
      });
    }
  }

  Future<void> _showDrawWarning() async {
    if (_hasWarned) return;
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Important: Page Flattening'),
        content: const Text(
          'Applying a redaction will convert this entire page into an image '
          'to permanently destroy the hidden text.\n\n'
          'All text on this specific page will become unselectable and unsearchable.'
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('I Understand')),
        ],
      ),
    );
    if (mounted) setState(() => _hasWarned = true);
  }

  Future<void> _applyRedaction() async {
// ... unchanged until onPanStart ...

    if (_file == null || _regions.isEmpty) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Permanent Redaction'),
        content: const Text(
          'Redaction will permanently remove the underlying content '
          '(text, images) in the marked areas. This cannot be undone.\n\n'
          'A new file will be saved — your original is not modified.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Redact'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() {
      _isProcessing = true;
      _progressMsg = 'Rendering pages…';
    });

    try {
      final redactRegions = <RedactRegion>[];
      for (final entry in _regions.entries) {
        for (final r in entry.value) {
          redactRegions.add(RedactRegion(entry.key, r.left, r.top, r.width, r.height));
        }
      }

      final bytes = await PdfService.redactPdf(
        _file!.path,
        redactRegions,
        dpi: 150,
        onProgress: (i, total) {
          if (mounted) setState(() => _progressMsg = 'Processing page ${i + 1}/$total…');
        },
      );

      if (bytes != null) {
        final outPath = await FileUtils.getOutputPath('redacted.pdf');
        await File(outPath).writeAsBytes(bytes);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: const Text('Redacted PDF saved!'),
            action: SnackBarAction(
              label: 'Share',
              onPressed: () => SharePlus.instance.share(ShareParams(files: [XFile(outPath)])),
            ),
          ));
          setState(() => _regions.clear());
        }
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  int get _totalRegionCount =>
      _regions.values.fold(0, (sum, list) => sum + list.length);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Redact PDF'),
        actions: [
          if (_totalRegionCount > 0 && !_isProcessing)
            TextButton.icon(
              onPressed: _applyRedaction,
              icon: const Icon(Icons.visibility_off, color: Colors.white),
              label: Text('Redact ${_totalRegionCount} area${_totalRegionCount == 1 ? '' : 's'}',
                  style: const TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: _file == null
          ? _buildEmpty()
          : _buildEditor(),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.visibility_off, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text('Select a PDF to start redacting', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _pickFile,
            icon: const Icon(Icons.upload_file),
            label: const Text('Select PDF'),
          ),
          const SizedBox(height: 16),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: const Row(
              children: [
                Icon(Icons.security, color: Colors.red, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Redaction permanently removes underlying content — not just a visual overlay.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditor() {
    if (_isProcessing) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(_progressMsg),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Page selector
        if (_totalPages > 1)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Text('Page:'),
                Expanded(
                  child: Slider(
                    value: _selectedPage.toDouble(),
                    min: 0,
                    max: (_totalPages - 1).toDouble(),
                    divisions: _totalPages > 1 ? _totalPages - 1 : 1,
                    label: 'Page ${_selectedPage + 1}',
                    onChanged: (v) => setState(() => _selectedPage = v.toInt()),
                  ),
                ),
                Text('${_selectedPage + 1}/$_totalPages'),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  tooltip: 'Clear regions on this page',
                  onPressed: () => setState(() => _regions.remove(_selectedPage)),
                ),
              ],
            ),
          ),
        // Drawing area
        Expanded(
          child: LayoutBuilder(builder: (ctx, constraints) {
            return GestureDetector(
              onPanStart: (d) {
                _showDrawWarning();
                setState(() => _dragStart = d.localPosition);
              },
              onPanUpdate: (d) {
                if (_dragStart != null) {
                  final x = _dragStart!.dx / constraints.maxWidth;
                  final y = _dragStart!.dy / constraints.maxHeight;
                  final w = (d.localPosition.dx - _dragStart!.dx) / constraints.maxWidth;
                  final h = (d.localPosition.dy - _dragStart!.dy) / constraints.maxHeight;
                  setState(() => _currentDraw = Rect.fromLTWH(x, y, w.abs(), h.abs()));
                }
              },
              onPanEnd: (_) {
                if (_currentDraw != null) {
                  setState(() {
                    _regions.putIfAbsent(_selectedPage, () => []).add(_currentDraw!);
                    _currentDraw = null;
                    _dragStart = null;
                  });
                }
              },
              child: Stack(
                children: [
                  // PDF page preview via pdfrx
                  if (_document != null)
                    pdfrx.PdfPageView(
                      document: _document,
                      pageNumber: _selectedPage + 1,
                    ),
                  // Existing regions on this page
                  ...(_regions[_selectedPage] ?? []).map((r) {
                    return Positioned(
                      left: r.left * constraints.maxWidth,
                      top: r.top * constraints.maxHeight,
                      width: r.width * constraints.maxWidth,
                      height: r.height * constraints.maxHeight,
                      child: Container(color: Colors.black),
                    );
                  }),
                  // Current drawing preview
                  if (_currentDraw != null)
                    Positioned(
                      left: _currentDraw!.left * constraints.maxWidth,
                      top: _currentDraw!.top * constraints.maxHeight,
                      width: _currentDraw!.width * constraints.maxWidth,
                      height: _currentDraw!.height * constraints.maxHeight,
                      child: Container(color: Colors.black.withOpacity(0.5)),
                    ),
                ],
              ),
            );
          }),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            '✏️ Draw boxes over areas to redact — tap & drag to mark',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

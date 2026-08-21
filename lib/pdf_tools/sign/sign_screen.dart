import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdfrx/pdfrx.dart' as pdfrx;
import '../core/pdf_service.dart';
import '../../core/file_utils.dart';

class SignScreen extends ConsumerStatefulWidget {
  const SignScreen({super.key});

  @override
  ConsumerState<SignScreen> createState() => _SignScreenState();
}

class _SignScreenState extends ConsumerState<SignScreen> with SingleTickerProviderStateMixin {
  File? _file;
  bool _isProcessing = false;
  int _selectedPage = 0;
  int _totalPages = 0;

  // Signature canvas state
  final List<Offset?> _drawPoints = [];
  final GlobalKey _canvasKey = GlobalKey();

  // Typed signature
  final TextEditingController _typeController = TextEditingController();

  // Placement on page (normalised 0..1)
  Offset _stampOffset = const Offset(0.1, 0.1);
  double _stampW = 0.3;
  double _stampH = 0.12;

  Uint8List? _signatureBytes;

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _typeController.dispose();
    _tabController.dispose();
    super.dispose();
  }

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
      });
      doc.dispose();
    }
  }

  Future<Uint8List> _captureDrawnSignature() async {
    final RenderRepaintBoundary boundary =
        _canvasKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image image = await boundary.toImage(pixelRatio: 2.0);
    final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  Future<Uint8List> _renderTypedSignature(String text) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 400, 120));
    canvas.drawRect(const Rect.fromLTWH(0, 0, 400, 120), Paint()..color = Colors.white);
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(fontSize: 52, color: Colors.black, fontFamily: 'serif'),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout(maxWidth: 380);
    textPainter.paint(canvas, Offset(10, (120 - textPainter.height) / 2));
    final picture = recorder.endRecording();
    final image = await picture.toImage(400, 120);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  Future<void> _pickSignatureImage() async {
    final result = await FilePicker.pickFiles(type: FileType.image);
    if (result != null && result.files.single.path != null) {
      setState(() => _signatureBytes = File(result.files.single.path!).readAsBytesSync());
    }
  }

  Future<void> _applySignature() async {
    if (_file == null) return;

    Uint8List? sigBytes;
    switch (_tabController.index) {
      case 0:
        sigBytes = await _captureDrawnSignature();
      case 1:
        final text = _typeController.text.trim();
        if (text.isEmpty) return;
        sigBytes = await _renderTypedSignature(text);
      case 2:
        sigBytes = _signatureBytes;
    }

    if (sigBytes == null) return;
    setState(() => _isProcessing = true);

    try {
      // Get PDF page dimensions for coordinate mapping
      final doc = await pdfrx.PdfDocument.openFile(_file!.path);
      final page = doc.pages[_selectedPage];
      final pageW = page.width;
      final pageH = page.height;
      doc.dispose();

      final rect = Rect.fromLTWH(
        _stampOffset.dx * pageW,
        _stampOffset.dy * pageH,
        _stampW * pageW,
        _stampH * pageH,
      );

      final outPath = await FileUtils.getOutputPath('signed.pdf');
      final bytes = await PdfService.signPdf(
        _file!.path,
        signatureImageBytes: sigBytes,
        pageIndex: _selectedPage,
        placement: rect,
      );

      if (bytes != null) {
        await File(outPath).writeAsBytes(bytes);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: const Text('Signature applied!'),
            action: SnackBarAction(
              label: 'Share',
              onPressed: () => SharePlus.instance.share(ShareParams(files: [XFile(outPath)])),
            ),
          ));
        }
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign PDF'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.draw), text: 'Draw'),
            Tab(icon: Icon(Icons.text_fields), text: 'Type'),
            Tab(icon: Icon(Icons.image), text: 'Image'),
          ],
        ),
      ),
      body: Column(
        children: [
          // File picker
          Padding(
            padding: const EdgeInsets.all(12),
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
                title: Text(_file == null ? 'Tap to select PDF' : _file!.path.split('/').last),
                onTap: _pickFile,
              ),
            ),
          ),
          // Page selector
          if (_file != null && _totalPages > 1)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  const Text('Page:'),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Slider(
                      value: _selectedPage.toDouble(),
                      min: 0,
                      max: (_totalPages - 1).toDouble(),
                      divisions: _totalPages - 1,
                      label: 'Page ${_selectedPage + 1}',
                      onChanged: (v) => setState(() => _selectedPage = v.toInt()),
                    ),
                  ),
                  Text('${_selectedPage + 1}/$_totalPages'),
                ],
              ),
            ),
          // Signature input tabs
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Draw tab
                _DrawSignatureTab(
                  canvasKey: _canvasKey,
                  points: _drawPoints,
                  onPointsChanged: (pts) => setState(() {
                    _drawPoints.clear();
                    _drawPoints.addAll(pts);
                  }),
                ),
                // Type tab
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Your name (rendered as signature font)'),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _typeController,
                        decoration: const InputDecoration(border: OutlineInputBorder()),
                        style: const TextStyle(fontSize: 28, fontStyle: FontStyle.italic),
                      ),
                    ],
                  ),
                ),
                // Upload tab
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_signatureBytes != null)
                        Image.memory(_signatureBytes!, height: 100),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _pickSignatureImage,
                        icon: const Icon(Icons.upload),
                        label: Text(_signatureBytes == null ? 'Upload Signature Image' : 'Replace Image'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Stamp position controls
          if (_file != null)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Position & Size', style: TextStyle(fontWeight: FontWeight.bold)),
                  Row(
                    children: [
                      const Text('X:'),
                      Expanded(
                        child: Slider(
                          value: _stampOffset.dx,
                          onChanged: (v) => setState(() => _stampOffset = Offset(v, _stampOffset.dy)),
                        ),
                      ),
                      const Text('Y:'),
                      Expanded(
                        child: Slider(
                          value: _stampOffset.dy,
                          onChanged: (v) => setState(() => _stampOffset = Offset(_stampOffset.dx, v)),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Text('Width:'),
                      Expanded(
                        child: Slider(
                          value: _stampW,
                          min: 0.05,
                          onChanged: (v) => setState(() => _stampW = v),
                        ),
                      ),
                      const Text('Height:'),
                      Expanded(
                        child: Slider(
                          value: _stampH,
                          min: 0.02,
                          onChanged: (v) => setState(() => _stampH = v),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: ElevatedButton.icon(
              onPressed: (_file != null && !_isProcessing) ? _applySignature : null,
              icon: _isProcessing
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.check),
              label: Text(_isProcessing ? 'Applying…' : 'Apply Signature & Save'),
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawSignatureTab extends StatefulWidget {
  final GlobalKey canvasKey;
  final List<Offset?> points;
  final ValueChanged<List<Offset?>> onPointsChanged;

  const _DrawSignatureTab({
    required this.canvasKey,
    required this.points,
    required this.onPointsChanged,
  });

  @override
  State<_DrawSignatureTab> createState() => _DrawSignatureTabState();
}

class _DrawSignatureTabState extends State<_DrawSignatureTab> {
  final List<Offset?> _pts = [];

  @override
  void initState() {
    super.initState();
    _pts.addAll(widget.points);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: RepaintBoundary(
              key: widget.canvasKey,
              child: GestureDetector(
                onPanUpdate: (d) {
                  setState(() => _pts.add(d.localPosition));
                  widget.onPointsChanged(List.from(_pts));
                },
                onPanEnd: (_) {
                  setState(() => _pts.add(null)); // null = pen up
                  widget.onPointsChanged(List.from(_pts));
                },
                child: CustomPaint(
                  painter: _SignaturePainter(_pts),
                  child: Container(),
                ),
              ),
            ),
          ),
        ),
        TextButton.icon(
          onPressed: () {
            setState(() => _pts.clear());
            widget.onPointsChanged([]);
          },
          icon: const Icon(Icons.clear),
          label: const Text('Clear'),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _SignaturePainter extends CustomPainter {
  final List<Offset?> points;
  _SignaturePainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != null && points[i + 1] != null) {
        canvas.drawLine(points[i]!, points[i + 1]!, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_SignaturePainter old) => true;
}

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide ImageProvider;
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'ocr_service.dart';
import '../../core/file_utils.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _cameraReady = false;
  bool _isCapturing = false;
  bool _isBuilding = false;
  bool _ocrEnabled = true;
  String _buildStatus = '';

  final List<File> _capturedPages = [];
  final OcrService _ocrService = OcrService();

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    _cameras = await availableCameras();
    if (_cameras.isEmpty) return;
    _cameraController = CameraController(
      _cameras.first,
      ResolutionPreset.high,
      enableAudio: false,
    );
    await _cameraController!.initialize();
    if (mounted) setState(() => _cameraReady = true);
  }

  Future<void> _capture() async {
    if (_cameraController == null || !_cameraReady || _isCapturing) return;
    setState(() => _isCapturing = true);
    try {
      final xFile = await _cameraController!.takePicture();
      setState(() => _capturedPages.add(File(xFile.path)));
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  Future<void> _buildPdf() async {
    if (_capturedPages.isEmpty) return;
    setState(() {
      _isBuilding = true;
      _buildStatus = 'Building PDF…';
    });

    try {
      final doc = PdfDocument();

      for (int i = 0; i < _capturedPages.length; i++) {
        setState(() => _buildStatus = 'Processing page ${i + 1}/${_capturedPages.length}…');
        final imgBytes = _capturedPages[i].readAsBytesSync();
        final bitmap = PdfBitmap(imgBytes);
        doc.pageSettings.size = Size(bitmap.width.toDouble(), bitmap.height.toDouble());
        doc.pageSettings.margins.all = 0;
        final page = doc.pages.add();
        final clientSize = page.getClientSize();
        page.graphics.drawImage(bitmap, Rect.fromLTWH(0, 0, clientSize.width, clientSize.height));

        // Optional OCR: embed invisible text layer
        if (_ocrEnabled) {
          setState(() => _buildStatus = 'OCR page ${i + 1}…');
          try {
            final words = await _ocrService.recognizeFile(_capturedPages[i].path);
            final mapped = OcrService.mapToPdfSpace(
              words,
              imageWidth: bitmap.width.toDouble(),
              imageHeight: bitmap.height.toDouble(),
              pdfWidth: clientSize.width,
              pdfHeight: clientSize.height,
            );
            // Draw invisible text (transparent brush) for searchability
            final font = PdfStandardFont(PdfFontFamily.helvetica, 8);
            for (final w in mapped) {
              page.graphics.drawString(
                w.text,
                font,
                brush: PdfSolidBrush(PdfColor(255, 255, 255, 0)), // fully transparent
                bounds: Rect.fromLTWH(w.boundingBox.left, w.boundingBox.top,
                    w.boundingBox.width, w.boundingBox.height),
              );
            }
          } catch (_) {
            // OCR failure is non-fatal — page image is still included
          }
        }
      }

      final result = await doc.save();
      doc.dispose();

      final outPath = await FileUtils.getOutputPath('scan.pdf');
      await File(outPath).writeAsBytes(result);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Saved ${_capturedPages.length}-page PDF!'),
          action: SnackBarAction(
            label: 'Share',
            onPressed: () => SharePlus.instance.share(ShareParams(files: [XFile(outPath)])),
          ),
        ));
        setState(() => _capturedPages.clear());
      }
    } finally {
      if (mounted) setState(() => _isBuilding = false);
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _ocrService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan to PDF'),
        actions: [
          // OCR toggle
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Row(
              children: [
                const Text('OCR', style: TextStyle(color: Colors.white)),
                Switch(
                  value: _ocrEnabled,
                  onChanged: (v) => setState(() => _ocrEnabled = v),
                  activeColor: Colors.greenAccent,
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Camera preview
          Expanded(
            flex: 3,
            child: _cameraReady
                ? CameraPreview(_cameraController!)
                : const Center(child: CircularProgressIndicator()),
          ),
          // Status / building progress
          if (_isBuilding)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                  const SizedBox(width: 8),
                  Text(_buildStatus),
                ],
              ),
            ),
          // Captured page thumbnails
          if (_capturedPages.isNotEmpty)
            SizedBox(
              height: 90,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                itemCount: _capturedPages.length,
                itemBuilder: (ctx, i) => Stack(
                  children: [
                    Container(
                      width: 65,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        image: DecorationImage(
                          image: FileImage(_capturedPages[i]),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      right: 8,
                      child: GestureDetector(
                        onTap: () => setState(() => _capturedPages.removeAt(i)),
                        child: const CircleAvatar(
                          radius: 10,
                          backgroundColor: Colors.red,
                          child: Icon(Icons.close, size: 12, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          // Bottom controls
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Capture button
                GestureDetector(
                  onTap: _capture,
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _isCapturing ? Colors.grey : Colors.white,
                      border: Border.all(color: Colors.grey.shade400, width: 3),
                    ),
                    child: _isCapturing
                        ? const Padding(
                            padding: EdgeInsets.all(18),
                            child: CircularProgressIndicator(strokeWidth: 3),
                          )
                        : const Icon(Icons.camera_alt, size: 32, color: Colors.black),
                  ),
                ),
                // Build PDF button
                ElevatedButton.icon(
                  onPressed: (_capturedPages.isNotEmpty && !_isBuilding) ? _buildPdf : null,
                  icon: const Icon(Icons.picture_as_pdf),
                  label: Text('Build PDF (${_capturedPages.length})'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

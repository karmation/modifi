import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:image/image.dart' as img;
import '../../core/file_utils.dart';

class PdfToImageScreen extends ConsumerStatefulWidget {
  const PdfToImageScreen({super.key});

  @override
  ConsumerState<PdfToImageScreen> createState() => _PdfToImageScreenState();
}

class _PdfToImageScreenState extends ConsumerState<PdfToImageScreen> {
  File? _file;
  bool _isProcessing = false;
  String _format = 'jpeg';
  int _dpi = 150;
  int _progress = 0;
  int _total = 0;

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null && result.files.single.path != null) {
      setState(() {
        _file = File(result.files.single.path!);
        _progress = 0;
        _total = 0;
      });
    }
  }

  Future<void> _rasterize() async {
    if (_file == null) return;
    setState(() {
      _isProcessing = true;
      _progress = 0;
    });

    try {
      final doc = await PdfDocument.openFile(_file!.path);
      final pageCount = doc.pages.length;
      setState(() => _total = pageCount);

      final baseName = _file!.path.split(Platform.pathSeparator).last.replaceAll('.pdf', '');

      for (int i = 0; i < pageCount; i++) {
        final page = doc.pages[i];
        final scale = _dpi / 72.0;
        final image = await page.render(
          width: (page.width * scale).toInt(),
          height: (page.height * scale).toInt(),
        );

        if (image != null) {
          final bytes = image.pixels; // Raw RGBA bytes
          // Encode to target format
          final dartImg = img.Image.fromBytes(
            width: image.width,
            height: image.height,
            bytes: bytes.buffer,
            numChannels: 4,
          );
          List<int> encoded;
          String ext;
          if (_format == 'png') {
            encoded = img.encodePng(dartImg);
            ext = 'png';
          } else {
            encoded = img.encodeJpg(dartImg, quality: 90);
            ext = 'jpg';
          }
          final outPath =
              await FileUtils.generateUniqueFilePath('${baseName}_page${i + 1}', ext);
          await File(outPath).writeAsBytes(encoded);
          image.dispose();
        }
        if (mounted) setState(() => _progress = i + 1);
      }

      doc.dispose();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$pageCount images saved to Modifi!')),
        );
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PDF → Images')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_file == null)
              Expanded(
                child: Center(
                  child: ElevatedButton.icon(
                    onPressed: _pickFile,
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Select PDF'),
                  ),
                ),
              )
            else ...[
              Card(
                child: ListTile(
                  leading: const Icon(Icons.picture_as_pdf, color: Colors.red, size: 40),
                  title: Text(_file!.path.split(Platform.pathSeparator).last,
                      overflow: TextOverflow.ellipsis),
                  trailing: IconButton(icon: const Icon(Icons.swap_horiz), onPressed: _pickFile),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _format,
                      decoration: const InputDecoration(labelText: 'Format', border: OutlineInputBorder()),
                      items: const [
                        DropdownMenuItem(value: 'jpeg', child: Text('JPEG')),
                        DropdownMenuItem(value: 'png', child: Text('PNG')),
                      ],
                      onChanged: (v) => setState(() => _format = v!),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _dpi,
                      decoration: const InputDecoration(labelText: 'Quality (DPI)', border: OutlineInputBorder()),
                      items: const [
                        DropdownMenuItem(value: 72, child: Text('72 DPI (Draft)')),
                        DropdownMenuItem(value: 150, child: Text('150 DPI (Standard)')),
                        DropdownMenuItem(value: 300, child: Text('300 DPI (High)')),
                      ],
                      onChanged: (v) => setState(() => _dpi = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              if (_isProcessing) ...[
                LinearProgressIndicator(value: _total > 0 ? _progress / _total : null),
                const SizedBox(height: 8),
                Text('Processing page $_progress of $_total...', textAlign: TextAlign.center),
                const SizedBox(height: 16),
              ],
              const Spacer(),
              ElevatedButton(
                onPressed: _isProcessing ? null : _rasterize,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                ),
                child: _isProcessing
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Convert to Images'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

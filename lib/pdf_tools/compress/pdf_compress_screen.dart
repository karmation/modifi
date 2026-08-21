import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../core/pdf_service.dart';
import '../../core/file_utils.dart';

class PdfCompressScreen extends ConsumerStatefulWidget {
  const PdfCompressScreen({super.key});

  @override
  ConsumerState<PdfCompressScreen> createState() => _PdfCompressScreenState();
}

class _PdfCompressScreenState extends ConsumerState<PdfCompressScreen> {
  File? _file;
  bool _isProcessing = false;
  String _preset = 'recommended'; // 'low', 'recommended', 'extreme'
  int? _originalSize;

  static const _presetQualities = {
    'low': 60,
    'recommended': 40,
    'extreme': 15,
  };

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null && result.files.single.path != null) {
      final f = File(result.files.single.path!);
      setState(() {
        _file = f;
        _originalSize = f.lengthSync();
      });
    }
  }

  Future<void> _compress() async {
    if (_file == null) return;
    setState(() => _isProcessing = true);
    try {
      final quality = _presetQualities[_preset]!;
      final bytes = await PdfService.compressPdf(_file!.path, quality);
      if (bytes != null) {
        final outPath = await FileUtils.generateUniqueFilePath('compressed', 'pdf');
        await File(outPath).writeAsBytes(bytes);
        final newSize = bytes.length;
        if (mounted) {
          final saving = ((_originalSize! - newSize) / _originalSize! * 100).toStringAsFixed(1);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Saved! Size reduced by $saving%'),
              action: SnackBarAction(
                label: 'Share',
                onPressed: () => SharePlus.instance.share(
                  ShareParams(files: [XFile(outPath)]),
                ),
              ),
            ),
          );
        }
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
      appBar: AppBar(title: const Text('Compress PDF')),
      body: Column(
        children: [
          if (_isProcessing) const LinearProgressIndicator(),
          Expanded(
            child: _file == null
                ? Center(
                    child: ElevatedButton.icon(
                      onPressed: _pickFile,
                      icon: const Icon(Icons.upload_file),
                      label: const Text('Select PDF'),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.picture_as_pdf, color: Colors.red, size: 40),
                            title: Text(_file!.path.split(Platform.pathSeparator).last,
                                overflow: TextOverflow.ellipsis),
                            subtitle: Text(
                                'Original size: ${(_originalSize! / 1024 / 1024).toStringAsFixed(2)} MB'),
                            trailing: IconButton(
                              icon: const Icon(Icons.swap_horiz),
                              onPressed: _pickFile,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text('Compression Preset',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 12),
                        ...['low', 'recommended', 'extreme'].map((preset) {
                          final labels = {
                            'low': ('Low', 'Better quality, larger file'),
                            'recommended': ('Recommended', 'Good balance of size and quality'),
                            'extreme': ('Extreme', 'Smallest size, may reduce quality'),
                          };
                          final (title, subtitle) = labels[preset]!;
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            color: _preset == preset
                                ? Theme.of(context).colorScheme.primaryContainer
                                : null,
                            child: RadioListTile<String>(
                              title: Text(title),
                              subtitle: Text(subtitle),
                              value: preset,
                              groupValue: _preset,
                              onChanged: (v) => setState(() => _preset = v!),
                            ),
                          );
                        }),
                        const Spacer(),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isProcessing ? null : _compress,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.all(16),
                              backgroundColor: Theme.of(context).colorScheme.primary,
                              foregroundColor: Theme.of(context).colorScheme.onPrimary,
                            ),
                            child: _isProcessing
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text('Compress & Save'),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/pdf_service.dart';
import '../../core/file_utils.dart';

class PdfRepairScreen extends ConsumerStatefulWidget {
  const PdfRepairScreen({super.key});

  @override
  ConsumerState<PdfRepairScreen> createState() => _PdfRepairScreenState();
}

class _PdfRepairScreenState extends ConsumerState<PdfRepairScreen> {
  File? _file;
  bool _isProcessing = false;
  bool? _repairSuccess;

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null && result.files.single.path != null) {
      setState(() {
        _file = File(result.files.single.path!);
        _repairSuccess = null;
      });
    }
  }

  Future<void> _repair() async {
    if (_file == null) return;
    setState(() {
      _isProcessing = true;
      _repairSuccess = null;
    });

    try {
      final bytes = await PdfService.repairPdf(_file!.path);
      if (bytes != null) {
        final outPath = await FileUtils.generateUniqueFilePath('repaired', 'pdf');
        await File(outPath).writeAsBytes(bytes);
        setState(() => _repairSuccess = true);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('PDF repaired and saved to Modifi!')),
          );
        }
      } else {
        setState(() => _repairSuccess = false);
      }
    } catch (e) {
      setState(() => _repairSuccess = false);
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Repair PDF')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.build_circle_outlined, size: 80, color: Colors.orange),
            const SizedBox(height: 16),
            const Text(
              'Repair PDF',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Attempts to recover a corrupted or malformed PDF file.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            if (_file != null)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
                  title: Text(_file!.path.split(Platform.pathSeparator).last,
                      overflow: TextOverflow.ellipsis),
                  trailing: const Icon(Icons.check, color: Colors.green),
                ),
              ),
            const SizedBox(height: 16),
            if (_repairSuccess == false)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade300),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Could not repair this PDF. The file may be too severely corrupted.',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ),
            if (_repairSuccess == true)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade300),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.check_circle_outline, color: Colors.green),
                    SizedBox(width: 12),
                    Expanded(child: Text('PDF repaired successfully!', style: TextStyle(color: Colors.green))),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: _pickFile,
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Select PDF'),
                ),
                if (_file != null) ...[
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: _isProcessing ? null : _repair,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                    ),
                    child: _isProcessing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Text('Repair'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

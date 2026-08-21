import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/pdf_service.dart';
import '../core/widgets/page_thumbnail_grid.dart';
import '../../core/file_utils.dart';

class ReorderRotateScreen extends ConsumerStatefulWidget {
  const ReorderRotateScreen({super.key});

  @override
  ConsumerState<ReorderRotateScreen> createState() => _ReorderRotateScreenState();
}

class _ReorderRotateScreenState extends ConsumerState<ReorderRotateScreen> {
  File? _file;
  bool _isProcessing = false;
  List<int> _pageOrder = [];
  final Map<int, int> _rotations = {};

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null && result.files.single.path != null) {
      setState(() {
        _file = File(result.files.single.path!);
        _pageOrder = [];
        _rotations.clear();
      });
    }
  }

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex--;
      final item = _pageOrder.removeAt(oldIndex);
      _pageOrder.insert(newIndex, item);
    });
  }

  void _onRotate(int pageIndex) {
    setState(() {
      final current = _rotations[pageIndex] ?? 0;
      _rotations[pageIndex] = (current + 90) % 360;
    });
  }

  Future<void> _save() async {
    if (_file == null) return;
    setState(() => _isProcessing = true);
    try {
      String currentPath = _file!.path;

      // Apply rotations first
      if (_rotations.isNotEmpty) {
        final bytes = await PdfService.rotatePages(currentPath, _rotations);
        if (bytes != null) {
          final tmpPath = await FileUtils.generateUniqueFilePath('rotated_tmp', 'pdf');
          await File(tmpPath).writeAsBytes(bytes);
          currentPath = tmpPath;
        }
      }

      // Apply reorder
      if (_pageOrder.isNotEmpty) {
        final bytes = await PdfService.reorderPages(currentPath, _pageOrder);
        if (bytes != null) {
          final outPath = await FileUtils.generateUniqueFilePath('reordered', 'pdf');
          await File(outPath).writeAsBytes(bytes);
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PDF saved with new page order and rotations!')),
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
      appBar: AppBar(
        title: const Text('Reorder & Rotate Pages'),
        actions: [
          if (_file != null)
            TextButton(
              onPressed: _isProcessing ? null : _save,
              child: const Text('Save'),
            ),
        ],
      ),
      body: _file == null
          ? Center(
              child: ElevatedButton.icon(
                onPressed: _pickFile,
                icon: const Icon(Icons.upload_file),
                label: const Text('Select PDF'),
              ),
            )
          : Column(
              children: [
                if (_isProcessing) const LinearProgressIndicator(),
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: Text(
                    'Drag pages to reorder. Tap \u21bb to rotate 90°.',
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  child: ReorderRotatePageThumbnailGrid(
                    pdfPath: _file!.path,
                    onReorder: _onReorder,
                    onRotate: _onRotate,
                  ),
                ),
              ],
            ),
    );
  }
}

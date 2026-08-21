import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/pdf_service.dart';
import '../core/widgets/page_thumbnail_grid.dart';
import '../../core/file_utils.dart';

class RemoveExtractScreen extends ConsumerStatefulWidget {
  const RemoveExtractScreen({super.key});

  @override
  ConsumerState<RemoveExtractScreen> createState() => _RemoveExtractScreenState();
}

class _RemoveExtractScreenState extends ConsumerState<RemoveExtractScreen> {
  File? _file;
  bool _isProcessing = false;
  Set<int> _selectedPages = {};

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null && result.files.single.path != null) {
      setState(() {
        _file = File(result.files.single.path!);
        _selectedPages = {};
      });
    }
  }

  Future<void> _removePages() async {
    if (_file == null || _selectedPages.isEmpty) return;
    setState(() => _isProcessing = true);
    try {
      final bytes = await PdfService.removePages(_file!.path, _selectedPages.toList());
      if (bytes != null) {
        final outPath = await FileUtils.generateUniqueFilePath('removed_pages', 'pdf');
        await File(outPath).writeAsBytes(bytes);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Saved (${_selectedPages.length} pages removed)!')),
          );
          setState(() => _selectedPages = {});
        }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _extractPages() async {
    if (_file == null || _selectedPages.isEmpty) return;
    setState(() => _isProcessing = true);
    try {
      final bytes = await PdfService.extractPages(_file!.path, _selectedPages.toList());
      if (bytes != null) {
        final outPath = await FileUtils.generateUniqueFilePath('extracted_pages', 'pdf');
        await File(outPath).writeAsBytes(bytes);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Extracted ${_selectedPages.length} pages to Modifi!')),
          );
          setState(() => _selectedPages = {});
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
      appBar: AppBar(
        title: Text(_selectedPages.isEmpty
            ? 'Remove / Extract Pages'
            : '${_selectedPages.length} selected'),
        actions: [
          if (_selectedPages.isNotEmpty) ...[
            TextButton.icon(
              onPressed: _isProcessing ? null : _removePages,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Remove'),
            ),
            TextButton.icon(
              onPressed: _isProcessing ? null : _extractPages,
              icon: const Icon(Icons.file_download_outlined),
              label: const Text('Extract'),
            ),
          ],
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
                  child: Text('Tap pages to select them, then choose Remove or Extract.',
                      textAlign: TextAlign.center),
                ),
                Expanded(
                  child: SelectablePageThumbnailGrid(
                    pdfPath: _file!.path,
                    onSelectionChanged: (sel) => setState(() => _selectedPages = sel),
                  ),
                ),
              ],
            ),
    );
  }
}

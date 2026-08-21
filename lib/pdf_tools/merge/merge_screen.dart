import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../core/pdf_service.dart';
import '../../core/file_utils.dart';

class MergeScreen extends ConsumerStatefulWidget {
  const MergeScreen({super.key});

  @override
  ConsumerState<MergeScreen> createState() => _MergeScreenState();
}

class _MergeScreenState extends ConsumerState<MergeScreen> {
  final List<File> _files = [];
  bool _isProcessing = false;
  String? _outputPath;

  Future<void> _pickFiles() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      allowMultiple: true,
    );
    if (result != null) {
      setState(() {
        _files.addAll(result.paths.where((p) => p != null).map((p) => File(p!)));
      });
    }
  }

  Future<void> _merge() async {
    if (_files.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least 2 PDF files')),
      );
      return;
    }
    setState(() => _isProcessing = true);

    try {
      final bytes = await PdfService.mergePdfs(_files.map((f) => f.path).toList());
      if (bytes != null) {
        final outPath = await FileUtils.generateUniqueFilePath('merged', 'pdf');
        await File(outPath).writeAsBytes(bytes);
        setState(() => _outputPath = outPath);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Merged PDF saved to Modifi!'),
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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error merging PDFs: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Merge PDFs'),
        actions: [
          if (_files.length >= 2)
            TextButton(
              onPressed: _isProcessing ? null : _merge,
              child: const Text('Merge'),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${_files.length} file(s) — drag to reorder',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _pickFiles,
                  icon: const Icon(Icons.add),
                  label: const Text('Add PDF'),
                ),
              ],
            ),
          ),
          if (_isProcessing)
            const LinearProgressIndicator(),
          Expanded(
            child: _files.isEmpty
                ? const Center(child: Text('No PDFs selected.\nTap "Add PDF" to start.', textAlign: TextAlign.center))
                : ReorderableListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _files.length,
                    onReorder: (oldIndex, newIndex) {
                      setState(() {
                        if (newIndex > oldIndex) newIndex--;
                        final item = _files.removeAt(oldIndex);
                        _files.insert(newIndex, item);
                      });
                    },
                    itemBuilder: (context, index) {
                      final file = _files[index];
                      final name = file.path.split(Platform.pathSeparator).last;
                      return ListTile(
                        key: ValueKey(file.path + index.toString()),
                        leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
                        title: Text(name, overflow: TextOverflow.ellipsis),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.drag_handle),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => setState(() => _files.removeAt(index)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

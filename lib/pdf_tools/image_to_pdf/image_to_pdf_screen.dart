import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../core/pdf_service.dart';
import '../../core/file_utils.dart';

class ImageToPdfScreen extends ConsumerStatefulWidget {
  const ImageToPdfScreen({super.key});

  @override
  ConsumerState<ImageToPdfScreen> createState() => _ImageToPdfScreenState();
}

class _ImageToPdfScreenState extends ConsumerState<ImageToPdfScreen> {
  final List<File> _images = [];
  bool _isProcessing = false;
  String _pageSize = 'a4';
  String _orientation = 'portrait';

  Future<void> _pickImages() async {
    final result = await FilePicker.pickFiles(
      type: FileType.image,
      allowMultiple: true,
    );
    if (result != null) {
      setState(() {
        _images.addAll(result.paths.where((p) => p != null).map((p) => File(p!)));
      });
    }
  }

  Future<void> _generate() async {
    if (_images.isEmpty) return;
    setState(() => _isProcessing = true);

    try {
      final bytes = await PdfService.imagesToPdf(
        _images.map((f) => f.path).toList(),
        _pageSize,
        _orientation,
      );
      if (bytes != null) {
        final outPath = await FileUtils.generateUniqueFilePath('images_to_pdf', 'pdf');
        await File(outPath).writeAsBytes(bytes);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('PDF created with ${_images.length} pages!'),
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
      appBar: AppBar(
        title: const Text('Images → PDF'),
        actions: [
          if (_images.isNotEmpty)
            TextButton(
              onPressed: _isProcessing ? null : _generate,
              child: const Text('Create PDF'),
            ),
        ],
      ),
      body: Column(
        children: [
          if (_isProcessing) const LinearProgressIndicator(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _pageSize,
                    decoration: const InputDecoration(
                        labelText: 'Page Size', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'a4', child: Text('A4')),
                      DropdownMenuItem(value: 'letter', child: Text('Letter')),
                      DropdownMenuItem(value: 'fit', child: Text('Fit to Image')),
                    ],
                    onChanged: (v) => setState(() => _pageSize = v!),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _orientation,
                    decoration: const InputDecoration(
                        labelText: 'Orientation', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'portrait', child: Text('Portrait')),
                      DropdownMenuItem(value: 'landscape', child: Text('Landscape')),
                    ],
                    onChanged: (v) => setState(() => _orientation = v!),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(child: Text('${_images.length} image(s)')),
                ElevatedButton.icon(
                  onPressed: _pickImages,
                  icon: const Icon(Icons.add_photo_alternate),
                  label: const Text('Add Images'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _images.isEmpty
                ? const Center(child: Text('No images yet.\nTap "Add Images" to start.', textAlign: TextAlign.center))
                : ReorderableListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _images.length,
                    onReorder: (oldIndex, newIndex) {
                      setState(() {
                        if (newIndex > oldIndex) newIndex--;
                        final item = _images.removeAt(oldIndex);
                        _images.insert(newIndex, item);
                      });
                    },
                    itemBuilder: (ctx, i) {
                      return ListTile(
                        key: ValueKey(_images[i].path + i.toString()),
                        leading: SizedBox(
                          width: 48,
                          height: 48,
                          child: Image.file(_images[i], fit: BoxFit.cover),
                        ),
                        title: Text(
                          _images[i].path.split(Platform.pathSeparator).last,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.drag_handle),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => setState(() => _images.removeAt(i)),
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

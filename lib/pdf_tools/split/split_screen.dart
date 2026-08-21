import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/pdf_service.dart';
import '../core/widgets/page_thumbnail_grid.dart';
import '../../core/file_utils.dart';

class SplitScreen extends ConsumerStatefulWidget {
  const SplitScreen({super.key});

  @override
  ConsumerState<SplitScreen> createState() => _SplitScreenState();
}

class _SplitScreenState extends ConsumerState<SplitScreen> {
  File? _file;
  bool _isProcessing = false;
  String _splitMode = 'ranges'; // 'ranges' or 'every_n'
  int _everyN = 1;
  final TextEditingController _rangesController =
      TextEditingController(text: '1-5, 6-10');
  int _pageCount = 0;

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null && result.files.single.path != null) {
      setState(() {
        _file = File(result.files.single.path!);
        _pageCount = 0;
      });
    }
  }

  List<List<int>> _parseRanges(String input, int pageCount) {
    final ranges = <List<int>>[];
    for (final part in input.split(',')) {
      final trimmed = part.trim();
      if (trimmed.contains('-')) {
        final bounds = trimmed.split('-');
        if (bounds.length == 2) {
          final start = (int.tryParse(bounds[0].trim()) ?? 1) - 1;
          final end = (int.tryParse(bounds[1].trim()) ?? pageCount) - 1;
          ranges.add([start.clamp(0, pageCount - 1), end.clamp(0, pageCount - 1)]);
        }
      } else {
        final page = (int.tryParse(trimmed) ?? 1) - 1;
        ranges.add([page.clamp(0, pageCount - 1), page.clamp(0, pageCount - 1)]);
      }
    }
    return ranges;
  }

  Future<void> _split() async {
    if (_file == null || _pageCount == 0) return;
    setState(() => _isProcessing = true);

    List<List<int>> ranges;
    if (_splitMode == 'every_n') {
      ranges = [];
      for (int start = 0; start < _pageCount; start += _everyN) {
        ranges.add([start, (start + _everyN - 1).clamp(0, _pageCount - 1)]);
      }
    } else {
      ranges = _parseRanges(_rangesController.text, _pageCount);
    }

    try {
      final results = await PdfService.splitPdf(_file!.path, ranges);
      for (int i = 0; i < results.length; i++) {
        final outPath = await FileUtils.generateUniqueFilePath('split_part${i + 1}', 'pdf');
        await File(outPath).writeAsBytes(results[i]);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Split into ${results.length} PDFs, saved to Modifi!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Split PDF'),
        actions: [
          if (_file != null)
            TextButton(
              onPressed: _isProcessing ? null : _split,
              child: const Text('Split'),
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
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _file!.path.split(Platform.pathSeparator).last,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 16),
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(value: 'ranges', label: Text('By Range')),
                          ButtonSegment(value: 'every_n', label: Text('Every N Pages')),
                        ],
                        selected: {_splitMode},
                        onSelectionChanged: (s) => setState(() => _splitMode = s.first),
                      ),
                      const SizedBox(height: 16),
                      if (_splitMode == 'ranges')
                        TextField(
                          controller: _rangesController,
                          decoration: const InputDecoration(
                            labelText: 'Page ranges (e.g. 1-3, 4-6)',
                            border: OutlineInputBorder(),
                          ),
                        )
                      else
                        Row(
                          children: [
                            const Text('Split every '),
                            SizedBox(
                              width: 60,
                              child: TextFormField(
                                initialValue: '$_everyN',
                                keyboardType: TextInputType.number,
                                onChanged: (v) => _everyN = int.tryParse(v) ?? 1,
                                decoration: const InputDecoration(border: OutlineInputBorder()),
                              ),
                            ),
                            const Text(' pages'),
                          ],
                        ),
                    ],
                  ),
                ),
                const Divider(),
                Expanded(
                  child: SelectablePageThumbnailGrid(
                    pdfPath: _file!.path,
                    onSelectionChanged: (sel) {
                      // Not needed in split mode — ranges are specified textually
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

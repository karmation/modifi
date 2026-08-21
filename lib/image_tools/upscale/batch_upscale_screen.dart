import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/widgets/batch_tool_screen.dart';
import 'upscale_service.dart';
import '../core/image_codec.dart';
import '../../core/file_utils.dart';

class BatchUpscaleScreen extends ConsumerStatefulWidget {
  const BatchUpscaleScreen({super.key});

  @override
  ConsumerState<BatchUpscaleScreen> createState() => _BatchUpscaleScreenState();
}

class _BatchUpscaleScreenState extends ConsumerState<BatchUpscaleScreen> {
  int _scaleFactor = 2;
  final UpscaleService _service = UpscaleService();

  @override
  void initState() {
    super.initState();
    _service.initialize();
  }

  Future<void> _processBatch(List<File> files) async {
    for (var file in files) {
      final ext = file.path.split('.').last.toLowerCase();
      ImageFormat format = ext == 'png' ? ImageFormat.png : ImageFormat.jpeg;
      
      final bytes = await _service.upscaleImage(file.path, _scaleFactor, format);
      
      if (bytes != null) {
        final outPath = await FileUtils.generateUniqueFilePath(
          file.path.split(Platform.pathSeparator).last,
          ext,
        );
        await File(outPath).writeAsBytes(bytes);
      }
    }
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Batch upscaled and saved!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BatchToolScreen(
      title: 'Batch Upscale',
      onProcess: _processBatch,
      bottomSheetBuilder: (context, onProcess, isProcessing) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            boxShadow: const [BoxShadow(blurRadius: 10, color: Colors.black12)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 2, label: Text('2x')),
                  ButtonSegment(value: 4, label: Text('4x')),
                ],
                selected: {_scaleFactor},
                onSelectionChanged: (set) => setState(() => _scaleFactor = set.first),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isProcessing ? null : onProcess,
                  child: isProcessing
                      ? const CircularProgressIndicator()
                      : const Text('Upscale All'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/widgets/batch_tool_screen.dart';
import 'watermark_service.dart';
import '../../core/file_utils.dart';

class BatchWatermarkScreen extends ConsumerStatefulWidget {
  const BatchWatermarkScreen({super.key});

  @override
  ConsumerState<BatchWatermarkScreen> createState() => _BatchWatermarkScreenState();
}

class _BatchWatermarkScreenState extends ConsumerState<BatchWatermarkScreen> {
  int _opacity = 50;
  String _text = 'Modifi';
  final WatermarkService _service = WatermarkService();

  Future<void> _processBatch(List<File> files) async {
    for (var file in files) {
      try {
        final bytes = await _service.applyTextWatermark(file.path, _text, _opacity);
        
        if (bytes != null) {
          final outPath = await FileUtils.generateUniqueFilePath(
            file.path.split(Platform.pathSeparator).last,
            'jpg',
          );
          await File(outPath).writeAsBytes(bytes);
        }
      } catch (e) {
        debugPrint('Failed to process ${file.path}: $e');
      }
    }
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Batch watermark completed!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BatchToolScreen(
      title: 'Batch Watermark',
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
              TextField(
                decoration: const InputDecoration(labelText: 'Watermark Text'),
                onChanged: (val) => _text = val,
                controller: TextEditingController(text: _text)..selection = TextSelection.collapsed(offset: _text.length),
              ),
              const SizedBox(height: 8),
              Text('Opacity: $_opacity%'),
              Slider(
                value: _opacity.toDouble(),
                min: 1,
                max: 100,
                divisions: 100,
                onChanged: (val) => setState(() => _opacity = val.toInt()),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isProcessing ? null : onProcess,
                  child: isProcessing
                      ? const CircularProgressIndicator()
                      : const Text('Watermark All'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

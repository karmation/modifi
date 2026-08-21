import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/widgets/batch_tool_screen.dart';
import '../core/image_codec.dart';
import '../../core/file_utils.dart';

class BatchCompressScreen extends ConsumerStatefulWidget {
  const BatchCompressScreen({super.key});

  @override
  ConsumerState<BatchCompressScreen> createState() => _BatchCompressScreenState();
}

class _BatchCompressScreenState extends ConsumerState<BatchCompressScreen> {
  int _quality = 80;

  Future<void> _processBatch(List<File> files) async {
    for (var file in files) {
      final ext = file.path.split('.').last.toLowerCase();
      ImageFormat format = ImageFormat.jpeg;
      if (ext == 'png') format = ImageFormat.png;
      else if (ext == 'webp') format = ImageFormat.webp;
      else if (ext == 'heic') format = ImageFormat.heic;
      else if (ext == 'gif') format = ImageFormat.gif;
      
      final codec = ImageProcessor.getCodecForFormat(format);
      
      final bytes = await codec.compress(
        imagePath: file.path,
        quality: _quality,
        format: format,
      );
      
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
        const SnackBar(content: Text('Batch processed and saved!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BatchToolScreen(
      title: 'Batch Compress',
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
              Text('Quality: $_quality%'),
              Slider(
                value: _quality.toDouble(),
                min: 1,
                max: 100,
                divisions: 100,
                onChanged: (val) => setState(() => _quality = val.toInt()),
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isProcessing ? null : onProcess,
                  child: isProcessing
                      ? const CircularProgressIndicator()
                      : const Text('Compress All'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}


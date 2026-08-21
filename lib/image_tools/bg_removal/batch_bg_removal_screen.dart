import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/widgets/batch_tool_screen.dart';
import 'bg_removal_service.dart';
import '../../core/file_utils.dart';

class BatchBgRemovalScreen extends ConsumerStatefulWidget {
  const BatchBgRemovalScreen({super.key});

  @override
  ConsumerState<BatchBgRemovalScreen> createState() => _BatchBgRemovalScreenState();
}

class _BatchBgRemovalScreenState extends ConsumerState<BatchBgRemovalScreen> {
  final BgRemovalService _service = BgRemovalService();

  @override
  void initState() {
    super.initState();
    _service.initialize();
  }

  Future<void> _processBatch(List<File> files) async {
    for (var file in files) {
      try {
        final bytes = await _service.removeBackground(file.path);
        
        if (bytes != null) {
          final outPath = await FileUtils.generateUniqueFilePath(
            file.path.split(Platform.pathSeparator).last,
            'png',
          );
          await File(outPath).writeAsBytes(bytes);
        }
      } catch (e) {
        debugPrint('Failed to process ${file.path}: $e');
      }
    }
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Batch background removal completed!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BatchToolScreen(
      title: 'Batch BG Removal',
      onProcess: _processBatch,
      bottomSheetBuilder: (context, onProcess, isProcessing) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            boxShadow: const [BoxShadow(blurRadius: 10, color: Colors.black12)],
          ),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isProcessing ? null : onProcess,
              child: isProcessing
                  ? const CircularProgressIndicator()
                  : const Text('Remove Background All (PNG)'),
            ),
          ),
        );
      },
    );
  }
}

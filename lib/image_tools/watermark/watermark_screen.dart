import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'watermark_service.dart';
import '../../core/file_utils.dart';

class WatermarkScreen extends ConsumerStatefulWidget {
  const WatermarkScreen({super.key});

  @override
  ConsumerState<WatermarkScreen> createState() => _WatermarkScreenState();
}

class _WatermarkScreenState extends ConsumerState<WatermarkScreen> {
  File? _selectedFile;
  bool _isProcessing = false;
  int _opacity = 50;
  String _text = 'Modifi';
  final WatermarkService _service = WatermarkService();

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFiles(type: FileType.image);
    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
      });
    }
  }

  Future<void> _processImage() async {
    if (_selectedFile == null) return;
    setState(() => _isProcessing = true);
    
    try {
      final bytes = await _service.applyTextWatermark(_selectedFile!.path, _text, _opacity);
      
      if (bytes != null) {
        final outPath = await FileUtils.generateUniqueFilePath(
          _selectedFile!.path.split(Platform.pathSeparator).last,
          'jpg',
        );
        await File(outPath).writeAsBytes(bytes);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Watermarked image saved!')),
          );
        }
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Watermark')),
      body: Column(
        children: [
          Expanded(
            child: _selectedFile != null
                ? Image.file(_selectedFile!, fit: BoxFit.contain)
                : Center(
                    child: ElevatedButton.icon(
                      onPressed: _pickFile,
                      icon: const Icon(Icons.add_photo_alternate),
                      label: const Text('Select Image'),
                    ),
                  ),
          ),
          if (_selectedFile != null) _buildBottomSheet(),
        ],
      ),
    );
  }

  Widget _buildBottomSheet() {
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
              onPressed: _isProcessing ? null : _processImage,
              child: _isProcessing
                  ? const CircularProgressIndicator()
                  : const Text('Apply Watermark & Save'),
            ),
          ),
        ],
      ),
    );
  }
}

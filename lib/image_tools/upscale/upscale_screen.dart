import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'upscale_service.dart';
import '../core/image_codec.dart';
import '../../core/file_utils.dart';

class UpscaleScreen extends ConsumerStatefulWidget {
  const UpscaleScreen({super.key});

  @override
  ConsumerState<UpscaleScreen> createState() => _UpscaleScreenState();
}

class _UpscaleScreenState extends ConsumerState<UpscaleScreen> {
  File? _selectedFile;
  bool _isProcessing = false;
  int _scaleFactor = 2;
  final UpscaleService _service = UpscaleService();
  bool _modelInitialized = false;

  @override
  void initState() {
    super.initState();
    _initService();
  }

  Future<void> _initService() async {
    await _service.initialize();
    setState(() => _modelInitialized = true);
  }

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
      final ext = _selectedFile!.path.split('.').last.toLowerCase();
      ImageFormat format = ext == 'png' ? ImageFormat.png : ImageFormat.jpeg;
      
      final bytes = await _service.upscaleImage(_selectedFile!.path, _scaleFactor, format);
      
      if (bytes != null) {
        final outPath = await FileUtils.generateUniqueFilePath(
          _selectedFile!.path.split(Platform.pathSeparator).last,
          ext,
        );
        await File(outPath).writeAsBytes(bytes);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Upscaled image saved!')),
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
      appBar: AppBar(title: const Text('AI Upscale')),
      body: Column(
        children: [
          if (_modelInitialized && false) // Check true status in real app
            Container(
              padding: const EdgeInsets.all(8),
              color: Colors.amber.withOpacity(0.2),
              child: const Row(
                children: [
                  Icon(Icons.info, color: Colors.amber),
                  SizedBox(width: 8),
                  Expanded(child: Text('AI Model missing. Falling back to Bicubic upscale.')),
                ],
              ),
            ),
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
              onPressed: _isProcessing ? null : _processImage,
              child: _isProcessing
                  ? const CircularProgressIndicator()
                  : const Text('Upscale & Save'),
            ),
          ),
        ],
      ),
    );
  }
}

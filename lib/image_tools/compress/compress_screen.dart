import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/image_codec.dart';
import '../../core/file_utils.dart';
import '../../widgets/before_after_slider.dart';

class CompressScreen extends ConsumerStatefulWidget {
  final bool isConfigureMode;
  const CompressScreen({super.key, this.isConfigureMode = false});

  @override
  ConsumerState<CompressScreen> createState() => _CompressScreenState();
}

class _CompressScreenState extends ConsumerState<CompressScreen> {
  File? _selectedFile;
  int _quality = 80;
  bool _isProcessing = false;
  int? _originalSize;
  int? _estimatedSize;

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFiles(type: FileType.image);
    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      final size = await file.length();
      setState(() {
        _selectedFile = file;
        _originalSize = size;
        _estimatedSize = (size * (_quality / 100)).round();
      });
    }
  }

  Future<void> _processImage() async {
    if (widget.isConfigureMode) {
      Navigator.pop(context, {'action': 'compressImage', 'config': {'quality': _quality}});
      return;
    }

    if (_selectedFile == null) return;
    setState(() => _isProcessing = true);
    
    try {
      final ext = _selectedFile!.path.split('.').last.toLowerCase();
      ImageFormat format = ImageFormat.jpeg;
      if (ext == 'png') format = ImageFormat.png;
      else if (ext == 'webp') format = ImageFormat.webp;
      else if (ext == 'heic') format = ImageFormat.heic;
      else if (ext == 'gif') format = ImageFormat.gif;
      
      final codec = ImageProcessor.getCodecForFormat(format);
      
      // Actual compression happening on background isolate (if dart codec) or native thread
      final bytes = await codec.compress(
        imagePath: _selectedFile!.path,
        quality: _quality,
        format: format,
      );
      
      if (bytes != null) {
        final outPath = await FileUtils.generateUniqueFilePath(
          _selectedFile!.path.split(Platform.pathSeparator).last,
          ext,
        );
        await File(outPath).writeAsBytes(bytes);
      }
    } finally {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved to Modifi folder!')),
        );
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Compress Image')),
      body: Column(
        children: [
          Expanded(
            child: _selectedFile != null
                ? BeforeAfterSlider(
                    beforeImage: Image.file(_selectedFile!, fit: BoxFit.contain),
                    afterImage: ColorFiltered(
                      colorFilter: ColorFilter.mode(Colors.black.withOpacity((100 - _quality) / 200), BlendMode.darken),
                      child: Image.file(_selectedFile!, fit: BoxFit.contain),
                    ),
                  )
                : Center(
                    child: ElevatedButton.icon(
                      onPressed: _pickFile,
                      icon: const Icon(Icons.add_photo_alternate),
                      label: const Text('Select Image'),
                    ),
                  ),
          ),
          if (_selectedFile != null || widget.isConfigureMode) _buildBottomSheet(),
        ],
      ),
    );
  }

  Widget _buildBottomSheet() {
    final bool isAlreadyOptimized = _estimatedSize != null && _originalSize != null && _estimatedSize! >= _originalSize!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: const [BoxShadow(blurRadius: 10, color: Colors.black12)],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Original: ${(_originalSize! / 1024 / 1024).toStringAsFixed(2)} MB'),
              Text('Est: ${(_estimatedSize! / 1024 / 1024).toStringAsFixed(2)} MB', 
                style: TextStyle(color: isAlreadyOptimized ? Colors.red : null)),
            ],
          ),
          if (isAlreadyOptimized)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text('Already optimized. Compressing further may not help.', style: TextStyle(color: Colors.red, fontSize: 12)),
            ),
          Wrap(
            spacing: 8,
            children: [
              ActionChip(label: const Text('WhatsApp'), onPressed: () => _updateQuality(50)),
              ActionChip(label: const Text('Email'), onPressed: () => _updateQuality(70)),
              ActionChip(label: const Text('High'), onPressed: () => _updateQuality(90)),
            ],
          ),
          Slider(
            value: _quality.toDouble(),
            min: 1,
            max: 100,
            divisions: 100,
            label: '$_quality%',
            onChanged: (val) => _updateQuality(val.toInt()),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isProcessing ? null : _processImage,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
              ),
              child: _isProcessing
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(widget.isConfigureMode ? 'Confirm Settings' : 'Compress & Save'),
            ),
          ),
        ],
      ),
    );
  }

  void _updateQuality(int val) {
    setState(() {
      _quality = val;
      _estimatedSize = (_originalSize! * (_quality / 100)).round();
    });
  }
}

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'bg_removal_service.dart';
import '../../core/file_utils.dart';

class BgRemovalScreen extends ConsumerStatefulWidget {
  const BgRemovalScreen({super.key});

  @override
  ConsumerState<BgRemovalScreen> createState() => _BgRemovalScreenState();
}

class _BgRemovalScreenState extends ConsumerState<BgRemovalScreen> {
  File? _selectedFile;
  bool _isProcessing = false;
  bool _modelInitialized = false;
  final BgRemovalService _service = BgRemovalService();
  String? _errorMsg;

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
        _errorMsg = null;
      });
    }
  }

  Future<void> _processImage() async {
    if (_selectedFile == null) return;
    setState(() => _isProcessing = true);
    
    try {
      final bytes = await _service.removeBackground(_selectedFile!.path);
      
      if (bytes != null) {
        final outPath = await FileUtils.generateUniqueFilePath(
          _selectedFile!.path.split(Platform.pathSeparator).last,
          'png', // always export transparent bg as png
        );
        await File(outPath).writeAsBytes(bytes);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Saved with transparent background!')),
          );
        }
      }
    } catch (e) {
      setState(() => _errorMsg = e.toString());
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Background Removal')),
      body: Column(
        children: [
          if (_errorMsg != null)
            Container(
              padding: const EdgeInsets.all(8),
              color: Colors.red.withOpacity(0.2),
              child: Text(_errorMsg!, style: const TextStyle(color: Colors.red)),
            ),
          Expanded(
            child: _selectedFile != null
                ? Container(
                    decoration: const BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage('assets/checkerboard.png'), // Need a dummy asset here later
                        repeat: ImageRepeat.repeat,
                      ),
                    ),
                    child: Image.file(_selectedFile!, fit: BoxFit.contain),
                  )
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
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _isProcessing ? null : _processImage,
          child: _isProcessing
              ? const CircularProgressIndicator()
              : const Text('Remove Background & Save (PNG)'),
        ),
      ),
    );
  }
}

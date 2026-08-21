import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ResizeScreen extends ConsumerStatefulWidget {
  const ResizeScreen({super.key});

  @override
  ConsumerState<ResizeScreen> createState() => _ResizeScreenState();
}

class _ResizeScreenState extends ConsumerState<ResizeScreen> {
  File? _selectedFile;
  bool _isProcessing = false;
  int _width = 1920;
  int _height = 1080;

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFiles(type: FileType.image);
    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Resize Image')),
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
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(labelText: 'Width (px)'),
                  keyboardType: TextInputType.number,
                  onChanged: (val) => _width = int.tryParse(val) ?? _width,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(labelText: 'Height (px)'),
                  keyboardType: TextInputType.number,
                  onChanged: (val) => _height = int.tryParse(val) ?? _height,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isProcessing ? null : () {},
              child: const Text('Resize & Save'),
            ),
          ),
        ],
      ),
    );
  }
}

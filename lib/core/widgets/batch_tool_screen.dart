import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class BatchToolScreen extends StatefulWidget {
  final String title;
  final Widget Function(BuildContext context, VoidCallback onProcess, bool isProcessing) bottomSheetBuilder;
  final Future<void> Function(List<File> files) onProcess;

  const BatchToolScreen({
    super.key,
    required this.title,
    required this.bottomSheetBuilder,
    required this.onProcess,
  });

  @override
  State<BatchToolScreen> createState() => _BatchToolScreenState();
}

class _BatchToolScreenState extends State<BatchToolScreen> {
  final List<File> _files = [];
  bool _isProcessing = false;

  Future<void> _pickFiles() async {
    final result = await FilePicker.pickFiles(
      type: FileType.image,
      allowMultiple: true,
    );
    if (result != null) {
      setState(() {
        _files.addAll(result.paths.where((p) => p != null).map((p) => File(p!)));
      });
    }
  }

  Future<void> _processBatch() async {
    if (_files.isEmpty) return;
    setState(() => _isProcessing = true);
    
    await widget.onProcess(_files);
    
    if (mounted) {
      setState(() {
        _isProcessing = false;
        _files.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: Text('Files selected: ${_files.length}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                ElevatedButton.icon(
                  onPressed: _pickFiles,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Files'),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _files.length,
              itemBuilder: (context, index) {
                return ListTile(
                  leading: const Icon(Icons.image),
                  title: Text(_files[index].path.split(Platform.pathSeparator).last),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      setState(() => _files.removeAt(index));
                    },
                  ),
                );
              },
            ),
          ),
          if (_files.isNotEmpty)
            widget.bottomSheetBuilder(context, _processBatch, _isProcessing),
        ],
      ),
    );
  }
}

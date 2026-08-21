import 'dart:io';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../core/file_utils.dart';

class FileManagerScreen extends StatefulWidget {
  const FileManagerScreen({super.key});

  @override
  State<FileManagerScreen> createState() => _FileManagerScreenState();
}

class _FileManagerScreenState extends State<FileManagerScreen> {
  List<File> _files = [];
  bool _isLoading = true;
  String _filter = 'All'; // All, Images, PDFs

  @override
  void initState() {
    super.initState();
    _loadFiles();
  }

  Future<void> _loadFiles() async {
    setState(() => _isLoading = true);
    try {
      final dirPath = await FileUtils.getOutputDir();
      final dir = Directory(dirPath);
      if (dir.existsSync()) {
        final entities = dir.listSync();
        final files = entities.whereType<File>().toList();
        // Sort by modified date descending
        files.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
        setState(() => _files = files);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteFile(File file) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete File?'),
        content: Text('Are you sure you want to delete ${file.path.split('/').last}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      if (file.existsSync()) {
        file.deleteSync();
        _loadFiles();
      }
    }
  }
  
  Future<void> _renameFile(File file) async {
    final ctrl = TextEditingController(text: file.path.split('/').last);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename File'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Rename')),
        ],
      ),
    );
    
    if (confirm == true && ctrl.text.trim().isNotEmpty) {
      final newPath = '${file.parent.path}/${ctrl.text.trim()}';
      if (file.path != newPath) {
        file.renameSync(newPath);
        _loadFiles();
      }
    }
  }

  List<File> get _filteredFiles {
    if (_filter == 'Images') {
      return _files.where((f) {
        final ext = f.path.split('.').last.toLowerCase();
        return ['jpg', 'jpeg', 'png', 'webp', 'gif'].contains(ext);
      }).toList();
    }
    if (_filter == 'PDFs') {
      return _files.where((f) => f.path.toLowerCase().endsWith('.pdf')).toList();
    }
    return _files;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Files'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (val) => setState(() => _filter = val),
            itemBuilder: (ctx) => [
              const PopupMenuItem(value: 'All', child: Text('All Files')),
              const PopupMenuItem(value: 'Images', child: Text('Images Only')),
              const PopupMenuItem(value: 'PDFs', child: Text('PDFs Only')),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _filteredFiles.isEmpty
              ? Center(child: Text('No $_filter files found in output directory.', style: const TextStyle(color: Colors.grey)))
              : ListView.builder(
                  itemCount: _filteredFiles.length,
                  itemBuilder: (ctx, i) {
                    final file = _filteredFiles[i];
                    final name = file.path.split('/').last;
                    final size = file.lengthSync() / 1024 / 1024; // MB
                    final ext = name.split('.').last.toLowerCase();
                    final isPdf = ext == 'pdf';
                    final date = file.lastModifiedSync();

                    return ListTile(
                      leading: isPdf
                          ? const Icon(Icons.picture_as_pdf, color: Colors.red, size: 40)
                          : Image.file(file, width: 40, height: 40, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.image)),
                      title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text('${size.toStringAsFixed(2)} MB • ${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}'),
                      trailing: PopupMenuButton<String>(
                        onSelected: (val) {
                          if (val == 'share') SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
                          if (val == 'rename') _renameFile(file);
                          if (val == 'delete') _deleteFile(file);
                        },
                        itemBuilder: (ctx) => [
                          const PopupMenuItem(value: 'share', child: Text('Share')),
                          const PopupMenuItem(value: 'rename', child: Text('Rename')),
                          const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: Colors.red))),
                        ],
                      ),
                      onTap: () {
                         // Fallback view/share logic
                         SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
                      },
                    );
                  },
                ),
    );
  }
}

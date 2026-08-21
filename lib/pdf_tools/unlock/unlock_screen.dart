import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../core/pdf_service.dart';
import '../../core/file_utils.dart';

class UnlockScreen extends ConsumerStatefulWidget {
  const UnlockScreen({super.key});

  @override
  ConsumerState<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends ConsumerState<UnlockScreen> {
  File? _file;
  bool _isProcessing = false;
  String? _errorMsg;
  final _pwController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _pwController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null && result.files.single.path != null) {
      setState(() {
        _file = File(result.files.single.path!);
        _errorMsg = null;
      });
    }
  }

  Future<void> _unlock() async {
    final pw = _pwController.text;
    if (_file == null || pw.isEmpty) return;
    setState(() {
      _isProcessing = true;
      _errorMsg = null;
    });
    try {
      final bytes = await PdfService.unlockPdf(_file!.path, pw);
      if (bytes == null) {
        setState(() => _errorMsg = 'Incorrect password. Please try again.');
      } else {
        final outPath = await FileUtils.getOutputPath('unlocked.pdf');
        await File(outPath).writeAsBytes(bytes);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: const Text('PDF unlocked and saved!'),
            action: SnackBarAction(
              label: 'Share',
              onPressed: () => SharePlus.instance.share(ShareParams(files: [XFile(outPath)])),
            ),
          ));
        }
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Unlock PDF')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
                title: Text(_file == null ? 'Tap to select a protected PDF' : _file!.path.split('/').last),
                subtitle: _file == null ? const Text('No file selected') : null,
                onTap: _pickFile,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _pwController,
              obscureText: _obscure,
              decoration: InputDecoration(
                labelText: 'PDF Password',
                border: const OutlineInputBorder(),
                errorText: _errorMsg,
                suffixIcon: IconButton(
                  icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              onSubmitted: (_) => _unlock(),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: (_file != null && !_isProcessing) ? _unlock : null,
              icon: _isProcessing
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.lock_open),
              label: Text(_isProcessing ? 'Unlocking…' : 'Remove Password'),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber.shade200),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.amber, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Unlocking removes password protection. Only unlock files you own or have rights to.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

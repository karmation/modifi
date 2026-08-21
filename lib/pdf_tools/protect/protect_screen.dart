import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../core/pdf_service.dart';
import '../../core/file_utils.dart';

class ProtectScreen extends ConsumerStatefulWidget {
  final bool isConfigureMode;
  const ProtectScreen({super.key, this.isConfigureMode = false});

  @override
  ConsumerState<ProtectScreen> createState() => _ProtectScreenState();
}

class _ProtectScreenState extends ConsumerState<ProtectScreen> {
  File? _file;
  bool _isProcessing = false;
  bool _allowPrint = true;
  bool _allowCopy = false;
  bool _allowEdit = false;

  final _userPwController = TextEditingController();
  final _ownerPwController = TextEditingController();
  bool _obscureUser = true;
  bool _obscureOwner = true;

  @override
  void dispose() {
    _userPwController.dispose();
    _ownerPwController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null && result.files.single.path != null) {
      setState(() => _file = File(result.files.single.path!));
    }
  }

  Future<void> _protect() async {
    final userPw = _userPwController.text.trim();
    if (widget.isConfigureMode) {
      if (userPw.isEmpty) return;
      Navigator.pop(context, {
        'action': 'protectPdf',
        'config': {
          'userPassword': userPw,
          'ownerPassword': _ownerPwController.text.trim(),
          'allowPrint': _allowPrint,
          'allowCopy': _allowCopy,
          'allowEdit': _allowEdit,
        }
      });
      return;
    }

    if (_file == null || userPw.isEmpty) return;
    setState(() => _isProcessing = true);
    try {
      final outPath = await FileUtils.getOutputPath('protected.pdf');
      final bytes = await PdfService.protectPdf(
        _file!.path,
        userPassword: userPw,
        ownerPassword: _ownerPwController.text.trim(),
        allowPrint: _allowPrint,
        allowCopy: _allowCopy,
        allowEdit: _allowEdit,
      );
      if (bytes != null) {
        await File(outPath).writeAsBytes(bytes);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: const Text('PDF protected successfully!'),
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
      appBar: AppBar(title: const Text('Protect PDF')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // File picker
            if (!widget.isConfigureMode)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
                  title: Text(_file == null ? 'Tap to select a PDF' : _file!.path.split('/').last),
                  subtitle: _file == null ? const Text('No file selected') : null,
                  onTap: _pickFile,
                ),
              ),
            if (!widget.isConfigureMode) const SizedBox(height: 24),
            const Text('Passwords', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            TextField(
              controller: _userPwController,
              obscureText: _obscureUser,
              decoration: InputDecoration(
                labelText: 'User Password (to open)',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(_obscureUser ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _obscureUser = !_obscureUser),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ownerPwController,
              obscureText: _obscureOwner,
              decoration: InputDecoration(
                labelText: 'Owner Password (optional, for permissions)',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(_obscureOwner ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _obscureOwner = !_obscureOwner),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Permissions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            SwitchListTile(
              title: const Text('Allow Printing'),
              value: _allowPrint,
              onChanged: (v) => setState(() => _allowPrint = v),
            ),
            SwitchListTile(
              title: const Text('Allow Copying Text'),
              value: _allowCopy,
              onChanged: (v) => setState(() => _allowCopy = v),
            ),
            SwitchListTile(
              title: const Text('Allow Editing'),
              value: _allowEdit,
              onChanged: (v) => setState(() => _allowEdit = v),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: (widget.isConfigureMode || (_file != null && !_isProcessing)) ? _protect : null,
              icon: _isProcessing
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.lock),
              label: Text(_isProcessing ? 'Protecting…' : (widget.isConfigureMode ? 'Confirm Settings' : 'Protect PDF')),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/design_tokens.dart';

class IntentRouterScreen extends StatelessWidget {
  final String filePath;
  final bool isPdf;

  const IntentRouterScreen({super.key, required this.filePath, required this.isPdf});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quick Action')),
      body: Padding(
        padding: const EdgeInsets.all(DesignTokens.spacing24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'What do you want to do with this file?',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: DesignTokens.spacing24),
            if (isPdf) ...[
              _buildIntentOption(context, 'Compress PDF', Icons.compress, DesignTokens.toolBlue, '/pdf-tools/compress'),
              _buildIntentOption(context, 'Protect PDF', Icons.lock, DesignTokens.toolGreen, '/pdf-tools/protect'),
              _buildIntentOption(context, 'PDF to Images', Icons.image, DesignTokens.toolRed, '/pdf-tools/pdf-to-image'),
            ] else ...[
              _buildIntentOption(context, 'Compress Image', Icons.compress, DesignTokens.toolBlue, '/image-tools/compress'),
              _buildIntentOption(context, 'Resize Image', Icons.photo_size_select_large, DesignTokens.toolOrange, '/image-tools/resize'),
              _buildIntentOption(context, 'Remove Background', Icons.person_remove, DesignTokens.toolGreen, '/image-tools/bg-removal'),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildIntentOption(BuildContext context, String title, IconData icon, Color color, String route) {
    return Card(
      margin: const EdgeInsets.only(bottom: DesignTokens.spacing12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(DesignTokens.spacing8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          // Pass the file path to the selected tool route
          context.push(route, extra: filePath);
        },
      ),
    );
  }
}

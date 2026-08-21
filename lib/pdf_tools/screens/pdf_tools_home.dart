import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/design_tokens.dart';

class PdfToolsHome extends StatelessWidget {
  const PdfToolsHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PDF Tools')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16.0),
        mainAxisSpacing: 16.0,
        crossAxisSpacing: 16.0,
        children: [
          // Organize
          _buildToolCard(context, 'Merge', Icons.merge_type, DesignTokens.toolTeal, '/pdf-tools/merge'),
          _buildToolCard(context, 'Split', Icons.call_split, DesignTokens.toolOrange, '/pdf-tools/split'),
          _buildToolCard(context, 'Remove/Extract', Icons.layers_clear, DesignTokens.toolPurple, '/pdf-tools/remove-extract'),
          _buildToolCard(context, 'Reorder/Rotate', Icons.swap_vert, DesignTokens.toolYellow, '/pdf-tools/reorder-rotate'),
          // Optimize
          _buildToolCard(context, 'Compress', Icons.compress, DesignTokens.toolBlue, '/pdf-tools/compress'),
          _buildToolCard(context, 'Repair', Icons.build, DesignTokens.toolGreen, '/pdf-tools/repair'),
          // Conversion
          _buildToolCard(context, 'Images → PDF', Icons.image_outlined, DesignTokens.toolPink, '/pdf-tools/image-to-pdf'),
          _buildToolCard(context, 'PDF → Images', Icons.picture_as_pdf, DesignTokens.toolRed, '/pdf-tools/pdf-to-image'),
          _buildToolCard(context, 'PDF → Office', Icons.article_outlined, DesignTokens.toolYellow, '/pdf-tools/pdf-to-office'),
          // M5: Security
          _buildToolCard(context, 'Protect', Icons.lock, DesignTokens.toolGreen, '/pdf-tools/protect'),
          _buildToolCard(context, 'Unlock', Icons.lock_open, DesignTokens.toolTeal, '/pdf-tools/unlock'),
          _buildToolCard(context, 'Redact', Icons.visibility_off, DesignTokens.toolPurple, '/pdf-tools/redact'),
          _buildToolCard(context, 'Sign', Icons.draw, DesignTokens.toolBlue, '/pdf-tools/sign'),
          // M5: OCR & Scan
          _buildToolCard(context, 'Scan / OCR', Icons.document_scanner, DesignTokens.toolOrange, '/pdf-tools/scan'),
          // M5: Office
          _buildToolCard(context, 'Office → PDF', Icons.article_outlined, DesignTokens.toolPink, '/pdf-tools/office-to-pdf'),
          // M5: Compare
          _buildToolCard(context, 'Compare', Icons.compare, DesignTokens.toolRed, '/pdf-tools/compare'),
        ],
      ),
    );
  }

  Widget _buildToolCard(BuildContext context, String title, IconData icon, Color color, String? route) {
    return InkWell(
      onTap: () {
        if (route != null) {
          context.push(route);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Coming soon')));
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 36, color: color),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

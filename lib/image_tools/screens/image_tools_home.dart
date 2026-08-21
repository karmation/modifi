import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/design_tokens.dart';

class ImageToolsHome extends StatelessWidget {
  const ImageToolsHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Image Tools'),
      ),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16.0),
        mainAxisSpacing: 16.0,
        crossAxisSpacing: 16.0,
        children: [
          _buildToolCard(context, 'Compress', Icons.compress, DesignTokens.toolBlue, '/image-tools/compress'),
          _buildToolCard(context, 'Batch Compress', Icons.library_add_check, DesignTokens.toolTeal, '/image-tools/batch-compress'),
          _buildToolCard(context, 'Resize', Icons.photo_size_select_large, DesignTokens.toolOrange, '/image-tools/resize'),
          _buildToolCard(context, 'Convert', Icons.transform, DesignTokens.toolPink, '/image-tools/convert'),
          _buildToolCard(context, 'Upscale', Icons.hd, DesignTokens.toolPurple, '/image-tools/upscale'),
          _buildToolCard(context, 'Batch Upscale', Icons.library_add_check, DesignTokens.toolRed, '/image-tools/batch-upscale'),
          _buildToolCard(context, 'Background Removal', Icons.person_remove, DesignTokens.toolGreen, '/image-tools/bg-removal'),
          _buildToolCard(context, 'Batch BG Removal', Icons.library_add_check, DesignTokens.toolYellow, '/image-tools/batch-bg-removal'),
          _buildToolCard(context, 'Watermark', Icons.branding_watermark, DesignTokens.toolTeal, '/image-tools/watermark'),
          _buildToolCard(context, 'Batch Watermark', Icons.library_add_check, DesignTokens.toolBlue, '/image-tools/batch-watermark'),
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
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Coming in Milestone 3')));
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

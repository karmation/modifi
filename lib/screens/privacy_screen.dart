import 'package:flutter/material.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.security, size: 64, color: Colors.green),
            const SizedBox(height: 24),
            Text(
              'Your Privacy is Our Priority',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Modifi is built from the ground up to be an "offline-first" application. '
              'This means that all image and PDF processing happens directly on your device. '
              'Your files never leave your phone, and they are never uploaded to any cloud server or third-party service.',
              style: TextStyle(fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 24),
            Text('Data Collection', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              'We do not collect, store, or share your personal files, images, or documents. '
              'Any permissions requested (such as Storage or Camera) are used strictly locally to provide the app\'s functionality.',
              style: TextStyle(fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 24),
            Text('AI Models & OCR', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              'Our advanced features like AI Upscaling, Background Removal, and Text Recognition (OCR) use specialized on-device machine learning models. '
              'These models run completely offline. No data is sent to external APIs for inference.',
              style: TextStyle(fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 24),
            Text('Crash Reporting (Opt-in)', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              'To help us improve the app, you may choose to opt-in to basic crash reporting. '
              'This sends anonymous error logs if the app crashes, but it never includes your actual file content or personal data.',
              style: TextStyle(fontSize: 16, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}

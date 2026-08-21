<div align="center">
  <img src="assets/images/modifi_logo.jpg" alt="Modifi Logo" width="120"/>

  # Modifi
  **The Premium Offline-First Multi-Tool for Professionals.**
  
  [![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev)
  [![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-lightgrey)]()
  [![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
</div>

---

## 🌟 Overview

**Modifi** is a high-performance, privacy-first mobile application that acts as a Swiss Army knife for document and image processing. Designed with a **Stitch-inspired minimalist aesthetic**, it offers an uncluttered, premium experience (dark slate canvas, sharp indigo accents) for power-users who demand efficiency without sacrificing visual calm.

Modifi runs entirely **offline**. All heavy lifting—from on-device Machine Learning for background removal, to complex PDF manipulation—is executed locally on your device, ensuring total privacy and lightning-fast execution.

## ✨ Features

### 🖼️ Image Tools
- **Compress & Resize:** Intelligently compress or dimensionally resize images.
- **AI Upscaling:** Enhance image resolution seamlessly using localized TFLite models.
- **Background Removal:** Extract subjects instantly with on-device ML (`MODNet`).
- **Watermark & Convert:** Batch process and safeguard your visual assets.

### 📄 PDF Tools
- **Merge & Split:** Manipulate PDF structure with precision.
- **Protect & Unlock:** Enforce or strip password security.
- **Scan & OCR:** Transform physical documents into searchable PDFs via device camera & ML Kit.
- **Redact & Sign:** Securely cover sensitive text and append signatures.

### 🛠️ Recipe Builder
- **Custom Workflows:** Chain multiple tools together (e.g., *Scan -> OCR -> Compress -> Protect*) into reusable "Recipes."
- **Batch Processing:** Run workflows across dozens of files simultaneously.

## 🎨 Design Philosophy

Modifi utilizes **Premium Minimalism**:
- **Palette:** Deep Slate (`#0F172A`) base with precise Indigo (`#4F46E5`) highlights.
- **Typography:** The **Outfit** typeface ensures readability and geometric modernity.
- **Motion:** Subtle, intentional transitions with high-framerate glassmorphic effects.

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (latest stable)
- Android Studio / Xcode

### Installation
1. **Clone the repository:**
   ```bash
   git clone https://github.com/karmation/modifi.git
   cd modifi
   ```
2. **Fetch dependencies:**
   ```bash
   flutter pub get
   ```
3. **Run the app:**
   ```bash
   flutter run
   ```

*Note: Ensure TFLite models (`esrgan_lite.tflite`, `modnet.tflite`) are placed in `assets/models/` before building.*

## 🔒 Privacy & Data Safety
No cloud. No telemetry. **Modifi is strictly offline.** 
Your documents and images never leave your device.

---
<div align="center">
  <sub>Built with ❤️ in Flutter.</sub>
</div>

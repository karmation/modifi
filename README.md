# Modifi (Premium Multi-Tool)

<div align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/TensorFlow_Lite-FF6F00?style=for-the-badge&logo=tensorflow&logoColor=white" alt="TensorFlow Lite" />
  <img src="https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android" />
</div>

<p align="center">
  <strong>The premium, offline-first Swiss Army knife for document and image processing, designed with a minimalist Stitch-inspired aesthetic.</strong>
</p>

## 📖 Project Vision

Modifi aims to provide power-users with an uncluttered, high-performance toolkit that functions entirely offline. By leveraging on-device Machine Learning (like TFLite and ML Kit), the application ensures total privacy and lightning-fast execution without relying on cloud services. The design language emphasizes "Premium Minimalism"—utilizing a deep slate canvas, sharp indigo accents, and precision geometry to deliver a professional, low-friction experience.

## 🚀 Core Features

- **Advanced Image Processing**: Intelligently compress, dimensionally resize, and convert formats across large batches of images.
- **On-Device Background Removal**: Extract subjects from images instantly using the local MODNet ML model without sending data to a server.
- **AI Upscaling**: Enhance image resolution seamlessly and sharpen low-quality visual assets using localized ESRGAN models.
- **Comprehensive PDF Manipulation**: Merge, split, protect, unlock, and redact PDF documents with a fast, native processing pipeline.
- **Scan & OCR Engine**: Transform physical documents into searchable PDFs via the device camera and ML Kit text recognition.
- **Recipe Builder**: Chain multiple tools together into custom, reusable workflows (e.g., *Scan -> OCR -> Compress -> Protect*) for one-tap batch processing.
- **Watermark & Security**: Safeguard your visual assets and documents with custom watermarks, encryption, and digital signatures.

## 🧠 Advanced Machine Learning

- **Local Image Super-Resolution**: Runs Real-ESRGAN entirely on-device via TensorFlow Lite to upscale images without cloud latency or privacy concerns.
- **Intelligent Subject Matting**: Utilizes MODNet to detect and extract foreground subjects from complex backgrounds in milliseconds.
- **Offline Text Recognition (OCR)**: Leverages Google ML Kit to extract and digitize text from images and physical scans directly on the hardware.

## 🛠 Tech Stack

### Frontend & Core
- **Framework**: Flutter (>=3.10.0)
- **Language**: Dart
- **State Management**: Riverpod (`flutter_riverpod`)
- **Routing**: GoRouter (`go_router`)

### ML & Processing
- **Machine Learning**: TensorFlow Lite (`tflite_flutter`), Google ML Kit (`google_mlkit_text_recognition`)
- **Image Processing**: `image` package, custom native channels
- **PDF Engine**: `pdfrx`, `syncfusion_flutter_pdf`

### Storage & Architecture
- **Preferences**: `shared_preferences`
- **File Management**: `file_picker`, `cross_file`, `receive_sharing_intent`

## 🏗 Architecture

The application is built upon a modular, offline-first foundation:
- **Image Engine**: Specialized pipelines for batch processing, decoding, and encoding images locally.
- **PDF Engine**: Robust handlers for manipulating PDF nodes, metadata, and security layers.
- **ML Engine**: Interfaces with TFLite and ML Kit to execute heavy inferencing on the GPU/NPU.
- **Recipe Engine**: A stateful workflow runner that orchestrates multiple tools into a single sequential operation.

## ⚙️ Getting Started

### Prerequisites

- Flutter SDK (>=3.10.0 <4.0.0)
- Dart SDK
- Android Studio / Android SDK (Optimized for Android)

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/karmation/modifi.git
   cd modifi
   ```

2. **Install Dependencies:**
   ```bash
   flutter pub get
   ```

3. **Model Setup:**
   Ensure the required TFLite models (`esrgan_lite.tflite` and `modnet.tflite`) are placed in the `assets/models/` directory.

4. **Run the App:**
   ```bash
   flutter run
   ```

## 📜 License

This project is licensed under the MIT License - see the LICENSE file for details.

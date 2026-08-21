import 'package:go_router/go_router.dart';
import '../screens/home_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/privacy_screen.dart';
import '../screens/file_manager_screen.dart';
import '../image_tools/screens/image_tools_home.dart';
import '../image_tools/compress/compress_screen.dart';
import '../image_tools/compress/batch_compress_screen.dart';
import '../image_tools/resize/resize_screen.dart';
import '../image_tools/convert/convert_screen.dart';
import '../image_tools/upscale/upscale_screen.dart';
import '../image_tools/upscale/batch_upscale_screen.dart';
import '../image_tools/bg_removal/bg_removal_screen.dart';
import '../image_tools/bg_removal/batch_bg_removal_screen.dart';
import '../image_tools/watermark/watermark_screen.dart';
import '../image_tools/watermark/batch_watermark_screen.dart';
import '../pdf_tools/screens/pdf_tools_home.dart';
import '../pdf_tools/merge/merge_screen.dart';
import '../pdf_tools/split/split_screen.dart';
import '../pdf_tools/remove_extract/remove_extract_screen.dart';
import '../pdf_tools/reorder_rotate/reorder_rotate_screen.dart';
import '../pdf_tools/compress/pdf_compress_screen.dart';
import '../pdf_tools/repair/pdf_repair_screen.dart';
import '../pdf_tools/image_to_pdf/image_to_pdf_screen.dart';
import '../pdf_tools/pdf_to_image/pdf_to_image_screen.dart';
// M5
import '../pdf_tools/protect/protect_screen.dart';
import '../pdf_tools/unlock/unlock_screen.dart';
import '../pdf_tools/redact/redact_screen.dart';
import '../pdf_tools/sign/sign_screen.dart';
import '../pdf_tools/scan/scan_screen.dart';
import '../pdf_tools/office_to_pdf/office_to_pdf_screen.dart';
import '../pdf_tools/pdf_to_office/pdf_to_office_screen.dart';
import '../pdf_tools/compare/compare_screen.dart';

import '../screens/splash_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/',
      redirect: (context, state) => '/splash',
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/settings/privacy',
      builder: (context, state) => const PrivacyScreen(),
    ),
    GoRoute(
      path: '/files',
      builder: (context, state) => const FileManagerScreen(),
    ),
    GoRoute(
      path: '/image-tools',
      builder: (context, state) => const ImageToolsHome(),
    ),
    GoRoute(
      path: '/image-tools/compress',
      builder: (context, state) => const CompressScreen(),
    ),
    GoRoute(
      path: '/image-tools/batch-compress',
      builder: (context, state) => const BatchCompressScreen(),
    ),
    GoRoute(
      path: '/image-tools/resize',
      builder: (context, state) => const ResizeScreen(),
    ),
    GoRoute(
      path: '/image-tools/convert',
      builder: (context, state) => const ConvertScreen(),
    ),
    GoRoute(
      path: '/image-tools/upscale',
      builder: (context, state) => const UpscaleScreen(),
    ),
    GoRoute(
      path: '/image-tools/batch-upscale',
      builder: (context, state) => const BatchUpscaleScreen(),
    ),
    GoRoute(
      path: '/image-tools/bg-removal',
      builder: (context, state) => const BgRemovalScreen(),
    ),
    GoRoute(
      path: '/image-tools/batch-bg-removal',
      builder: (context, state) => const BatchBgRemovalScreen(),
    ),
    GoRoute(
      path: '/image-tools/watermark',
      builder: (context, state) => const WatermarkScreen(),
    ),
    GoRoute(
      path: '/image-tools/batch-watermark',
      builder: (context, state) => const BatchWatermarkScreen(),
    ),
    GoRoute(
      path: '/pdf-tools',
      builder: (context, state) => const PdfToolsHome(),
    ),
    GoRoute(
      path: '/pdf-tools/merge',
      builder: (context, state) => const MergeScreen(),
    ),
    GoRoute(
      path: '/pdf-tools/split',
      builder: (context, state) => const SplitScreen(),
    ),
    GoRoute(
      path: '/pdf-tools/remove-extract',
      builder: (context, state) => const RemoveExtractScreen(),
    ),
    GoRoute(
      path: '/pdf-tools/reorder-rotate',
      builder: (context, state) => const ReorderRotateScreen(),
    ),
    GoRoute(
      path: '/pdf-tools/compress',
      builder: (context, state) => const PdfCompressScreen(),
    ),
    GoRoute(
      path: '/pdf-tools/repair',
      builder: (context, state) => const PdfRepairScreen(),
    ),
    GoRoute(
      path: '/pdf-tools/image-to-pdf',
      builder: (context, state) => const ImageToPdfScreen(),
    ),
    GoRoute(
      path: '/pdf-tools/pdf-to-image',
      builder: (context, state) => const PdfToImageScreen(),
    ),
    // M5 routes
    GoRoute(
      path: '/pdf-tools/protect',
      builder: (context, state) => const ProtectScreen(),
    ),
    GoRoute(
      path: '/pdf-tools/unlock',
      builder: (context, state) => const UnlockScreen(),
    ),
    GoRoute(
      path: '/pdf-tools/redact',
      builder: (context, state) => const RedactScreen(),
    ),
    GoRoute(
      path: '/pdf-tools/sign',
      builder: (context, state) => const SignScreen(),
    ),
    GoRoute(
      path: '/pdf-tools/scan',
      builder: (context, state) => const ScanScreen(),
    ),
    GoRoute(
      path: '/pdf-tools/office-to-pdf',
      builder: (context, state) => const OfficeToPdfScreen(),
    ),
    GoRoute(
      path: '/pdf-tools/pdf-to-office',
      builder: (context, state) => const PdfToOfficeScreen(),
    ),
    GoRoute(
      path: '/pdf-tools/compare',
      builder: (context, state) => const CompareScreen(),
    ),
  ],
);



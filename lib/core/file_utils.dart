import 'dart:io';
import 'package:path_provider/path_provider.dart';

class FileUtils {
  static Future<String> getModifiDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    final modifiDir = Directory('${directory.path}/Modifi');
    if (!await modifiDir.exists()) {
      await modifiDir.create(recursive: true);
    }
    return modifiDir.path;
  }

  static Future<String> generateUniqueFilePath(String originalName, String newExtension) async {
    final baseDir = await getModifiDirectory();
    final nameWithoutExt = originalName.split('.').first;
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '$baseDir/${nameWithoutExt}_$timestamp.$newExtension';
  }

  static Future<String> getOutputDir() => getModifiDirectory();

  static Future<String> getOutputPath(String filename) async {
    final baseDir = await getModifiDirectory();
    final nameWithoutExt = filename.split('.').first;
    final ext = filename.split('.').length > 1 ? filename.split('.').last : '';
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '$baseDir/${nameWithoutExt}_$timestamp${ext.isNotEmpty ? '.$ext' : ''}';
  }
}

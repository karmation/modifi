import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'package:archive/archive_io.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:xml/xml.dart';
import '../../core/file_utils.dart';

// ─── Office-to-PDF argument class ────────────────────────────────────────────

class _OfficePdfArgs {
  final String filePath;
  final String extension;
  _OfficePdfArgs(this.filePath, this.extension);
}

// ─── Isolate helpers ──────────────────────────────────────────────────────────

Future<List<int>?> _convertOfficeToPdf(_OfficePdfArgs args) async {
  try {
    final bytes = File(args.filePath).readAsBytesSync();
    final archive = ZipDecoder().decodeBytes(bytes);
    final doc = PdfDocument();

    switch (args.extension) {
      case 'docx':
        _processDocx(archive, doc);
      case 'xlsx':
        _processXlsx(archive, doc);
      case 'pptx':
        _processPptx(archive, doc);
    }

    final result = await doc.save();
    doc.dispose();
    return result;
  } catch (_) {
    return null;
  }
}

void _processDocx(Archive archive, PdfDocument doc) {
  final xmlFile = archive.findFile('word/document.xml');
  if (xmlFile == null) return;

  final xmlStr = utf8.decode(xmlFile.content as List<int>);
  final xmlDoc = XmlDocument.parse(xmlStr);

  final paragraphs = xmlDoc.findAllElements('w:p');
  final page = doc.pages.add();
  final gfx = page.graphics;
  final font = PdfStandardFont(PdfFontFamily.helvetica, 12);
  final boldFont = PdfStandardFont(PdfFontFamily.helvetica, 12, style: PdfFontStyle.bold);
  final brush = PdfSolidBrush(PdfColor(0, 0, 0));

  const leftMargin = 40.0;
  const rightMargin = 40.0;
  const topMargin = 40.0;
  const lineHeight = 18.0;
  var y = topMargin;
  final pageWidth = page.getClientSize().width - rightMargin;
  final pageHeight = page.getClientSize().height - topMargin;

  for (final para in paragraphs) {
    final runs = para.findAllElements('w:r');
    final buffer = StringBuffer();
    bool isBold = false;
    bool isHeading = false;

    // Detect headings via style
    final style = para.findElements('w:pStyle').firstOrNull?.getAttribute('w:val') ?? '';
    isHeading = style.toLowerCase().startsWith('heading');

    for (final run in runs) {
      final t = run.findAllElements('w:t').map((e) => e.innerText).join();
      final bold = run.findAllElements('w:b').isNotEmpty;
      if (bold) isBold = true;
      buffer.write(t);
    }

    final text = buffer.toString().trim();
    if (text.isEmpty) {
      y += lineHeight * 0.5;
      continue;
    }

    final usedFont = (isHeading || isBold)
        ? PdfStandardFont(PdfFontFamily.helvetica, isHeading ? 16 : 12, style: PdfFontStyle.bold)
        : font;

    // Word wrap
    final words = text.split(' ');
    var line = '';
    for (final word in words) {
      final test = line.isEmpty ? word : '$line $word';
      final size = usedFont.measureString(test);
      if (size.width > pageWidth - leftMargin) {
        if (y + lineHeight > pageHeight) {
          // New page
          final np = doc.pages.add();
          gfx.save();
          y = topMargin;
        }
        gfx.drawString(line, usedFont, brush: brush,
            bounds: Rect.fromLTWH(leftMargin, y, pageWidth, lineHeight));
        y += lineHeight;
        line = word;
      } else {
        line = test;
      }
    }
    if (line.isNotEmpty) {
      gfx.drawString(line, usedFont, brush: brush,
          bounds: Rect.fromLTWH(leftMargin, y, pageWidth, lineHeight));
      y += lineHeight + (isHeading ? 6 : 2);
    }
  }
}

void _processXlsx(Archive archive, PdfDocument doc) {
  final sharedStrFile = archive.findFile('xl/sharedStrings.xml');
  final sheet1File = archive.findFile('xl/worksheets/sheet1.xml');
  if (sheet1File == null) return;

  // Parse shared strings
  final sharedStrings = <String>[];
  if (sharedStrFile != null) {
    final xml = XmlDocument.parse(utf8.decode(sharedStrFile.content as List<int>));
    for (final si in xml.findAllElements('si')) {
      sharedStrings.add(si.findAllElements('t').map((e) => e.innerText).join());
    }
  }

  final sheetXml = XmlDocument.parse(utf8.decode(sheet1File.content as List<int>));
  final rows = sheetXml.findAllElements('row').toList();

  final page = doc.pages.add();
  final gfx = page.graphics;
  final font = PdfStandardFont(PdfFontFamily.helvetica, 9);
  final headerFont = PdfStandardFont(PdfFontFamily.helvetica, 9, style: PdfFontStyle.bold);
  final brush = PdfSolidBrush(PdfColor(0, 0, 0));
  final linePen = PdfPen(PdfColor(200, 200, 200));
  final colW = 80.0;
  const rowH = 16.0;
  const startX = 20.0;
  var startY = 20.0;

  for (int ri = 0; ri < rows.length && startY < 750; ri++) {
    final cells = rows[ri].findAllElements('c').toList();
    for (int ci = 0; ci < cells.length; ci++) {
      final cell = cells[ci];
      final typeAttr = cell.getAttribute('t');
      final v = cell.findElements('v').firstOrNull?.innerText ?? '';
      String value;
      if (typeAttr == 's') {
        final idx = int.tryParse(v);
        value = (idx != null && idx < sharedStrings.length) ? sharedStrings[idx] : v;
      } else {
        value = v;
      }
      final f = ri == 0 ? headerFont : font;
      gfx.drawString(
        value.length > 12 ? '${value.substring(0, 11)}…' : value,
        f,
        brush: brush,
        bounds: Rect.fromLTWH(startX + ci * colW, startY, colW - 2, rowH),
      );
    }
    // Draw row line
    gfx.drawLine(linePen, Offset(startX, startY + rowH),
        Offset(startX + cells.length * colW, startY + rowH));
    startY += rowH;
  }
}

void _processPptx(Archive archive, PdfDocument doc) {
  // Find all slide files
  int slideNum = 1;
  while (true) {
    final slideFile = archive.findFile('ppt/slides/slide$slideNum.xml');
    if (slideFile == null) break;

    final xml = XmlDocument.parse(utf8.decode(slideFile.content as List<int>));
    final page = doc.pages.add();
    final gfx = page.graphics;
    final brush = PdfSolidBrush(PdfColor(0, 0, 0));
    var y = 60.0;

    // Extract all text runs
    final textRuns = xml.findAllElements('a:t');
    String? titleText;
    var isFirst = true;

    for (final t in textRuns) {
      final text = t.innerText.trim();
      if (text.isEmpty) continue;
      if (isFirst) {
        titleText = text;
        gfx.drawString(
          text,
          PdfStandardFont(PdfFontFamily.helvetica, 24, style: PdfFontStyle.bold),
          brush: brush,
          bounds: Rect.fromLTWH(40, 30, 500, 40),
        );
        isFirst = false;
      } else {
        gfx.drawString(
          text,
          PdfStandardFont(PdfFontFamily.helvetica, 14),
          brush: brush,
          bounds: Rect.fromLTWH(40, y, 500, 20),
        );
        y += 22;
      }
    }
    slideNum++;
  }
}

// ─── Screen ───────────────────────────────────────────────────────────────────

class OfficeToPdfScreen extends ConsumerStatefulWidget {
  const OfficeToPdfScreen({super.key});

  @override
  ConsumerState<OfficeToPdfScreen> createState() => _OfficeToPdfScreenState();
}

class _OfficeToPdfScreenState extends ConsumerState<OfficeToPdfScreen> {
  File? _file;
  String? _extension;
  bool _isProcessing = false;
  bool _warningAcknowledged = false;

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['docx', 'xlsx', 'pptx'],
    );
    if (result != null && result.files.single.path != null) {
      final path = result.files.single.path!;
      final ext = path.split('.').last.toLowerCase();
      if (!_warningAcknowledged) {
        final ok = await _showWarning();
        if (ok != true) return;
        _warningAcknowledged = true;
      }
      setState(() {
        _file = File(path);
        _extension = ext;
      });
    }
  }

  Future<bool?> _showWarning() => showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Limited Fidelity Warning'),
          content: const Text(
            'On-device Office→PDF conversion extracts text content only.\n\n'
            '⚠️ Not preserved:\n'
            '• Images and graphics\n'
            '• Exact layout, fonts, and styles\n'
            '• Complex tables\n'
            '• Charts and embedded objects\n\n'
            'For high-fidelity conversion, use a desktop tool like LibreOffice or Microsoft Office.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Continue Anyway')),
          ],
        ),
      );

  Future<void> _convert() async {
    if (_file == null || _extension == null) return;
    setState(() => _isProcessing = true);
    try {
      final bytes = await compute(_convertOfficeToPdf, _OfficePdfArgs(_file!.path, _extension!));
      if (bytes != null) {
        final outPath = await FileUtils.getOutputPath('converted.pdf');
        await File(outPath).writeAsBytes(bytes);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: const Text('PDF saved! (Text-only, see warning for limitations)'),
            action: SnackBarAction(
              label: 'Share',
              onPressed: () => SharePlus.instance.share(ShareParams(files: [XFile(outPath)])),
            ),
          ));
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Conversion failed — file may be corrupted or unsupported.')),
          );
        }
      }
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Office → PDF')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Limitation banner (always visible)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber.shade300),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber, color: Colors.orange),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Text-only conversion. Images, exact layout, and complex '
                      'formatting are not preserved. For full fidelity, use a desktop tool.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('Supported formats: .docx  .xlsx  .pptx',
                style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: Icon(
                  _extension == 'docx'
                      ? Icons.article
                      : _extension == 'xlsx'
                          ? Icons.table_chart
                          : _extension == 'pptx'
                              ? Icons.slideshow
                              : Icons.upload_file,
                  color: Colors.blue,
                ),
                title: Text(_file == null
                    ? 'Tap to select a .docx / .xlsx / .pptx file'
                    : _file!.path.split('/').last),
                onTap: _pickFile,
              ),
            ),
            const SizedBox(height: 16),
            // PDF → Office notice
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.grey),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'PDF → Office conversion (reverse direction) is not available on-device. '
                      'No feasible open-source library exists for full-fidelity reverse conversion.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: (_file != null && !_isProcessing) ? _convert : null,
              icon: _isProcessing
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.picture_as_pdf),
              label: Text(_isProcessing ? 'Converting…' : 'Convert to PDF'),
            ),
          ],
        ),
      ),
    );
  }
}

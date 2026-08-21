import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:archive/archive_io.dart';
import 'package:xml/xml.dart';
import '../../core/file_utils.dart';
import 'package:flutter/foundation.dart';

// ─── PDF to Office converter ──────────────────────────────────────────────────

class _PdfToOfficeArgs {
  final String pdfPath;
  final String format; // docx, pptx, xlsx
  _PdfToOfficeArgs(this.pdfPath, this.format);
}

Future<List<int>?> _convertPdfToOffice(_PdfToOfficeArgs args) async {
  try {
    final bytes = File(args.pdfPath).readAsBytesSync();
    final doc = PdfDocument(inputBytes: bytes);
    final textExtractor = PdfTextExtractor(doc);

    List<int>? outBytes;
    if (args.format == 'docx') {
      outBytes = _buildDocx(doc, textExtractor);
    } else if (args.format == 'pptx') {
      outBytes = _buildPptx(doc, textExtractor);
    } else if (args.format == 'xlsx') {
      outBytes = _buildXlsx(doc, textExtractor);
    }

    doc.dispose();
    return outBytes;
  } catch (e) {
    debugPrint(e.toString());
    return null;
  }
}

// ── Minimal XML builders for Office formats ──

List<int> _buildDocx(PdfDocument doc, PdfTextExtractor extractor) {
  final archive = Archive();
  final xmlHeader = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>';
  
  // Content Types
  archive.addFile(ArchiveFile('[Content_Types].xml', 0, 
    '$xmlHeader<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/></Types>'.codeUnits));
  
  // Rels
  archive.addFile(ArchiveFile('_rels/.rels', 0, 
    '$xmlHeader<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/></Relationships>'.codeUnits));

  // Word Document
  final sb = StringBuffer();
  sb.write('$xmlHeader<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body>');
  
  for (int i = 0; i < doc.pages.count; i++) {
    final text = extractor.extractText(startPageIndex: i, endPageIndex: i);
    final lines = text.split('\n');
    for (var line in lines) {
      if (line.trim().isEmpty) continue;
      // Escape XML characters
      final escaped = line.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');
      sb.write('<w:p><w:r><w:t>$escaped</w:t></w:r></w:p>');
    }
    // Page break if not last page
    if (i < doc.pages.count - 1) {
       sb.write('<w:p><w:r><w:br w:type="page"/></w:r></w:p>');
    }
  }
  
  sb.write('</w:body></w:document>');
  archive.addFile(ArchiveFile('word/document.xml', 0, sb.toString().codeUnits));

  return ZipEncoder().encode(archive)!;
}

List<int> _buildPptx(PdfDocument doc, PdfTextExtractor extractor) {
  final archive = Archive();
  final xmlHeader = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>';
  
  archive.addFile(ArchiveFile('[Content_Types].xml', 0, 
    '$xmlHeader<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/ppt/presentation.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.presentation.main+xml"/>'
    '${List.generate(doc.pages.count, (i) => '<Override PartName="/ppt/slides/slide${i+1}.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slide+xml"/>').join()}'
    '</Types>'.codeUnits));
    
  archive.addFile(ArchiveFile('_rels/.rels', 0, 
    '$xmlHeader<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="ppt/presentation.xml"/></Relationships>'.codeUnits));

  // Presentation rels
  final presRels = StringBuffer();
  presRels.write('$xmlHeader<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">');
  for(int i=0; i<doc.pages.count; i++) {
     presRels.write('<Relationship Id="rId${i+1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slide" Target="slides/slide${i+1}.xml"/>');
  }
  presRels.write('</Relationships>');
  archive.addFile(ArchiveFile('ppt/_rels/presentation.xml.rels', 0, presRels.toString().codeUnits));

  // Presentation.xml
  final presSb = StringBuffer();
  presSb.write('$xmlHeader<p:presentation xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><p:sldIdLst>');
  for(int i=0; i<doc.pages.count; i++) {
     presSb.write('<p:sldId id="${256+i}" r:id="rId${i+1}"/>');
  }
  presSb.write('</p:sldIdLst></p:presentation>');
  archive.addFile(ArchiveFile('ppt/presentation.xml', 0, presSb.toString().codeUnits));

  // Slides
  for(int i=0; i<doc.pages.count; i++) {
    final text = extractor.extractText(startPageIndex: i, endPageIndex: i).trim();
    final escaped = text.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');
    final slideSb = StringBuffer();
    slideSb.write('$xmlHeader<p:sld xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main" xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main"><p:cSld><p:spTree>');
    // Basic text box shape
    slideSb.write('''
      <p:sp>
        <p:nvSpPr><p:cNvPr id="2" name="TextBox"/><p:cNvSpPr txBox="1"/><p:nvPr/></p:nvSpPr>
        <p:spPr><a:xfrm><a:off x="1000000" y="1000000"/><a:ext cx="7000000" cy="5000000"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></p:spPr>
        <p:txBody>
          <a:bodyPr wrap="square" rtlCol="0"><a:spAutoFit/></a:bodyPr>
          <a:lstStyle/>
          <a:p><a:r><a:t>$escaped</a:t></a:r></a:p>
        </p:txBody>
      </p:sp>
    ''');
    slideSb.write('</p:spTree></p:cSld></p:sld>');
    archive.addFile(ArchiveFile('ppt/slides/slide${i+1}.xml', 0, slideSb.toString().codeUnits));
  }

  return ZipEncoder().encode(archive)!;
}

List<int> _buildXlsx(PdfDocument doc, PdfTextExtractor extractor) {
  final archive = Archive();
  final xmlHeader = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>';
  
  archive.addFile(ArchiveFile('[Content_Types].xml', 0, 
    '$xmlHeader<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/><Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/></Types>'.codeUnits));
  
  archive.addFile(ArchiveFile('_rels/.rels', 0, 
    '$xmlHeader<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/></Relationships>'.codeUnits));

  archive.addFile(ArchiveFile('xl/_rels/workbook.xml.rels', 0, 
    '$xmlHeader<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/></Relationships>'.codeUnits));

  archive.addFile(ArchiveFile('xl/workbook.xml', 0, 
    '$xmlHeader<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets><sheet name="Sheet1" sheetId="1" r:id="rId1"/></sheets></workbook>'.codeUnits));

  final sb = StringBuffer();
  sb.write('$xmlHeader<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData>');
  
  int rowIdx = 1;
  for (int i = 0; i < doc.pages.count; i++) {
    final text = extractor.extractText(startPageIndex: i, endPageIndex: i);
    final lines = text.split('\n');
    for (var line in lines) {
      if (line.trim().isEmpty) continue;
      sb.write('<row r="$rowIdx">');
      
      // Best-effort column split on multiple spaces (hack for tabular data in PDF)
      final cols = line.split(RegExp(r'\s{2,}'));
      final letters = ['A','B','C','D','E','F','G','H','I','J','K','L','M','N','O','P','Q','R','S','T','U','V','W','X','Y','Z'];
      
      for(int c=0; c<cols.length; c++) {
         if (c >= letters.length) break;
         final colLetter = letters[c];
         final escaped = cols[c].trim().replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');
         sb.write('<c r="$colLetter$rowIdx" t="inlineStr"><is><t>$escaped</t></is></c>');
      }
      sb.write('</row>');
      rowIdx++;
    }
  }
  
  sb.write('</sheetData></worksheet>');
  archive.addFile(ArchiveFile('xl/worksheets/sheet1.xml', 0, sb.toString().codeUnits));

  return ZipEncoder().encode(archive)!;
}

// ─── UI ───────────────────────────────────────────────────────────────────────

class PdfToOfficeScreen extends ConsumerStatefulWidget {
  const PdfToOfficeScreen({super.key});

  @override
  ConsumerState<PdfToOfficeScreen> createState() => _PdfToOfficeScreenState();
}

class _PdfToOfficeScreenState extends ConsumerState<PdfToOfficeScreen> {
  File? _file;
  String _selectedFormat = 'docx';
  bool _isProcessing = false;
  bool _hasText = true;

  Future<void> _pickFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      
      // Quick text check to warn if it's a scanned PDF
      final doc = PdfDocument(inputBytes: file.readAsBytesSync());
      final extractor = PdfTextExtractor(doc);
      final text = extractor.extractText(startPageIndex: 0, endPageIndex: 0);
      doc.dispose();
      
      setState(() {
        _file = file;
        _hasText = text.trim().isNotEmpty;
      });
      
      if (!_hasText && mounted) {
        _showNoTextWarning();
      }
    }
  }
  
  void _showNoTextWarning() {
     showDialog(context: context, builder: (ctx) => AlertDialog(
        title: const Text('No extractable text found'),
        content: const Text('This PDF appears to be a scanned image with no text layer. '
                            'The conversion will result in an empty file. '
                            'Please use the "Scan / OCR" tool first to make the text selectable.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))
        ],
     ));
  }

  Future<void> _convert() async {
    if (_file == null || !_hasText) return;
    setState(() => _isProcessing = true);
    
    try {
      final bytes = await compute(_convertPdfToOffice, _PdfToOfficeArgs(_file!.path, _selectedFormat));
      
      if (bytes != null) {
        final outPath = await FileUtils.getOutputPath('converted.$_selectedFormat');
        await File(outPath).writeAsBytes(bytes);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Saved converted.$_selectedFormat! (Text-only)'),
            action: SnackBarAction(
              label: 'Share',
              onPressed: () => SharePlus.instance.share(ShareParams(files: [XFile(outPath)])),
            ),
          ));
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Conversion failed. Format may be unsupported.')),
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
      appBar: AppBar(title: const Text('PDF → Office')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
                      'Text-only conversion. This tool extracts raw text and creates a basic Office file. '
                      'Images, exact layouts, and formatting are not preserved.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Card(
              child: ListTile(
                leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
                title: Text(_file == null ? 'Tap to select PDF' : _file!.path.split('/').last),
                onTap: _pickFile,
              ),
            ),
            const SizedBox(height: 24),
            const Text('Convert to:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'docx', label: Text('Word (.docx)')),
                ButtonSegment(value: 'pptx', label: Text('PowerPoint (.pptx)')),
                ButtonSegment(value: 'xlsx', label: Text('Excel (.xlsx)')),
              ],
              selected: {_selectedFormat},
              onSelectionChanged: (set) => setState(() => _selectedFormat = set.first),
            ),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: (_file != null && _hasText && !_isProcessing) ? _convert : null,
              icon: _isProcessing
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.transform),
              label: Text(_isProcessing ? 'Converting…' : 'Convert Text Only'),
            ),
          ],
        ),
      ),
    );
  }
}

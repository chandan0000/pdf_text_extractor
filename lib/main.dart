import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:pdf_render/pdf_render.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PDF Text Extractor',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const PDFExtractorScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class PDFExtractorScreen extends StatefulWidget {
  const PDFExtractorScreen({super.key});

  @override
  State<PDFExtractorScreen> createState() => _PDFExtractorScreenState();
}

class _PDFExtractorScreenState extends State<PDFExtractorScreen> {
  String _extractedText = '';
  bool _isLoading = false;
  String _status = 'No PDF selected';
  final TextRecognizer _textRecognizer = TextRecognizer();

  Future<void> _pickAndExtractPDF() async {
    setState(() {
      _isLoading = true;
      _status = 'Picking PDF...';
      _extractedText = '';
    });

    try {
      // Request storage permission
      var status = await Permission.storage.request();
      if (!status.isGranted) {
        setState(() {
          _status = 'Storage permission denied';
          _isLoading = false;
        });
        return;
      }

      // Pick PDF file
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result == null || result.files.isEmpty) {
        setState(() {
          _status = 'No file selected';
          _isLoading = false;
        });
        return;
      }

      String? filePath = result.files.single.path;
      if (filePath == null) {
        setState(() {
          _status = 'Failed to access file';
          _isLoading = false;
        });
        return;
      }

      setState(() {
        _status = 'Extracting text...';
      });

      String text = await _extractTextFromPDF(filePath);

      setState(() {
        _extractedText = text.isEmpty ? 'No text found in PDF.' : text;
        _status = 'Extraction complete • ${text.split(' ').length} words';
      });
    } catch (e) {
      setState(() {
        _status = 'Error: ${e.toString()}';
        _extractedText = 'Failed to extract text.\n\nError: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Main extraction logic using OCR
  Future<String> _extractTextFromPDF(String filePath) async {
    // Render pages as images and use OCR
    final fullText = await _extractTextViaOCR(filePath);
    return fullText.isEmpty
        ? 'Warning: No readable text found (possibly scanned PDF with low-quality images)'
        : fullText;
  }

  /// OCR-based extraction for scanned/image-based PDFs
  Future<String> _extractTextViaOCR(String filePath) async {
    String ocrText = '';
    final pdfDoc = await PdfDocument.openFile(filePath);

    try {
      final pageCount = pdfDoc.pageCount;
      for (int i = 1; i <= pageCount && i <= 20; i++) {
        // Limit to 20 pages for performance
        final page = await pdfDoc.getPage(i);
        try {
          // Render full page at higher resolution (scale ~2x for better OCR)
          final double scale = 2.0;
          final fullW = (page.width * scale).toInt();
          final fullH = (page.height * scale).toInt();

          final pdfImage = await page.render(
            width: fullW,
            height: fullH,
            fullWidth: fullW.toDouble(),
            fullHeight: fullH.toDouble(),
            backgroundFill: true,
          );

          // Fixed: Use pdfImage.pixels (Uint8List) instead of bytes
          final Uint8List imagePixels = pdfImage.pixels;
          if (imagePixels.isEmpty) {
            debugPrint('No pixel data for page $i');
            continue;
          }

          // Save as PNG (requires dart:ui for encoding; or use image package if added)
          // For simplicity, we'll create a temp PNG using basic encoding logic
          // Note: To fully implement PNG encoding, add 'image: ^4.2.0' to pubspec.yaml
          // For now, placeholder: write raw RGBA (ML Kit can handle via InputImage.fromBytes if extended)
          // Actual fix: Use InputImage.fromBytes directly (no file needed)
          final inputImage = InputImage.fromBytes(
            bytes: imagePixels,
            metadata: InputImageMetadata(
              size: Size(pdfImage.width.toDouble(), pdfImage.height.toDouble()),
              rotation: InputImageRotation.rotation0deg,
              format: InputImageFormat
                  .nv21, // Adjust based on RGBA; test with nv21 or bgra8888
              bytesPerRow: pdfImage.width * 4, // RGBA = 4 bytes per pixel
            ),
          );

          final recognizedText = await _textRecognizer.processImage(inputImage);
          ocrText += recognizedText.text + '\n\n--- Page $i ---\n\n';
        } catch (e) {
          debugPrint('OCR failed on page $i: $e');
        } finally {
          // No close() on PdfPage; handled by doc.dispose()
        }
      }
    } finally {
      // Fixed: Use dispose() on PdfDocument to release resources
      await pdfDoc.dispose();
    }

    return ocrText.trim();
  }

  @override
  void dispose() {
    _textRecognizer.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PDF Text Extractor'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple.shade700,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Icon(
                      Icons.picture_as_pdf,
                      size: 80,
                      color: Colors.red.shade600,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _status,
                      style: Theme.of(context).textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : _pickAndExtractPDF,
                      icon: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.upload_file),
                      label: Text(
                        _isLoading ? 'Processing...' : 'Select PDF File',
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: _extractedText.isEmpty
                      ? Center(
                          child: Text(
                            'Extracted text will appear here',
                            style: Theme.of(
                              context,
                            ).textTheme.bodyLarge?.copyWith(color: Colors.grey),
                          ),
                        )
                      : SingleChildScrollView(
                          child: SelectableText(
                            _extractedText,
                            style: const TextStyle(fontSize: 14, height: 1.5),
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

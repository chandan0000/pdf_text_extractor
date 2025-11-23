import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pdf_render/pdf_render.dart' as pdf_render;
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as syncfusion_pdf;
import '../models/page_text.dart';

class PdfExtractionService {
  final TextRecognizer _textRecognizer = TextRecognizer();

  Future<List<PageText>> extractTextFromPdf(String filePath) async {
    List<PageText> directPages = await _extractTextDirectly(filePath);

    final totalText = directPages.fold<String>(
      '',
      (sum, page) => sum + page.text,
    );
    if (totalText.trim().length > 50) {
      return directPages;
    }

    debugPrint(
      'Direct extraction returned little text (${totalText.length} characters), trying OCR...',
    );
    final ocrPages = await _extractTextViaOCR(filePath);
    return ocrPages.isEmpty
        ? [
            PageText(
              pageNumber: 0,
              text:
                  'Warning: No readable text found (possibly scanned PDF with low-quality images)',
            ),
          ]
        : ocrPages;
  }

  Future<List<PageText>> _extractTextDirectly(String filePath) async {
    try {
      final file = File(filePath);
      final bytes = await file.readAsBytes();
      final document = syncfusion_pdf.PdfDocument(inputBytes: bytes);

      try {
        final List<PageText> pageTexts = [];
        final pageCount = document.pages.count;

        final allText = syncfusion_pdf.PdfTextExtractor(document).extractText();

        for (int i = 0; i < pageCount; i++) {
          try {
            String pageText = '';

            if (allText.isNotEmpty) {
              final textPerPage = (allText.length / pageCount).ceil();
              final startIndex = (i * textPerPage).clamp(0, allText.length);
              final endIndex = ((i + 1) * textPerPage).clamp(0, allText.length);
              pageText = allText.substring(startIndex, endIndex);
            }

            pageTexts.add(
              PageText(
                pageNumber: i + 1,
                text: pageText.trim().isEmpty
                    ? '(No text found on this page)'
                    : pageText.trim(),
              ),
            );
          } catch (e) {
            debugPrint('Error extracting text from page ${i + 1}: $e');
            pageTexts.add(
              PageText(
                pageNumber: i + 1,
                text: '(Could not extract text from this page)',
              ),
            );
          }
        }

        return pageTexts;
      } finally {
        document.dispose();
      }
    } catch (e) {
      debugPrint('Direct text extraction failed: $e');
      return [];
    }
  }

  Future<List<PageText>> _extractTextViaOCR(String filePath) async {
    final List<PageText> pageTexts = [];
    final pdfDoc = await pdf_render.PdfDocument.openFile(filePath);

    try {
      final pageCount = pdfDoc.pageCount;
      for (int i = 1; i <= pageCount && i <= 20; i++) {
        final page = await pdfDoc.getPage(i);
        try {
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

          final Uint8List imagePixels = pdfImage.pixels;
          if (imagePixels.isEmpty) {
             pageTexts.add(
              PageText(pageNumber: i, text: '(No text found on this page)'),
            );
            continue;
          }

          final inputImage = InputImage.fromBytes(
            bytes: imagePixels,
            metadata: InputImageMetadata(
              size: Size(pdfImage.width.toDouble(), pdfImage.height.toDouble()),
              rotation: InputImageRotation.rotation0deg,
              format: InputImageFormat.nv21,
              bytesPerRow: pdfImage.width * 4,
            ),
          );

          final recognizedText = await _textRecognizer.processImage(inputImage);
          pageTexts.add(
            PageText(
              pageNumber: i,
              text: recognizedText.text.trim().isEmpty
                  ? '(No text found on this page)'
                  : recognizedText.text.trim(),
            ),
          );
        } catch (e) {
           pageTexts.add(
            PageText(
              pageNumber: i,
              text: '(Error extracting text from this page: $e)',
            ),
          );
        }
      }
    } finally {
      await pdfDoc.dispose();
    }

    return pageTexts;
  }

  void dispose() {
    _textRecognizer.close();
  }
}


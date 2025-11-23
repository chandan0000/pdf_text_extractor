import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';
import '../services/pdf_extraction_service.dart';
import 'pdf_extractor_event.dart';
import 'pdf_extractor_state.dart';

class PdfExtractorBloc extends Bloc<PdfExtractorEvent, PdfExtractorState> {
  final PdfExtractionService _extractionService = PdfExtractionService();

  PdfExtractorBloc() : super(const PdfExtractorInitial()) {
    on<PickPdfEvent>(_onPickPdf);
    on<ExtractTextEvent>(_onExtractText);
    on<ResetEvent>(_onReset);
  }

  Future<void> _onPickPdf(
    PickPdfEvent event,
    Emitter<PdfExtractorState> emit,
  ) async {
    emit(const PdfExtractorLoading('Picking PDF...'));

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result == null || result.files.isEmpty) {
        emit(const PdfExtractorError('No file selected'));
        return;
      }

      final filePath = result.files.single.path;
      if (filePath == null) {
        emit(const PdfExtractorError('Failed to access file'));
        return;
      }

      add(ExtractTextEvent(filePath));
    } catch (e) {
      emit(PdfExtractorError('Error picking file: $e'));
    }
  }

  Future<void> _onExtractText(
    ExtractTextEvent event,
    Emitter<PdfExtractorState> emit,
  ) async {
    emit(const PdfExtractorLoading('Extracting text...'));

    try {
      final pageTexts = await _extractionService.extractTextFromPdf(
        event.filePath,
      );

      if (pageTexts.isEmpty) {
        emit(
          const PdfExtractorSuccess(
            pageTexts: [],
            statusMessage: 'No text found in PDF.',
          ),
        );
        return;
      }

      final totalWords = pageTexts.fold<int>(
        0,
        (sum, page) => sum + page.text.split(' ').length,
      );

      emit(
        PdfExtractorSuccess(
          pageTexts: pageTexts,
          statusMessage:
              'Extraction complete • ${pageTexts.length} pages • $totalWords words',
        ),
      );
    } catch (e) {
      emit(PdfExtractorError('Failed to extract text: $e'));
    }
  }

  void _onReset(ResetEvent event, Emitter<PdfExtractorState> emit) {
    emit(const PdfExtractorInitial());
  }

  @override
  Future<void> close() {
    _extractionService.dispose();
    return super.close();
  }
}

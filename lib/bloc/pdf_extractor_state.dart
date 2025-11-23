import 'package:equatable/equatable.dart';
import '../models/page_text.dart';

abstract class PdfExtractorState extends Equatable {
  const PdfExtractorState();

  @override
  List<Object?> get props => [];
}

class PdfExtractorInitial extends PdfExtractorState {
  const PdfExtractorInitial();
}

class PdfExtractorLoading extends PdfExtractorState {
  final String message;

  const PdfExtractorLoading(this.message);

  @override
  List<Object?> get props => [message];
}

class PdfExtractorSuccess extends PdfExtractorState {
  final List<PageText> pageTexts;
  final String statusMessage;

  const PdfExtractorSuccess({
    required this.pageTexts,
    required this.statusMessage,
  });

  @override
  List<Object?> get props => [pageTexts, statusMessage];
}

class PdfExtractorError extends PdfExtractorState {
  final String errorMessage;

  const PdfExtractorError(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}


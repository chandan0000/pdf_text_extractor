import 'package:equatable/equatable.dart';

abstract class PdfExtractorEvent extends Equatable {
  const PdfExtractorEvent();

  @override
  List<Object?> get props => [];
}

class PickPdfEvent extends PdfExtractorEvent {
  const PickPdfEvent();
}

class ExtractTextEvent extends PdfExtractorEvent {
  final String filePath;

  const ExtractTextEvent(this.filePath);

  @override
  List<Object?> get props => [filePath];
}

class ResetEvent extends PdfExtractorEvent {
  const ResetEvent();
}


import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/pdf_extractor_bloc.dart';
import '../../bloc/pdf_extractor_event.dart';
import '../../bloc/pdf_extractor_state.dart';

class ControlCard extends StatelessWidget {
  const ControlCard({super.key});

  String _getStatusMessage(PdfExtractorState state) {
    if (state is PdfExtractorLoading) {
      return state.message;
    }
    if (state is PdfExtractorSuccess) {
      return state.statusMessage;
    }
    if (state is PdfExtractorError) {
      return state.errorMessage;
    }
    return 'No PDF selected';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PdfExtractorBloc, PdfExtractorState>(
      builder: (context, state) {
        final isLoading = state is PdfExtractorLoading;
        final statusMessage = _getStatusMessage(state);

        return Card(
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
                  statusMessage,
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: isLoading
                      ? null
                      : () => context.read<PdfExtractorBloc>().add(
                            const PickPdfEvent(),
                          ),
                  icon: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Icon(Icons.upload_file),
                  label: Text(
                    isLoading ? 'Processing...' : 'Select PDF File',
                    style: const TextStyle(fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    backgroundColor: isLoading
                        ? Colors.grey
                        : Colors.deepPurple.shade700,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}


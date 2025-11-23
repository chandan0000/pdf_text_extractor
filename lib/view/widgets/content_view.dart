import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/pdf_extractor_bloc.dart';
import '../../bloc/pdf_extractor_state.dart';
import 'empty_view.dart';
import 'loading_view.dart';
import 'error_view.dart';
import 'page_list_view.dart';

class ContentView extends StatelessWidget {
  const ContentView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PdfExtractorBloc, PdfExtractorState>(
      builder: (context, state) {
        if (state is PdfExtractorInitial) {
          return const EmptyView();
        }

        if (state is PdfExtractorLoading) {
          return LoadingView(message: state.message);
        }

        if (state is PdfExtractorError) {
          return ErrorView(errorMessage: state.errorMessage);
        }

        if (state is PdfExtractorSuccess) {
          return PageListView(pageTexts: state.pageTexts);
        }

        return const SizedBox.shrink();
      },
    );
  }
}


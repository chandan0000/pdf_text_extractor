import 'package:flutter/material.dart';
import '../../models/page_text.dart';
import 'page_text_card.dart';

class PageListView extends StatelessWidget {
  final List<PageText> pageTexts;

  const PageListView({super.key, required this.pageTexts});

  @override
  Widget build(BuildContext context) {
    if (pageTexts.isEmpty) {
      return Card(
        child: Center(
          child: Text(
            'No text found in PDF',
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(color: Colors.grey),
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: pageTexts.length,
      itemBuilder: (context, index) {
        return PageTextCard(pageText: pageTexts[index]);
      },
    );
  }
}


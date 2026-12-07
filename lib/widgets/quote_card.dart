import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/quote_provider.dart';

class QuoteCard extends StatelessWidget {
  const QuoteCard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QuoteProvider>();
    final quote = provider.quote;
    return Card(
      child: ListTile(
        leading: const Icon(Icons.format_quote),
        title: Text(
          quote?.text ?? 'Loading quote...',
          style: const TextStyle(fontStyle: FontStyle.italic),
        ),
        subtitle: quote == null
            ? null
            : Text(provider.offline
                ? '${quote.author} (offline)'
                : quote.author),
        trailing: provider.loading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2))
            : IconButton(
                tooltip: 'New quote',
                icon: const Icon(Icons.refresh),
                onPressed: provider.load,
              ),
      ),
    );
  }
}

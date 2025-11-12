import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/quote_provider.dart';
import '../models/quote.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<QuoteProvider>(context);
    final list = prov.savedQuotes;
    final fmt = NumberFormat.currency(symbol: '₹', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Quotes')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: list.isEmpty
            ? const Center(child: Text('No saved quotes yet'))
            : ListView.builder(
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final Quote q = list[i];
                  return Card(
                    child: ListTile(
                      title: Text(q.clientName.isEmpty ? 'Untitled' : q.clientName),
                      subtitle: Text('${q.status} • ${DateTime.fromMillisecondsSinceEpoch(q.createdAt).toLocal().toString().split(".").first}'),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        Text(fmt.format(q.grandTotal)),
                        const SizedBox(width: 12),
                        PopupMenuButton<String>(
                          onSelected: (v) async {
                            if (v == 'open') {
                              prov.loadQuoteToEditor(q.id);
                              Navigator.pop(context);
                            } else if (v == 'accept') {
                              await prov.updateQuoteStatus(q.id, 'Accepted');
                              prov.loadSavedQuotes();
                            } else if (v == 'delete') {
                              await prov.deleteSavedQuote(q.id);
                              prov.loadSavedQuotes();
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'open', child: Text('Open')),
                            PopupMenuItem(value: 'accept', child: Text('Mark Accepted')),
                            PopupMenuItem(value: 'delete', child: Text('Delete')),
                          ],
                        ),
                      ]),
                    ),
                  );
                }),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/line_item.dart';
import '../providers/quote_provider.dart';
import 'package:intl/intl.dart';

class LineItemRow extends StatelessWidget {
  final int index;
  const LineItemRow({required this.index});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuoteProvider>(context);
    final item = provider.quote.items[index];
    final currency = NumberFormat.currency(symbol: "₹");

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(labelText: "Item Name"),
              onChanged: (v) => provider.updateItem(index, item..name = v),
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(labelText: "Qty"),
                    keyboardType: TextInputType.number,
                    onChanged: (v) =>
                        provider.updateItem(index, item..quantity = int.tryParse(v) ?? 1),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(labelText: "Rate"),
                    keyboardType: TextInputType.number,
                    onChanged: (v) =>
                        provider.updateItem(index, item..rate = double.tryParse(v) ?? 0),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(labelText: "Discount"),
                    keyboardType: TextInputType.number,
                    onChanged: (v) =>
                        provider.updateItem(index, item..discount = double.tryParse(v) ?? 0),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(labelText: "Tax %"),
                    keyboardType: TextInputType.number,
                    onChanged: (v) =>
                        provider.updateItem(index, item..taxPercent = double.tryParse(v) ?? 0),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Total: ${currency.format(item.total)}",
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => provider.removeItem(index),
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}

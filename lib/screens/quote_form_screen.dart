import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/quote_provider.dart';
import '../widgets/line_item_card.dart';
import '../widgets/gradient_button.dart';
import 'preview_screen.dart';
import 'history_screen.dart';
import 'dashboard_screen.dart';

class QuoteFormScreen extends StatelessWidget {
  const QuoteFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuoteProvider>(context);
    final quote = provider.quote;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Product Quote Builder"),
        actions: [
          IconButton(
              icon: const Icon(Icons.history),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen()))),
          IconButton(
              icon: const Icon(Icons.dashboard),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DashboardScreen()))),
          IconButton(
            icon: Icon(theme.brightness == Brightness.dark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () =>
                provider.toggleTheme(theme.brightness == Brightness.dark ? Brightness.light : Brightness.dark),
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.only(left: 16, right: 16, top: 16, bottom: 90),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ✅ Client Section Inputs
              TextField(decoration: const InputDecoration(labelText: "Client Name"), onChanged: provider.updateClientName),
              const SizedBox(height: 8),
              TextField(decoration: const InputDecoration(labelText: "Client Address"), onChanged: provider.updateClientAddress),
              const SizedBox(height: 8),
              TextField(decoration: const InputDecoration(labelText: "Reference Number"), onChanged: provider.updateReference),

              const SizedBox(height: 12),

              // ✅ Currency + Tax dropdowns
              Row(
                children: [
                  const Text("Tax Mode: "),
                  DropdownButton<String>(
                    value: quote.taxMode,
                    items: const [
                      DropdownMenuItem(value: "Exclusive", child: Text("Exclusive")),
                      DropdownMenuItem(value: "Inclusive", child: Text("Inclusive")),
                    ],
                    onChanged: provider.updateTaxMode,
                  ),
                  const Spacer(),
                  const Text("Currency: "),
                  DropdownButton<String>(
                    value: quote.currencySymbol,
                    items: ['₹', '\$', '€', '£', '¥']
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: provider.updateCurrency,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // ✅ Item List
              ListView.builder(
                itemCount: quote.items.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (_, index) => LineItemCard(
                  index: index,
                  item: quote.items[index],
                  onChanged: (updated) => provider.updateItem(index, updated),
                  onRemove: () => provider.removeItem(index),
                ),
              ),

              const SizedBox(height: 10),

              GradientButton(onPressed: provider.addItem, child: const Text("➕ Add Item")),
            ],
          ),
        ),
      ),

      bottomSheet: Container(
        height: 80,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: GradientButton(
                onPressed: () async {
                  await provider.saveCurrentQuote(keepEditing: false);
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Saved to History ✅")));
                },
                child: const Text("Save"),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GradientButton(
                onPressed: () async {
                  await provider.saveCurrentQuote(keepEditing: true);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PreviewScreen()),
                  );
                },
                child: const Text("Preview"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

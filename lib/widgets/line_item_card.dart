import 'package:flutter/material.dart';
import '../models/line_item.dart';

class LineItemCard extends StatefulWidget {
  final int index;
  final LineItem item;
  final Function(LineItem) onChanged;
  final VoidCallback? onRemove;

  const LineItemCard({
    required this.index,
    required this.item,
    required this.onChanged,
    this.onRemove,
    Key? key,
  }) : super(key: key);

  @override
  State<LineItemCard> createState() => _LineItemCardState();
}

class _LineItemCardState extends State<LineItemCard> {
  late TextEditingController nameCtrl;
  late TextEditingController qtyCtrl;
  late TextEditingController rateCtrl;
  late TextEditingController taxCtrl;
  late TextEditingController discountCtrl;

  @override
  void initState() {
    super.initState();
    nameCtrl     = TextEditingController(text: widget.item.name);
    qtyCtrl      = TextEditingController(text: widget.item.quantity == 0 ? '' : widget.item.quantity.toString());
    rateCtrl     = TextEditingController(text: widget.item.rate == 0 ? '' : widget.item.rate.toString());
    taxCtrl      = TextEditingController(text: widget.item.taxPercent == 0 ? '' : widget.item.taxPercent.toString());
    discountCtrl = TextEditingController(text: widget.item.discount == 0 ? '' : widget.item.discount.toString());
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    qtyCtrl.dispose();
    rateCtrl.dispose();
    taxCtrl.dispose();
    discountCtrl.dispose();
    super.dispose();
  }

  void updateItem() {
    widget.onChanged(
      LineItem(
        name: nameCtrl.text,
        quantity: int.tryParse(qtyCtrl.text) ?? 0,
        rate: double.tryParse(rateCtrl.text) ?? 0.0,
        taxPercent: double.tryParse(taxCtrl.text) ?? 0.0,
        discount: double.tryParse(discountCtrl.text) ?? 0.0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ Item Name
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: "Item Name",
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => updateItem(),
            ),

            const SizedBox(height: 12),

            // ✅ Qty & Rate Row
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: qtyCtrl,
                    decoration: const InputDecoration(
                      labelText: "Quantity",
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (_) => updateItem(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: rateCtrl,
                    decoration: const InputDecoration(
                      labelText: "Rate",
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (_) => updateItem(),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ✅ Tax & Discount Row
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: taxCtrl,
                    decoration: const InputDecoration(
                      labelText: "Tax %",
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (_) => updateItem(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: discountCtrl,
                    decoration: const InputDecoration(
                      labelText: "Discount %",
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (_) => updateItem(),
                  ),
                ),
              ],
            ),

            // ✅ Remove Button
            if (widget.onRemove != null)
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: widget.onRemove,
                  tooltip: "Remove Item",
                ),
              ),
          ],
        ),
      ),
    );
  }
}

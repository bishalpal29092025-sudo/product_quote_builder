import 'dart:typed_data';
import 'dart:html' as html; // ✅ needed to force web download
import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/quote_provider.dart';
import '../models/quote.dart';
import '../widgets/gradient_button.dart';

class PreviewScreen extends StatelessWidget {
  const PreviewScreen({super.key});

  /// ✅ BUILD PDF DOCUMENT
  Future<Uint8List> _buildPdf(Quote quote) async {
    final pdf = pw.Document();
    final fmt = NumberFormat.currency(symbol: quote.currencySymbol);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context ctx) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                "BISHAL TECH",
                style: pw.TextStyle(
                    fontSize: 26, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 8),
              pw.Text("Quote / Invoice", style: const pw.TextStyle(fontSize: 18)),
              pw.Text("Reference: ${quote.reference}"),
              pw.SizedBox(height: 16),

              pw.Text("Bill To:", style: pw.TextStyle(fontSize: 16)),
              pw.Text(quote.clientName),
              pw.Text(quote.clientAddress),
              pw.SizedBox(height: 16),

              pw.Table(
                border: pw.TableBorder.all(),
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xffe6f2ff)),
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Item")),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Qty")),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Rate")),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Discount")),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Tax %")),
                      pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Total")),
                    ],
                  ),
                  ...quote.items.map(
                    (i) => pw.TableRow(
                      children: [
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(i.name)),
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("${i.quantity}")),
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(fmt.format(i.rate))),
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("${i.discount}%")),
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("${i.taxPercent}%")),
                        pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(fmt.format(i.total))),
                      ],
                    ),
                  )
                ],
              ),

              pw.SizedBox(height: 16),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text("Subtotal: ${fmt.format(quote.subtotal)}"),
                    pw.Text("Tax: ${fmt.format(quote.totalTax)}"),
                    pw.Text(
                      "Grand Total: ${fmt.format(quote.grandTotal)}",
                      style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 30),
              pw.Text("Thank you for choosing BISHAI TECH."),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  /// ✅ DOWNLOAD / WHATSAPP SHARE
  Future<void> _downloadOrShare(BuildContext context, Quote quote) async {
    final pdfBytes = await _buildPdf(quote);
    final filename = "Quote_${quote.reference}_${DateTime.now().millisecondsSinceEpoch}.pdf";

    if (kIsWeb) {
      /// ✅ Save to browser download folder (Chrome, Edge, Safari)
      final blob = html.Blob([pdfBytes], 'application/pdf');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..download = filename
        ..click();
      html.Url.revokeObjectUrl(url);
    } else {
      final dir = await getTemporaryDirectory();
      final filePath = "${dir.path}/$filename";
      final file = File(filePath);

      await file.writeAsBytes(pdfBytes);

      await Share.shareXFiles(
        [XFile(filePath)],
        text: "Quote generated from Bishal Tech",
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QuoteProvider>(context);
    final quote = provider.quote;
    final fmt = NumberFormat.currency(symbol: quote.currencySymbol);

    return Scaffold(
      appBar: AppBar(title: const Text("Quote Preview")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          ...quote.items.map(
                            (it) => ListTile(
                              title: Text(it.name.isEmpty ? "-" : it.name),
                              subtitle: Text("Qty: ${it.quantity}  Tax: ${it.taxPercent}%"),
                              trailing: Text(fmt.format(it.total)),
                            ),
                          ),
                          const Divider(),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text("Subtotal: ${fmt.format(quote.subtotal)}"),
                                Text("Tax: ${fmt.format(quote.totalTax)}"),
                                const SizedBox(height: 6),
                                Text(
                                  "Grand Total: ${fmt.format(quote.grandTotal)}",
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),
            GradientButton(
              onPressed: () => _downloadOrShare(context, quote),
              child: const Text("Download / Share"),
            )
          ],
        ),
      ),
    );
  }
}

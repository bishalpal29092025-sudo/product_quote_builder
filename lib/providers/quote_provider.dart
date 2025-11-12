import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/quote.dart';
import '../models/line_item.dart';

class QuoteProvider extends ChangeNotifier {
  Quote quote = Quote(items: [LineItem()]);
  List<Quote> savedQuotes = [];
  Brightness appBrightness = Brightness.light;

  /// ✅ Theme switch (Light / Dark)
  void toggleTheme(Brightness newTheme) {
    appBrightness = newTheme;
    notifyListeners();
  }

  /// ✅ Update Quote Form Values
  void updateClientName(String value) {
    quote.clientName = value;
    notifyListeners();
  }

  void updateClientAddress(String value) {
    quote.clientAddress = value;
    notifyListeners();
  }

  void updateReference(String value) {
    quote.reference = value;
    notifyListeners();
  }

  /// ✅ Fix for Dropdown expects nullable String?
  void updateCurrency(String? symbol) {
    quote.currencySymbol = symbol ?? '₹';
    notifyListeners();
  }

  /// ✅ Fix for Tax Mode dropdown
  void updateTaxMode(String? mode) {
    quote.taxMode = mode ?? "Exclusive";
    notifyListeners();
  }

  /// ✅ Line Items logic
  void addItem() {
    quote.items.add(LineItem());
    notifyListeners();
  }

  void removeItem(int index) {
    if (index >= 0 && index < quote.items.length) {
      quote.items.removeAt(index);
      notifyListeners();
    }
  }

  void updateItem(int index, LineItem updatedItem) {
    if (index >= 0 && index < quote.items.length) {
      quote.items[index] = updatedItem;
      notifyListeners();
    }
  }

  /// ✅ SAVE quote to local storage
  Future<void> saveCurrentQuote({bool keepEditing = false}) async {
    final prefs = await SharedPreferences.getInstance();

    // Set unique id on first save
    quote.id = quote.id.isEmpty
        ? DateTime.now().millisecondsSinceEpoch.toString()
        : quote.id;

    quote.createdAt = DateTime.now().millisecondsSinceEpoch;

    // Remove existing and insert updated at top
    savedQuotes.removeWhere((q) => q.id == quote.id);
    savedQuotes.insert(0, Quote.fromJson(quote.toJson()));

    await prefs.setString(
      "saved_quotes",
      jsonEncode(savedQuotes.map((e) => e.toJson()).toList()),
    );

    if (!keepEditing) {
      /// Clear form only when pressing save (not preview)
      quote = Quote(items: [LineItem()]);
    }

    notifyListeners();
  }

  /// ✅ Load saved quotes from SharedPreferences
  Future<void> loadSavedQuotes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('saved_quotes');

    if (raw != null) {
      savedQuotes = (jsonDecode(raw) as List)
          .map((e) => Quote.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }

    notifyListeners();
  }

  /// ✅ Delete saved quote
  Future<void> deleteSavedQuote(String id) async {
    savedQuotes.removeWhere((q) => q.id == id);
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      "saved_quotes",
      jsonEncode(savedQuotes.map((e) => e.toJson()).toList()),
    );

    notifyListeners();
  }

  /// ✅ FIX — Mark quote status (Sent / Accepted / Draft)
  Future<void> updateQuoteStatus(String id, String status) async {
    final prefs = await SharedPreferences.getInstance();

    final index = savedQuotes.indexWhere((q) => q.id == id);
    if (index != -1) {
      savedQuotes[index].status = status;

      await prefs.setString(
        "saved_quotes",
        jsonEncode(savedQuotes.map((e) => e.toJson()).toList()),
      );
    }

    notifyListeners();
  }

  /// ✅ Load saved quote into editor
  void loadQuoteToEditor(String id) {
    final found = savedQuotes.firstWhere(
      (q) => q.id == id,
      orElse: () => Quote(items: [LineItem()]),
    );

    quote = Quote.fromJson(found.toJson());
    notifyListeners();
  }
}

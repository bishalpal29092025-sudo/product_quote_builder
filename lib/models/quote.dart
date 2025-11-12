import 'line_item.dart';

class Quote {
  String id;
  String clientName;
  String clientAddress;
  String reference;
  String currencySymbol;
  String taxMode; // "Exclusive" or "Inclusive"
  String status; // Draft / Sent / Accepted
  int createdAt;
  List<LineItem> items;

  Quote({
    String? id,
    this.clientName = '',
    this.clientAddress = '',
    this.reference = '',
    this.currencySymbol = '₹',
    this.taxMode = 'Exclusive',
    this.status = 'Draft',
    int? createdAt,
    List<LineItem>? items,
  })  : id = id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch,
        items = items ?? [];

  double get subtotal {
    if (taxMode == 'Inclusive') {
      double s = 0.0;
      for (var it in items) {
        double base = it.taxPercent > 0 ? (it.rate / (1 + it.taxPercent / 100)) : it.rate;
        s += (base - it.discount) * it.quantity;
      }
      return s;
    } else {
      return items.fold(0.0, (sum, item) => sum + item.subtotal);
    }
  }

  double get totalTax {
    if (taxMode == 'Inclusive') {
      double total = items.fold(0.0, (sum, it) => sum + (it.rate - it.discount) * it.quantity);
      return total - subtotal;
    } else {
      return items.fold(0.0, (sum, item) => sum + item.taxAmount);
    }
  }

  double get grandTotal {
    if (taxMode == 'Inclusive') {
      return items.fold(0.0, (sum, it) => sum + (it.rate - it.discount) * it.quantity);
    } else {
      return subtotal + totalTax;
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'clientName': clientName,
        'clientAddress': clientAddress,
        'reference': reference,
        'currencySymbol': currencySymbol,
        'taxMode': taxMode,
        'status': status,
        'createdAt': createdAt,
        'items': items.map((e) => e.toJson()).toList(),
      };

  factory Quote.fromJson(Map<String, dynamic> j) => Quote(
        id: j['id'],
        clientName: j['clientName'] ?? '',
        clientAddress: j['clientAddress'] ?? '',
        reference: j['reference'] ?? '',
        currencySymbol: j['currencySymbol'] ?? '₹',
        taxMode: j['taxMode'] ?? 'Exclusive',
        status: j['status'] ?? 'Draft',
        createdAt: (j['createdAt'] ?? DateTime.now().millisecondsSinceEpoch) is int
            ? j['createdAt']
            : int.parse(j['createdAt'].toString()),
        items: (j['items'] as List<dynamic>?)
                ?.map((e) => LineItem.fromJson(Map<String, dynamic>.from(e)))
                .toList() ??
            [],
      );
}

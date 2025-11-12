class LineItem {
  String name;
  int quantity;
  double rate;
  double discount;
  double taxPercent;

  LineItem({
    this.name = '',
    this.quantity = 1,
    this.rate = 0.0,
    this.discount = 0.0,
    this.taxPercent = 0.0,
  });

  double get subtotal => (rate - discount) * quantity;
  double get taxAmount => subtotal * (taxPercent / 100);
  double get total => subtotal + taxAmount;

  Map<String, dynamic> toJson() => {
        'name': name,
        'quantity': quantity,
        'rate': rate,
        'discount': discount,
        'taxPercent': taxPercent,
      };

  factory LineItem.fromJson(Map<String, dynamic> j) => LineItem(
        name: j['name'] ?? '',
        quantity: (j['quantity'] ?? 1) is int ? j['quantity'] : int.parse(j['quantity'].toString()),
        rate: (j['rate'] ?? 0).toDouble(),
        discount: (j['discount'] ?? 0).toDouble(),
        taxPercent: (j['taxPercent'] ?? 0).toDouble(),
      );
}

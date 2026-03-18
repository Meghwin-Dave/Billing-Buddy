class InvoiceItem {
  final String description;
  final String hsn;
  final String quantity;
  final double rate;
  final double taxableValue;
  final double cgstPercent;
  final double sgstPercent;
  final double cgstAmount;
  final double sgstAmount;

  const InvoiceItem({
    required this.description,
    required this.hsn,
    required this.quantity,
    required this.rate,
    required this.taxableValue,
    required this.cgstPercent,
    required this.sgstPercent,
    required this.cgstAmount,
    required this.sgstAmount,
  });

  Map<String, dynamic> toMap() {
    return {
      'description': description,
      'hsn': hsn,
      'quantity': quantity,
      'rate': rate,
      'taxableValue': taxableValue,
      'cgstPercent': cgstPercent,
      'sgstPercent': sgstPercent,
      'cgstAmount': cgstAmount,
      'sgstAmount': sgstAmount,
    };
  }

  factory InvoiceItem.fromMap(Map<String, dynamic> map) {
    return InvoiceItem(
      description: map['description'] ?? '',
      hsn: map['hsn'] ?? '',
      quantity: map['quantity'] ?? '',
      rate: (map['rate'] as num?)?.toDouble() ?? 0.0,
      taxableValue: (map['taxableValue'] as num?)?.toDouble() ?? 0.0,
      cgstPercent: (map['cgstPercent'] as num?)?.toDouble() ?? 0.0,
      sgstPercent: (map['sgstPercent'] as num?)?.toDouble() ?? 0.0,
      cgstAmount: (map['cgstAmount'] as num?)?.toDouble() ?? 0.0,
      sgstAmount: (map['sgstAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

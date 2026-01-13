class Transaction {
  final int? id;
  final int tenantId;
  final double amount;
  final String type; // e.g., RENT
  final String date;
  final String description;
  final bool isPaid;

  Transaction({
    this.id,
    required this.tenantId,
    required this.amount,
    required this.type,
    required this.date,
    required this.description,
    required this.isPaid,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      tenantId: json['tenant_id'],
      amount: (json['amount'] as num).toDouble(),
      type: json['type'],
      date: json['date'],
      description: json['description'] ?? '',
      isPaid: json['is_paid'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tenant_id': tenantId,
      'amount': amount,
      'type': type,
      'date': date,
      'description': description,
      'is_paid': isPaid,
    };
  }
}

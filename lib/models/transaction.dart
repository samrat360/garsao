class Transaction {
  final int? id;
  final int? tenantId;
  final int? propertyId;
  final int? unitId;
  final double amount; // Legacy support
  final double dueAmount;
  final double paidAmount;
  final String type; // e.g., RENT
  final String date;
  final String description;
  final bool isPaid;
  final String paymentMethod;
  final Map<String, dynamic>? tenant;
  final Map<String, dynamic>? property;
  final Map<String, dynamic>? unit;


  Transaction({
    this.id,
    this.tenantId,
    this.propertyId,
    this.unitId,
    required this.amount,
    required this.dueAmount,
    required this.paidAmount,
    required this.type,
    required this.date,
    required this.description,
    required this.isPaid,
    required this.paymentMethod,
    this.tenant,
    this.property,
    this.unit,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      tenantId: json['tenant_id'],
      propertyId: json['property_id'],
      unitId: json['unit_id'],
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      dueAmount: (json['due_amount'] as num?)?.toDouble() ?? 0.0,
      paidAmount: (json['paid_amount'] as num?)?.toDouble() ?? 0.0,
      type: json['type'] ?? 'OTHER',
      date: json['date'] ?? '',
      description: json['description'] ?? '',
      isPaid: json['is_paid'] ?? false,
      paymentMethod: json['payment_method'] ?? 'CASH',
      tenant: json['tenant'],
      property: json['property'],
      unit: json['unit'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tenant_id': tenantId,
      'property_id': propertyId,
      'unit_id': unitId,
      'amount': amount,
      'due_amount': dueAmount,
      'paid_amount': paidAmount,
      'type': type,
      'date': date,
      'description': description,
      'is_paid': isPaid,
      'payment_method': paymentMethod,
    };
  }
}

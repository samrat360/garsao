class TenantLedger {
  final LedgerSummary summary;
  final List<LedgerTransaction> transactions;

  TenantLedger({
    required this.summary,
    required this.transactions,
  });

  factory TenantLedger.fromJson(Map<String, dynamic> json) {
    return TenantLedger(
      summary: LedgerSummary.fromJson(json['summary'] ?? {}),
      transactions: (json['transactions'] as List<dynamic>?)
              ?.map((e) => LedgerTransaction.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class LedgerSummary {
  final double totalInvoiced;
  final double totalPaid;
  final double advanceBalance;
  final double netOutstanding;

  LedgerSummary({
    required this.totalInvoiced,
    required this.totalPaid,
    required this.advanceBalance,
    required this.netOutstanding,
  });

  factory LedgerSummary.fromJson(Map<String, dynamic> json) {
    return LedgerSummary(
      totalInvoiced: (json['total_invoiced'] as num?)?.toDouble() ?? 0.0,
      totalPaid: (json['total_paid'] as num?)?.toDouble() ?? 0.0,
      advanceBalance: (json['advance_balance'] as num?)?.toDouble() ?? 0.0,
      netOutstanding: (json['net_outstanding'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class LedgerTransaction {
  final int id;
  final String type;
  final double dueAmount;
  final double paidAmount;
  final String date;
  final bool isPaid;
  final String? description;

  LedgerTransaction({
    required this.id,
    required this.type,
    required this.dueAmount,
    required this.paidAmount,
    required this.date,
    required this.isPaid,
    this.description,
  });

  factory LedgerTransaction.fromJson(Map<String, dynamic> json) {
    return LedgerTransaction(
      id: json['id'] ?? 0,
      type: json['type']?.toString() ?? '',
      dueAmount: (json['due_amount'] as num?)?.toDouble() ?? 0.0,
      paidAmount: (json['paid_amount'] as num?)?.toDouble() ?? 0.0,
      date: json['date']?.toString() ?? '',
      isPaid: json['is_paid'] ?? false,
      description: json['description']?.toString(),
    );
  }
}

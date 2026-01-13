class DashboardData {
  final int totalProperties;
  final int activeTenants;
  final double occupancyRate;
  final FinancialSummary financialSummary;

  DashboardData({
    required this.totalProperties,
    required this.activeTenants,
    required this.occupancyRate,
    required this.financialSummary,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      totalProperties: json['total_properties'] ?? 0,
      activeTenants: json['active_tenants'] ?? 0,
      occupancyRate: (json['occupancy_rate'] as num?)?.toDouble() ?? 0.0,
      financialSummary: FinancialSummary.fromJson(json['financial_summary'] ?? {}),
    );
  }
}

class FinancialSummary {
  final double totalRevenue;
  final double pendingPayments;

  FinancialSummary({
    required this.totalRevenue,
    required this.pendingPayments,
  });

  factory FinancialSummary.fromJson(Map<String, dynamic> json) {
    return FinancialSummary(
      totalRevenue: (json['total_revenue'] as num?)?.toDouble() ?? 0.0,
      pendingPayments: (json['pending_payments'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

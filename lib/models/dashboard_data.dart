class DashboardData {
  final int totalTenants;
  final double monthlyIncome;
  final double pendingDues;
  final int totalProperties;
  final double occupancyRate;
  final double collectionRate;
  final double retentionRate;
  final List<String> tenantsDueSoon;

  DashboardData({
    required this.totalTenants,
    required this.monthlyIncome,
    required this.pendingDues,
    required this.totalProperties,
    required this.occupancyRate,
    required this.collectionRate,
    required this.retentionRate,
    required this.tenantsDueSoon,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      totalTenants: json['total_tenants'] ?? 0,
      monthlyIncome: (json['monthly_income'] as num?)?.toDouble() ?? 0.0,
      pendingDues: (json['pending_dues'] as num?)?.toDouble() ?? 0.0,
      totalProperties: json['total_properties'] ?? 0,
      occupancyRate: (json['occupancy_rate'] as num?)?.toDouble() ?? 0.0,
      collectionRate: (json['collection_rate'] as num?)?.toDouble() ?? 0.0,
      retentionRate: (json['retention_rate'] as num?)?.toDouble() ?? 0.0,
      tenantsDueSoon: (json['tenants_due_soon'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    );
  }
}

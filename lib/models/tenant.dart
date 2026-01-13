class Tenant {
  final int? id;
  final String fullName;
  final String phone;
  final double rentAmount;
  final double depositAmount;
  final String startDate;
  final int propertyId;
  final String? profilePhoto;
  final String? contractFile;
  final String? token; // For public portal access

  Tenant({
    this.id,
    required this.fullName,
    required this.phone,
    required this.rentAmount,
    required this.depositAmount,
    required this.startDate,
    required this.propertyId,
    this.profilePhoto,
    this.contractFile,
    this.token,
  });

  factory Tenant.fromJson(Map<String, dynamic> json) {
    return Tenant(
      id: json['id'],
      fullName: json['full_name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      rentAmount: (json['rent_amount'] as num?)?.toDouble() ?? 0.0,
      depositAmount: (json['deposit_amount'] as num?)?.toDouble() ?? 0.0,
      startDate: json['start_date']?.toString() ?? '',
      propertyId: json['property_id'] is int ? json['property_id'] : int.tryParse(json['property_id']?.toString() ?? '0') ?? 0,
      profilePhoto: json['profile_photo'],
      contractFile: json['contract_file'],
      token: json['token'],
    );
  }

  // Note: For POST requests, we use FormData, handled in ApiService
  Map<String, dynamic> toJson() {
    return {
      'full_name': fullName,
      'phone': phone,
      'rent_amount': rentAmount,
      'deposit_amount': depositAmount,
      'start_date': startDate,
      'property_id': propertyId,
    };
  }
}

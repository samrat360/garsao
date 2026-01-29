class Tenant {
  final int? id;
  final String fullName;
  final String phone;
  final String? email;
  final String? address;
  final double rentAmount;
  final double depositAmount;
  final String startDate;
  final int propertyId;
  final int? unitId;
  final String? profilePhoto;
  final String? contractFile;
  final String? token; // For public portal access
  final String? propertyName;
  final String? unitNumber;
  final bool? depositCompleted;
  final String? leaseEnd;
  final String? nextRentDue;

  Tenant({
    this.id,
    required this.fullName,
    required this.phone,
    this.email,
    this.address,
    required this.rentAmount,
    required this.depositAmount,
    required this.startDate,
    required this.propertyId,
    this.unitId,
    this.profilePhoto,
    this.contractFile,
    this.token,
    this.propertyName,
    this.unitNumber,
    this.depositCompleted,
    this.leaseEnd,
    this.nextRentDue,
  });

  factory Tenant.fromJson(Map<String, dynamic> json) {
    // Handle contract from either top-level or documents object
    String? contract = json['contract_file'];
    if (contract == null && json['documents'] != null) {
      contract = json['documents']['contract'];
    }
    
    return Tenant(
      id: json['id'],
      fullName: json['full_name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString(),
      address: json['address']?.toString(),
      rentAmount: (json['rent_amount'] as num?)?.toDouble() ?? 0.0,
      depositAmount: (json['security_deposit'] as num?)?.toDouble() ?? (json['deposit_amount'] as num?)?.toDouble() ?? 0.0,
      startDate: json['start_date']?.toString() ?? '',
      propertyId: json['property_id'] is int ? json['property_id'] : int.tryParse(json['property_id']?.toString() ?? '0') ?? 0,
      unitId: json['unit_id'] is int ? json['unit_id'] : int.tryParse(json['unit_id']?.toString() ?? ''),
      profilePhoto: json['profile_photo'],
      contractFile: contract,
      token: json['token'],
      propertyName: json['property_name']?.toString(),
      unitNumber: json['unit_number']?.toString(),
      depositCompleted: json['deposit_completed'],
      leaseEnd: json['lease_end']?.toString(),
      nextRentDue: json['next_rent_due']?.toString(),
    );
  }

  // Note: For POST requests, we use FormData, handled in ApiService
  Map<String, dynamic> toJson() {
    return {
      'full_name': fullName,
      'phone': phone,
      'email': email,
      'address': address,
      'rent_amount': rentAmount,
      'security_deposit': depositAmount,
      'start_date': startDate,
      'property_id': propertyId,
      'unit_id': unitId,
    };
  }
}

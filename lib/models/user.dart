class User {
  final int id;
  final String email;
  final String role;
  final String fullName;
  final String phone;
  final String address;
  final String? profilePhoto;
  final bool? isActive;
  final bool? isApproved;
  final String? subscriptionExpiry;
  final int? planId;
  final String? fcmToken;

  User({
    required this.id,
    required this.email,
    required this.role,
    this.fullName = '',
    this.phone = '',
    this.address = '',
    this.profilePhoto,
    this.isActive,
    this.isApproved,
    this.subscriptionExpiry,
    this.planId,
    this.fcmToken,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      profilePhoto: json['profile_photo'],
      isActive: json['is_active'],
      isApproved: json['is_approved'],
      subscriptionExpiry: json['subscription_expiry'],
      planId: json['plan_id'],
      fcmToken: json['fcm_token'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'role': role,
      'full_name': fullName,
      'phone': phone,
      'address': address,
      'profile_photo': profilePhoto,
      'is_active': isActive,
      'is_approved': isApproved,
      'subscription_expiry': subscriptionExpiry,
      'plan_id': planId,
      'fcm_token': fcmToken,
    };
  }
}

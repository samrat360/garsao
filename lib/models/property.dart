class Property {
  final int? id;
  final String name;
  final String address;
  final String type;

  Property({
    this.id,
    required this.name,
    required this.address,
    required this.type,
  });

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      id: json['id'],
      name: json['name']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'address': address,
      'type': type,
    };
  }
}

class Property {
  final int? id;
  final String name;
  final String address;
  final String? description;
  final String type;

  Property({
    this.id,
    required this.name,
    required this.address,
    this.description,
    required this.type,
  });

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      id: json['id'],
      name: json['name']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      description: json['description']?.toString(),
      type: json['type']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'address': address,
      'description': description,
      'type': type,
    };
  }
}

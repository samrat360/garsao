import 'property.dart';

class Unit {
  final int? id;
  final int propertyId;
  final String unitNumber;
  final int? floor;
  final int? bedrooms;
  final int? bathrooms;
  final int? kitchens;
  final int? halls;
  final String? type;
  final Property? property;

  Unit({
    this.id,
    required this.propertyId,
    required this.unitNumber,
    this.floor,
    this.bedrooms,
    this.bathrooms,
    this.kitchens,
    this.halls,
    this.type,
    this.property,
  });

  factory Unit.fromJson(Map<String, dynamic> json) {
    return Unit(
      id: json['id'],
      propertyId: json['property_id'] is int ? json['property_id'] : int.tryParse(json['property_id']?.toString() ?? '0') ?? 0,
      unitNumber: json['unit_number']?.toString() ?? '',
      floor: json['floor'],
      bedrooms: json['bedrooms'],
      bathrooms: json['bathrooms'],
      kitchens: json['kitchens'],
      halls: json['halls'],
      type: json['type']?.toString(),
      property: json['property'] != null ? Property.fromJson(json['property']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'property_id': propertyId,
      'unit_number': unitNumber,
      'floor': floor,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'kitchens': kitchens,
      'halls': halls,
      'type': type,
    };
  }
}

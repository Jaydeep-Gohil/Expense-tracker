class Party {
  final String id;
  final String businessId;
  final String type; // 'person' | 'company'
  final String name;
  final String? email;
  final String? phone;
  final String? address;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Party({
    required this.id,
    required this.businessId,
    required this.type,
    required this.name,
    this.email,
    this.phone,
    this.address,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  String get typeLabel => type.toLowerCase() == 'company' ? 'Company' : 'Person';

  static String dbValueForType(String label) {
    return label.toLowerCase() == 'company' ? 'company' : 'person';
  }

  factory Party.fromMap(Map<String, dynamic> map) {
    return Party(
      id: map['id'] as String,
      businessId: map['business_id'] as String,
      type: map['type'] as String,
      name: map['name'] as String,
      email: map['email'] as String?,
      phone: map['phone'] as String?,
      address: map['address'] as String?,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}

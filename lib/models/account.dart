class Account {
  final String id;
  final String businessId;
  final String name;
  final String kind; // 'cash' | 'bank' | 'card' | 'wallet' | 'other'
  final double openingBalance;
  final double currentBalance;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Account({
    required this.id,
    required this.businessId,
    required this.name,
    required this.kind,
    required this.openingBalance,
    required this.currentBalance,
    required this.isArchived,
    required this.createdAt,
    required this.updatedAt,
  });

  String get kindLabel => labelForKind(kind);

  static String labelForKind(String kind) {
    switch (kind.toLowerCase()) {
      case 'bank':
        return 'Bank Account';
      case 'cash':
        return 'Cash';
      case 'card':
        return 'Credit Card';
      case 'wallet':
        return 'Digital Wallet';
      default:
        return 'Other';
    }
  }

  static String dbValueForKind(String label) {
    switch (label.toLowerCase()) {
      case 'bank':
      case 'bank account':
        return 'bank';
      case 'cash':
        return 'cash';
      case 'card':
      case 'credit card':
        return 'card';
      case 'wallet':
      case 'digital wallet':
        return 'wallet';
      default:
        return 'other';
    }
  }

  Account copyWith({
    String? name,
    String? kind,
    double? openingBalance,
    double? currentBalance,
    bool? isArchived,
    DateTime? updatedAt,
  }) {
    return Account(
      id: id,
      businessId: businessId,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      openingBalance: openingBalance ?? this.openingBalance,
      currentBalance: currentBalance ?? this.currentBalance,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory Account.fromMap(Map<String, dynamic> map, {double? balance}) {
    final opening = _toDouble(map['opening_balance']);
    return Account(
      id: map['id'] as String,
      businessId: map['business_id'] as String,
      name: map['name'] as String,
      kind: map['kind'] as String,
      openingBalance: opening,
      currentBalance: balance ?? opening,
      isArchived: map['is_archived'] as bool? ?? false,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }
}

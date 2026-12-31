class UserProfile {
  final String id;
  final String? fullName;
  final String? email;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserProfile({
    required this.id,
    this.fullName,
    this.email,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] as String,
      fullName: map['full_name'] as String?,
      email: map['email'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}

class Business {
  final String id;
  final String name;
  final String currencyCode;
  final String ownerId;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Business({
    required this.id,
    required this.name,
    required this.currencyCode,
    required this.ownerId,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  String get currencySymbol => currencySymbolFor(currencyCode);

  static String currencySymbolFor(String code) {
    switch (code.trim().toUpperCase()) {
      case 'INR':
        return '₹';
      case 'USD':
        return '\$';
      case 'EUR':
        return '€';
      case 'GBP':
        return '£';
      default:
        return code.trim().toUpperCase();
    }
  }

  factory Business.fromMap(Map<String, dynamic> map) {
    return Business(
      id: map['id'] as String,
      name: map['name'] as String,
      currencyCode: (map['currency_code'] as String).trim(),
      ownerId: map['owner_id'] as String,
      createdBy: map['created_by'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}

class BusinessMember {
  final String id;
  final String businessId;
  final String userId;
  final String role; // 'owner' | 'admin' | 'member' | 'viewer'
  final String? invitedBy;
  final DateTime joinedAt;
  final String? email;
  final String? fullName;

  const BusinessMember({
    required this.id,
    required this.businessId,
    required this.userId,
    required this.role,
    this.invitedBy,
    required this.joinedAt,
    this.email,
    this.fullName,
  });

  String get roleLabel {
    if (role.isEmpty) return role;
    return '${role[0].toUpperCase()}${role.substring(1)}';
  }

  String get displayEmail {
    if (email != null && email!.trim().isNotEmpty) return email!;
    return fullName?.trim().isNotEmpty == true
        ? fullName!
        : 'User ${userId.substring(0, userId.length >= 8 ? 8 : userId.length)}';
  }

  factory BusinessMember.fromMap(Map<String, dynamic> map) {
    final profile = map['profiles'] as Map<String, dynamic>?;
    return BusinessMember(
      id: map['id'] as String,
      businessId: map['business_id'] as String,
      userId: map['user_id'] as String,
      role: map['role'] as String,
      invitedBy: map['invited_by'] as String?,
      joinedAt: DateTime.parse(map['joined_at'] as String),
      email: profile?['email'] as String?,
      fullName: profile?['full_name'] as String?,
    );
  }
}

class Project {
  final String id;
  final String businessId;
  final String name;
  final String? description;
  final String status; // 'active' | 'archived' | 'closed'
  final DateTime createdAt;
  final DateTime updatedAt;

  const Project({
    required this.id,
    required this.businessId,
    required this.name,
    this.description,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isArchived => status == 'archived';

  String get statusLabel {
    switch (status.toLowerCase()) {
      case 'active':
        return 'Active';
      case 'closed':
        return 'Closed';
      case 'archived':
        return 'Archived';
      default:
        return status;
    }
  }

  static String dbValueForStatus(String label) {
    switch (label.toLowerCase()) {
      case 'active':
        return 'active';
      case 'closed':
      case 'completed':
        return 'closed';
      case 'archived':
        return 'archived';
      default:
        return 'active';
    }
  }

  factory Project.fromMap(Map<String, dynamic> map) {
    return Project(
      id: map['id'] as String,
      businessId: map['business_id'] as String,
      name: map['name'] as String,
      description: map['description'] as String?,
      status: map['status'] as String? ?? 'active',
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}

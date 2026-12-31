class TransactionRecord {
  final String id;
  final String businessId;
  final String type; // 'credit' (income) | 'debit' (expense)
  final double amount;
  final DateTime occurredOn;
  final String? description;
  final String createdBy;
  final String? paidFromAccountId;
  final String? receivedInAccountId;
  final String? categoryId;
  final String? projectId;
  final String? fromPartyId;
  final String? toPartyId;
  final String? attachmentUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TransactionRecord({
    required this.id,
    required this.businessId,
    required this.type,
    required this.amount,
    required this.occurredOn,
    this.description,
    required this.createdBy,
    this.paidFromAccountId,
    this.receivedInAccountId,
    this.categoryId,
    this.projectId,
    this.fromPartyId,
    this.toPartyId,
    this.attachmentUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isIncome => type == 'credit';
  String? get accountId => isIncome ? receivedInAccountId : paidFromAccountId;
  String? get partyId => isIncome ? fromPartyId : toPartyId;

  factory TransactionRecord.fromMap(Map<String, dynamic> map) {
    return TransactionRecord(
      id: map['id'] as String,
      businessId: map['business_id'] as String,
      type: map['type'] as String,
      amount: _toDouble(map['amount']),
      occurredOn: DateTime.parse(map['occurred_on'] as String),
      description: map['description'] as String?,
      createdBy: map['created_by'] as String,
      paidFromAccountId: map['paid_from_account_id'] as String?,
      receivedInAccountId: map['received_in_account_id'] as String?,
      categoryId: map['category_id'] as String?,
      projectId: map['project_id'] as String?,
      fromPartyId: map['from_party_id'] as String?,
      toPartyId: map['to_party_id'] as String?,
      attachmentUrl: map['attachment_url'] as String?,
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

class BusinessTotals {
  final double totalIncome;
  final double totalExpense;
  final double net;

  const BusinessTotals({
    this.totalIncome = 0,
    this.totalExpense = 0,
    this.net = 0,
  });

  factory BusinessTotals.fromMap(Map<String, dynamic> map) {
    double toDouble(dynamic v) {
      if (v == null) return 0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString()) ?? 0;
    }

    return BusinessTotals(
      totalIncome: toDouble(map['total_income']),
      totalExpense: toDouble(map['total_expense']),
      net: toDouble(map['net']),
    );
  }
}

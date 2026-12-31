import 'package:flutter/material.dart';

class CategoryItem {
  final String id;
  final String businessId;
  final String name;
  final String kind; // 'income' | 'expense' | 'both'
  final String? colorHex;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CategoryItem({
    required this.id,
    required this.businessId,
    required this.name,
    required this.kind,
    this.colorHex,
    required this.createdAt,
    required this.updatedAt,
  });

  String get kindLabel {
    switch (kind.toLowerCase()) {
      case 'income':
        return 'Income';
      case 'expense':
        return 'Expense';
      default:
        return 'Both';
    }
  }

  Color get color => colorFromHex(colorHex);

  static String dbValueForKind(String label) {
    switch (label.toLowerCase()) {
      case 'income':
        return 'income';
      case 'expense':
        return 'expense';
      default:
        return 'both';
    }
  }

  static Color colorFromHex(String? hex) {
    if (hex == null || hex.trim().isEmpty) {
      return const Color(0xFF39599D);
    }
    final cleaned = hex.trim().replaceFirst('#', '');
    final fullHex = cleaned.length == 6 ? 'FF$cleaned' : cleaned;
    final value = int.tryParse(fullHex, radix: 16);
    if (value == null) return const Color(0xFF39599D);
    return Color(value);
  }

  static String colorToHex(Color color) {
    final rgb = color.toARGB32() & 0x00FFFFFF;
    return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  factory CategoryItem.fromMap(Map<String, dynamic> map) {
    return CategoryItem(
      id: map['id'] as String,
      businessId: map['business_id'] as String,
      name: map['name'] as String,
      kind: map['kind'] as String,
      colorHex: map['color'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}

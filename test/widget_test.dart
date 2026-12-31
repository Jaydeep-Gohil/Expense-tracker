import 'package:expense_tracker/models/account.dart';
import 'package:expense_tracker/models/business.dart';
import 'package:expense_tracker/models/category.dart';
import 'package:expense_tracker/models/party.dart';
import 'package:expense_tracker/models/project.dart';
import 'package:expense_tracker/models/transaction_record.dart';
import 'package:expense_tracker/utils/formatters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Supabase model mappings', () {
    test('Account kind round-trip mapping', () {
      expect(Account.dbValueForKind('Cash'), 'cash');
      expect(Account.dbValueForKind('Bank'), 'bank');
      expect(Account.dbValueForKind('Bank Account'), 'bank');
      expect(Account.dbValueForKind('Card'), 'card');
      expect(Account.dbValueForKind('Credit Card'), 'card');
      expect(Account.dbValueForKind('Wallet'), 'wallet');
      expect(Account.dbValueForKind('Digital Wallet'), 'wallet');
      expect(Account.dbValueForKind('Other'), 'other');

      expect(Account.labelForKind('bank'), 'Bank Account');
      expect(Account.labelForKind('wallet'), 'Digital Wallet');
      expect(Account.labelForKind('card'), 'Credit Card');
    });

    test('Category kind and color hex mapping', () {
      expect(CategoryItem.dbValueForKind('Income'), 'income');
      expect(CategoryItem.dbValueForKind('Expense'), 'expense');
      expect(CategoryItem.dbValueForKind('Both'), 'both');

      const color = Color(0xFFFF3B30);
      expect(CategoryItem.colorToHex(color), '#FF3B30');
      expect(CategoryItem.colorFromHex('#FF3B30'), color);
    });

    test('Party type mapping matches DB check constraint', () {
      expect(Party.dbValueForType('Person'), 'person');
      expect(Party.dbValueForType('Company'), 'company');
    });

    test('Project status mapping matches DB check constraint', () {
      expect(Project.dbValueForStatus('Active'), 'active');
      expect(Project.dbValueForStatus('Closed'), 'closed');
      expect(Project.dbValueForStatus('Archived'), 'archived');
    });

    test('TransactionRecord resolves income and expense links correctly', () {
      final income = TransactionRecord.fromMap({
        'id': 't1',
        'business_id': 'b1',
        'type': 'credit',
        'amount': '1250.50',
        'occurred_on': '2026-04-18',
        'description': 'Milestone 1',
        'created_by': 'u1',
        'paid_from_account_id': null,
        'received_in_account_id': 'a1',
        'category_id': 'c1',
        'project_id': 'p1',
        'from_party_id': 'party1',
        'to_party_id': null,
        'created_at': '2026-04-18T10:00:00Z',
        'updated_at': '2026-04-18T10:00:00Z',
      });
      expect(income.isIncome, isTrue);
      expect(income.amount, 1250.5);
      expect(income.accountId, 'a1');
      expect(income.partyId, 'party1');

      final expense = TransactionRecord.fromMap({
        'id': 't2',
        'business_id': 'b1',
        'type': 'debit',
        'amount': 400,
        'occurred_on': '2026-04-19',
        'description': 'Cloud bill',
        'created_by': 'u1',
        'paid_from_account_id': 'a2',
        'received_in_account_id': null,
        'from_party_id': null,
        'to_party_id': 'party2',
        'created_at': '2026-04-19T10:00:00Z',
        'updated_at': '2026-04-19T10:00:00Z',
      });
      expect(expense.isIncome, isFalse);
      expect(expense.amount, 400);
      expect(expense.accountId, 'a2');
      expect(expense.partyId, 'party2');
    });

    test('Business currency symbol and formatter work', () {
      expect(Business.currencySymbolFor('INR'), '₹');
      expect(Business.currencySymbolFor('USD'), '\$');
      expect(AppFormatters.currency(18099.5, currencyCode: 'USD'), '\$18,099.50');
      expect(AppFormatters.currency(-500, currencyCode: 'INR'), '-₹500');
      expect(AppFormatters.ordinalDate(DateTime(2026, 4, 18)), '18th Apr 2026');
      expect(AppFormatters.ordinalDate(DateTime(2026, 1, 1)), '1st Jan 2026');
    });
  });
}

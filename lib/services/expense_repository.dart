import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/account.dart';
import '../models/business.dart';
import '../models/category.dart';
import '../models/party.dart';
import '../models/project.dart';
import '../models/transaction_record.dart';
import 'supabase_service.dart';

class ExpenseRepository {
  const ExpenseRepository();

  SupabaseClient get _client => SupabaseService.client;

  // Businesses
  Future<List<Business>> fetchBusinesses() async {
    final rows = await _client
        .from('businesses')
        .select()
        .isFilter('deleted_at', null)
        .order('created_at', ascending: true);

    return (rows as List)
        .map((e) => Business.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<Business> createBusiness({
    required String name,
    required String currencyCode,
  }) async {
    final userId = SupabaseService.requireUserId();
    final row = await _client
        .from('businesses')
        .insert({
          'name': name.trim(),
          'currency_code': currencyCode.trim().toUpperCase(),
          'owner_id': userId,
          'created_by': userId,
        })
        .select()
        .single();

    return Business.fromMap(Map<String, dynamic>.from(row));
  }

  Future<Business> updateBusiness({
    required String businessId,
    required String name,
    required String currencyCode,
  }) async {
    final row = await _client
        .from('businesses')
        .update({
          'name': name.trim(),
          'currency_code': currencyCode.trim().toUpperCase(),
        })
        .eq('id', businessId)
        .select()
        .single();

    return Business.fromMap(Map<String, dynamic>.from(row));
  }

  Future<void> deleteBusiness(String businessId) async {
    // Do NOT chain .select() on soft-deletes because SELECT RLS hides deleted rows.
    await _client
        .from('businesses')
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', businessId);
  }

  // Business Members
  Future<List<BusinessMember>> fetchMembers(String businessId) async {
    final rows = await _client
        .from('business_members')
        .select(
          'id, business_id, user_id, role, invited_by, joined_at, '
          'profiles!user_id(full_name, email)',
        )
        .eq('business_id', businessId)
        .order('joined_at', ascending: true);

    return (rows as List)
        .map((e) => BusinessMember.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> addMemberByEmail({
    required String businessId,
    required String email,
    required String role,
  }) async {
    await _client.rpc(
      'add_business_member_by_email',
      params: {
        'p_business': businessId,
        'p_email': email.trim().toLowerCase(),
        'p_role': role.trim().toLowerCase(),
      },
    );
  }

  Future<void> updateMemberRole({
    required String memberId,
    required String role,
  }) async {
    await _client
        .from('business_members')
        .update({'role': role.trim().toLowerCase()})
        .eq('id', memberId);
  }

  Future<void> removeMember(String memberId) async {
    await _client.from('business_members').delete().eq('id', memberId);
  }

  // Accounts
  Future<List<Account>> fetchAccounts(String businessId) async {
    final rows = await _client
        .from('accounts')
        .select()
        .eq('business_id', businessId)
        .isFilter('deleted_at', null)
        .order('created_at', ascending: true);

    final rawList = (rows as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    // One batch RPC instead of one RPC per account (N+1 elimination).
    // Falls back to the per-account RPC if the migration is not deployed yet.
    Map<String, double> balanceById = {};
    try {
      final result = await _client.rpc(
        'account_balances',
        params: {'p_business': businessId},
      );
      if (result is List) {
        for (final entry in result) {
          final map = Map<String, dynamic>.from(entry as Map);
          final id = map['account_id'] as String?;
          if (id != null) {
            balanceById[id] = _toDouble(map['current_balance']);
          }
        }
      }
    } catch (_) {
      // Migration not deployed yet — fall through to per-account calls.
      balanceById = {};
    }

    if (balanceById.isEmpty && rawList.isNotEmpty) {
      final balances = await Future.wait(
        rawList.map((row) async {
          final result = await _client.rpc(
            'account_balance',
            params: {
              'p_business': businessId,
              'p_account': row['id'] as String,
            },
          );
          return _toDouble(result);
        }),
      );
      for (var i = 0; i < rawList.length; i++) {
        balanceById[rawList[i]['id'] as String] = balances[i];
      }
    }

    return rawList.map((row) {
      final id = row['id'] as String;
      return Account.fromMap(row, balance: balanceById[id]);
    }).toList();
  }

  Future<Account> createAccount({
    required String businessId,
    required String name,
    required String kind,
    required double openingBalance,
  }) async {
    final row = await _client
        .from('accounts')
        .insert({
          'business_id': businessId,
          'name': name.trim(),
          'kind': Account.dbValueForKind(kind),
          'opening_balance': openingBalance,
        })
        .select()
        .single();

    return Account.fromMap(
      Map<String, dynamic>.from(row),
      balance: openingBalance,
    );
  }

  Future<void> setAccountArchived({
    required String accountId,
    required bool isArchived,
  }) async {
    await _client
        .from('accounts')
        .update({'is_archived': isArchived})
        .eq('id', accountId);
  }

  Future<void> deleteAccount(String accountId) async {
    await _client
        .from('accounts')
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', accountId);
  }

  // Categories
  Future<List<CategoryItem>> fetchCategories(String businessId) async {
    final rows = await _client
        .from('categories')
        .select()
        .eq('business_id', businessId)
        .isFilter('deleted_at', null)
        .order('created_at', ascending: true);

    return (rows as List)
        .map((e) => CategoryItem.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<CategoryItem> createCategory({
    required String businessId,
    required String name,
    required String kind,
    String? colorHex,
  }) async {
    final row = await _client
        .from('categories')
        .insert({
          'business_id': businessId,
          'name': name.trim(),
          'kind': CategoryItem.dbValueForKind(kind),
          'color': colorHex,
        })
        .select()
        .single();

    return CategoryItem.fromMap(Map<String, dynamic>.from(row));
  }

  Future<void> deleteCategory(String categoryId) async {
    await _client
        .from('categories')
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', categoryId);
  }

  // Projects
  Future<List<Project>> fetchProjects(String businessId) async {
    final rows = await _client
        .from('projects')
        .select()
        .eq('business_id', businessId)
        .isFilter('deleted_at', null)
        .order('created_at', ascending: false);

    return (rows as List)
        .map((e) => Project.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<Project> createProject({
    required String businessId,
    required String name,
    String? description,
    String status = 'active',
  }) async {
    final row = await _client
        .from('projects')
        .insert({
          'business_id': businessId,
          'name': name.trim(),
          'description': (description?.trim().isEmpty ?? true)
              ? null
              : description!.trim(),
          'status': Project.dbValueForStatus(status),
        })
        .select()
        .single();

    return Project.fromMap(Map<String, dynamic>.from(row));
  }

  Future<void> updateProjectStatus({
    required String projectId,
    required String status,
  }) async {
    await _client
        .from('projects')
        .update({'status': Project.dbValueForStatus(status)})
        .eq('id', projectId);
  }

  Future<void> deleteProject(String projectId) async {
    await _client
        .from('projects')
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', projectId);
  }

  // Parties
  Future<List<Party>> fetchParties(String businessId) async {
    final rows = await _client
        .from('parties')
        .select()
        .eq('business_id', businessId)
        .isFilter('deleted_at', null)
        .order('created_at', ascending: false);

    return (rows as List)
        .map((e) => Party.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<Party> createParty({
    required String businessId,
    required String type,
    required String name,
    String? email,
    String? phone,
    String? address,
    String? notes,
  }) async {
    String? clean(String? value) {
      if (value == null || value.trim().isEmpty) return null;
      return value.trim();
    }

    final row = await _client
        .from('parties')
        .insert({
          'business_id': businessId,
          'type': Party.dbValueForType(type),
          'name': name.trim(),
          'email': clean(email),
          'phone': clean(phone),
          'address': clean(address),
          'notes': clean(notes),
        })
        .select()
        .single();

    return Party.fromMap(Map<String, dynamic>.from(row));
  }

  Future<void> deleteParty(String partyId) async {
    await _client
        .from('parties')
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', partyId);
  }

  // Transactions & Totals
  Future<List<TransactionRecord>> fetchTransactions(
    String businessId, {
    int limit = 100,
  }) async {
    final rows = await _client
        .from('transactions')
        .select()
        .eq('business_id', businessId)
        .isFilter('deleted_at', null)
        .order('occurred_on', ascending: false)
        .order('created_at', ascending: false)
        .limit(limit);

    return (rows as List)
        .map(
          (e) => TransactionRecord.fromMap(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
  }

  Future<BusinessTotals> fetchBusinessTotals(
    String businessId, {
    DateTime? from,
    DateTime? to,
  }) async {
    final result = await _client.rpc(
      'business_totals',
      params: {
        'p_business': businessId,
        'p_from': from == null ? null : _toDateString(from),
        'p_to': to == null ? null : _toDateString(to),
      },
    );

    if (result is List && result.isNotEmpty) {
      return BusinessTotals.fromMap(
        Map<String, dynamic>.from(result.first as Map),
      );
    }
    if (result is Map) {
      return BusinessTotals.fromMap(Map<String, dynamic>.from(result));
    }
    return const BusinessTotals();
  }

  Future<TransactionRecord> createTransaction({
    required String businessId,
    required bool isIncome,
    required double amount,
    required DateTime occurredOn,
    String? description,
    required String accountId,
    String? partyId,
    String? projectId,
    String? categoryId,
  }) async {
    final userId = SupabaseService.requireUserId();
    final payload = <String, dynamic>{
      'business_id': businessId,
      'type': isIncome ? 'credit' : 'debit',
      'amount': amount,
      'occurred_on': _toDateString(occurredOn),
      'description': (description?.trim().isEmpty ?? true)
          ? null
          : description!.trim(),
      'created_by': userId,
      'paid_from_account_id': isIncome ? null : accountId,
      'received_in_account_id': isIncome ? accountId : null,
      'category_id': categoryId,
      'project_id': projectId,
      'from_party_id': isIncome ? partyId : null,
      'to_party_id': isIncome ? null : partyId,
    };

    final row = await _client
        .from('transactions')
        .insert(payload)
        .select()
        .single();

    return TransactionRecord.fromMap(Map<String, dynamic>.from(row));
  }

  Future<void> deleteTransaction(String transactionId) async {
    await _client
        .from('transactions')
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', transactionId);
  }

  static String _toDateString(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }
}

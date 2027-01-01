import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/account.dart';
import '../models/business.dart';
import '../models/category.dart';
import '../models/party.dart';
import '../models/project.dart';
import '../models/transaction_record.dart';
import '../services/auth_service.dart';
import '../services/expense_repository.dart';
import '../services/supabase_service.dart';
import '../utils/formatters.dart';

class AppState extends ChangeNotifier {
  final AuthService _auth;
  final ExpenseRepository _repo;
  StreamSubscription<AuthState>? _authSub;

  AppState({
    AuthService auth = const AuthService(),
    ExpenseRepository repo = const ExpenseRepository(),
  }) : _auth = auth,
       _repo = repo;

  UserProfile? profile;
  List<Business> businesses = [];
  Business? selectedBusiness;

  List<Account> accounts = [];
  List<CategoryItem> categories = [];
  List<Project> projects = [];
  List<Party> parties = [];
  List<BusinessMember> members = [];
  List<TransactionRecord> transactions = [];
  BusinessTotals totals = const BusinessTotals();

  bool isInitializing = true;
  bool isLoadingBusinessData = false;
  bool isPasswordRecovery = false;
  String? errorMessage;
  String? authLinkError;

  AuthService get auth => _auth;
  User? get currentUser => _auth.currentUser;
  bool get isAuthenticated => currentUser != null;

  double get totalBalance =>
      accounts.fold(0, (sum, account) => sum + account.currentBalance);

  String get currentCurrencyCode => selectedBusiness?.currencyCode ?? 'INR';

  BusinessMember? get currentMembership {
    final userId = currentUser?.id;
    if (userId == null) return null;
    for (final m in members) {
      if (m.userId == userId) return m;
    }
    return null;
  }

  bool get canWrite {
    final role = currentMembership?.role;
    return role == 'owner' || role == 'admin' || role == 'member';
  }

  bool get canManageMembers {
    final role = currentMembership?.role;
    return role == 'owner' || role == 'admin';
  }

  bool get isOwner => currentMembership?.role == 'owner';

  String accountNameById(String? id) {
    if (id == null) return 'Account';
    for (final a in accounts) {
      if (a.id == id) return a.name;
    }
    return 'Account';
  }

  String categoryNameById(String? id) {
    if (id == null) return 'Uncategorized';
    for (final c in categories) {
      if (c.id == id) return c.name;
    }
    return 'Uncategorized';
  }

  String partyNameById(String? id) {
    if (id == null) return 'No Party';
    for (final p in parties) {
      if (p.id == id) return p.name;
    }
    return 'No Party';
  }

  String projectNameById(String? id) {
    if (id == null) return 'None';
    for (final p in projects) {
      if (p.id == id) return p.name;
    }
    return 'None';
  }

  List<Map<String, dynamic>> get monthlyChartData {
    final now = DateTime.now();
    final buckets = <DateTime>[];
    for (int i = 5; i >= 0; i--) {
      buckets.add(DateTime(now.year, now.month - i, 1));
    }

    final incomes = List<double>.filled(6, 0);
    final expenses = List<double>.filled(6, 0);

    for (final tx in transactions) {
      for (int i = 0; i < buckets.length; i++) {
        final b = buckets[i];
        if (tx.occurredOn.year == b.year && tx.occurredOn.month == b.month) {
          if (tx.isIncome) {
            incomes[i] += tx.amount;
          } else {
            expenses[i] += tx.amount;
          }
          break;
        }
      }
    }

    double maxVal = 0;
    for (int i = 0; i < 6; i++) {
      maxVal = math.max(maxVal, math.max(incomes[i], expenses[i]));
    }

    return List.generate(6, (i) {
      final double incomeFactor = maxVal == 0
          ? 0.0
          : (incomes[i] / maxVal).clamp(0.0, 1.0);
      final double expenseFactor = maxVal == 0
          ? 0.0
          : (expenses[i] / maxVal).clamp(0.0, 1.0);
      return {
        'month': AppFormatters.shortMonth(buckets[i].month),
        'income': incomeFactor,
        'expense': expenseFactor,
      };
    });
  }

  Future<void>? _initialLoadFuture;
  String? _initialLoadUserId;

  /// Waits for the first auth event so the restored session (if any)
  /// is known before the first frame. This prevents the Login screen
  /// from ever being built for an already signed-in user on reopen.
  Future<void> waitForInitialSession() async {
    try {
      await _auth.authStateChanges.first;
    } catch (_) {
      // No session / stream error: fall through to signed-out handling.
    }
  }

  void startListeningAuth() {
    _authSub?.cancel();
    _authSub = _auth.authStateChanges.listen(
      (data) {
        if (data.event == AuthChangeEvent.passwordRecovery) {
          authLinkError = null;
          isPasswordRecovery = true;
          notifyListeners();
          return;
        }
        if (data.event == AuthChangeEvent.signedOut) {
          _initialLoadUserId = null;
          _initialLoadFuture = null;
          _clearState();
          notifyListeners();
        } else if (data.event == AuthChangeEvent.signedIn ||
            data.event == AuthChangeEvent.initialSession) {
          authLinkError = null;
          unawaited(_loadInitialDataOnce());
        }
      },
      onError: (Object error, StackTrace _) {
        authLinkError = SupabaseService.formatError(error);
        notifyListeners();
      },
    );
  }

  Future<void> _loadInitialDataOnce() {
    final userId = currentUser?.id;
    if (userId == null) {
      return loadInitialData();
    }
    if (_initialLoadUserId == userId && _initialLoadFuture != null) {
      return _initialLoadFuture!;
    }
    _initialLoadUserId = userId;
    late Future<void> future;
    future = loadInitialData().whenComplete(() {
      if (identical(_initialLoadFuture, future)) {
        _initialLoadFuture = null;
        _initialLoadUserId = null;
      }
    });
    _initialLoadFuture = future;
    return future;
  }

  void clearAuthLinkError() {
    authLinkError = null;
  }

  void clearPasswordRecovery() {
    if (!isPasswordRecovery) return;
    isPasswordRecovery = false;
    notifyListeners();
  }

  void _clearState() {
    isPasswordRecovery = false;
    profile = null;
    businesses = [];
    selectedBusiness = null;
    accounts = [];
    categories = [];
    projects = [];
    parties = [];
    members = [];
    transactions = [];
    totals = const BusinessTotals();
    errorMessage = null;
    isLoadingBusinessData = false;
  }

  Future<void> loadInitialData() async {
    if (!isAuthenticated) {
      _clearState();
      isInitializing = false;
      notifyListeners();
      return;
    }

    isInitializing = true;
    errorMessage = null;
    notifyListeners();

    try {
      // Profile and businesses are independent — fetch concurrently.
      final results = await Future.wait([
        _auth.fetchProfile(),
        _repo.fetchBusinesses(),
      ]);
      profile = results[0] as UserProfile?;
      businesses = results[1] as List<Business>;

      if (businesses.isEmpty) {
        selectedBusiness = null;
        accounts = [];
        categories = [];
        projects = [];
        parties = [];
        members = [];
        transactions = [];
        totals = const BusinessTotals();
      } else {
        final existingId = selectedBusiness?.id;
        selectedBusiness = businesses.firstWhere(
          (b) => b.id == existingId,
          orElse: () => businesses.first,
        );
      }
    } catch (e) {
      errorMessage = SupabaseService.formatError(e);
    } finally {
      // Business details load in the background so the dashboard shell
      // appears immediately; screens show their existing loading states
      // until the data arrives.
      isInitializing = false;
      notifyListeners();
    }

    if (selectedBusiness != null) {
      isLoadingBusinessData = true;
      notifyListeners();
      try {
        await _loadBusinessDataInternal(selectedBusiness!.id);
      } catch (e) {
        errorMessage = SupabaseService.formatError(e);
      } finally {
        isLoadingBusinessData = false;
        notifyListeners();
      }
    }
  }

  Future<void> refreshBusinessData() async {
    final biz = selectedBusiness;
    if (biz == null) return;
    isLoadingBusinessData = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _loadBusinessDataInternal(biz.id);
    } catch (e) {
      errorMessage = SupabaseService.formatError(e);
    } finally {
      isLoadingBusinessData = false;
      notifyListeners();
    }
  }

  Future<void> _loadBusinessDataInternal(String businessId) async {
    final results = await Future.wait([
      _repo.fetchAccounts(businessId),
      _repo.fetchCategories(businessId),
      _repo.fetchProjects(businessId),
      _repo.fetchParties(businessId),
      _repo.fetchMembers(businessId),
      _repo.fetchTransactions(businessId),
      _repo.fetchBusinessTotals(businessId),
    ]);

    accounts = results[0] as List<Account>;
    categories = results[1] as List<CategoryItem>;
    projects = results[2] as List<Project>;
    parties = results[3] as List<Party>;
    members = results[4] as List<BusinessMember>;
    transactions = results[5] as List<TransactionRecord>;
    totals = results[6] as BusinessTotals;
  }

  Future<void> switchBusiness(Business business) async {
    if (selectedBusiness?.id == business.id) return;
    selectedBusiness = business;
    await refreshBusinessData();
  }

  Future<void> switchBusinessByName(String name) async {
    for (final b in businesses) {
      if (b.name == name) {
        await switchBusiness(b);
        return;
      }
    }
  }

  String _requireBusinessId() {
    final id = selectedBusiness?.id;
    if (id == null) {
      throw Exception('Please create or select a business first.');
    }
    return id;
  }

  // Auth / Profile Mutations
  Future<void> updateProfileName(String fullName) async {
    profile = await _auth.updateProfile(fullName: fullName);
    notifyListeners();
  }

  Future<void> signOut() async {
    await _auth.signOut();
    _clearState();
    notifyListeners();
  }

  // Business Mutations
  Future<Business> createBusiness({
    required String name,
    required String currencyCode,
  }) async {
    final created = await _repo.createBusiness(
      name: name,
      currencyCode: currencyCode,
    );
    businesses = [...businesses, created];
    selectedBusiness = created;
    notifyListeners();
    await refreshBusinessData();
    return created;
  }

  Future<Business> updateCurrentBusiness({
    required String name,
    required String currencyCode,
  }) async {
    final bizId = _requireBusinessId();
    final updated = await _repo.updateBusiness(
      businessId: bizId,
      name: name,
      currencyCode: currencyCode,
    );
    businesses = businesses
        .map((b) => b.id == updated.id ? updated : b)
        .toList();
    selectedBusiness = updated;
    notifyListeners();
    return updated;
  }

  Future<void> deleteCurrentBusiness() async {
    final bizId = _requireBusinessId();
    await _repo.deleteBusiness(bizId);
    businesses = businesses.where((b) => b.id != bizId).toList();
    selectedBusiness = businesses.isNotEmpty ? businesses.first : null;
    if (selectedBusiness != null) {
      await refreshBusinessData();
    } else {
      accounts = [];
      categories = [];
      projects = [];
      parties = [];
      members = [];
      transactions = [];
      totals = const BusinessTotals();
      notifyListeners();
    }
  }

  // Account Mutations
  Future<Account> createAccount({
    required String name,
    required String kind,
    required double openingBalance,
  }) async {
    final created = await _repo.createAccount(
      businessId: _requireBusinessId(),
      name: name,
      kind: kind,
      openingBalance: openingBalance,
    );
    accounts = [...accounts, created];
    notifyListeners();
    return created;
  }

  Future<void> toggleAccountArchived(Account account) async {
    final next = !account.isArchived;
    await _repo.setAccountArchived(accountId: account.id, isArchived: next);
    accounts = accounts
        .map((a) => a.id == account.id ? a.copyWith(isArchived: next) : a)
        .toList();
    notifyListeners();
  }

  Future<void> deleteAccount(String accountId) async {
    await _repo.deleteAccount(accountId);
    accounts = accounts.where((a) => a.id != accountId).toList();
    notifyListeners();
  }

  // Category Mutations
  Future<CategoryItem> createCategory({
    required String name,
    required String kind,
    String? colorHex,
  }) async {
    final created = await _repo.createCategory(
      businessId: _requireBusinessId(),
      name: name,
      kind: kind,
      colorHex: colorHex,
    );
    categories = [...categories, created];
    notifyListeners();
    return created;
  }

  Future<void> deleteCategory(String categoryId) async {
    await _repo.deleteCategory(categoryId);
    categories = categories.where((c) => c.id != categoryId).toList();
    notifyListeners();
  }

  // Project Mutations
  Future<Project> createProject({
    required String name,
    String? description,
    String status = 'active',
  }) async {
    final created = await _repo.createProject(
      businessId: _requireBusinessId(),
      name: name,
      description: description,
      status: status,
    );
    projects = [created, ...projects];
    notifyListeners();
    return created;
  }

  Future<void> updateProjectStatus(String projectId, String status) async {
    await _repo.updateProjectStatus(projectId: projectId, status: status);
    await refreshBusinessData();
  }

  Future<void> deleteProject(String projectId) async {
    await _repo.deleteProject(projectId);
    projects = projects.where((p) => p.id != projectId).toList();
    notifyListeners();
  }

  // Party Mutations
  Future<Party> createParty({
    required String type,
    required String name,
    String? email,
    String? phone,
    String? address,
    String? notes,
  }) async {
    final created = await _repo.createParty(
      businessId: _requireBusinessId(),
      type: type,
      name: name,
      email: email,
      phone: phone,
      address: address,
      notes: notes,
    );
    parties = [created, ...parties];
    notifyListeners();
    return created;
  }

  Future<void> deleteParty(String partyId) async {
    await _repo.deleteParty(partyId);
    parties = parties.where((p) => p.id != partyId).toList();
    notifyListeners();
  }

  // Member Mutations
  Future<void> addMemberByEmail({
    required String email,
    required String role,
  }) async {
    await _repo.addMemberByEmail(
      businessId: _requireBusinessId(),
      email: email,
      role: role,
    );
    members = await _repo.fetchMembers(_requireBusinessId());
    notifyListeners();
  }

  Future<void> updateMemberRole(String memberId, String role) async {
    await _repo.updateMemberRole(memberId: memberId, role: role);
    members = await _repo.fetchMembers(_requireBusinessId());
    notifyListeners();
  }

  Future<void> removeMember(String memberId) async {
    await _repo.removeMember(memberId);
    members = members.where((m) => m.id != memberId).toList();
    notifyListeners();
  }

  // Transaction Mutations
  Future<List<TransactionRecord>> fetchAllTransactions({
    required String businessId,
    int limit = 100,
  }) {
    return _repo.fetchTransactions(businessId, limit: limit);
  }

  Future<TransactionRecord> createTransaction({
    required bool isIncome,
    required double amount,
    required DateTime occurredOn,
    String? description,
    required String accountId,
    String? partyId,
    String? projectId,
    String? categoryId,
  }) async {
    final created = await _repo.createTransaction(
      businessId: _requireBusinessId(),
      isIncome: isIncome,
      amount: amount,
      occurredOn: occurredOn,
      description: description,
      accountId: accountId,
      partyId: partyId,
      projectId: projectId,
      categoryId: categoryId,
    );
    await refreshBusinessData();
    return created;
  }

  Future<void> deleteTransaction(String transactionId) async {
    await _repo.deleteTransaction(transactionId);
    await refreshBusinessData();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope found in context.');
    return scope!.notifier!;
  }

  static AppState read(BuildContext context) {
    final element = context.getElementForInheritedWidgetOfExactType<AppScope>();
    assert(element != null, 'No AppScope found in context.');
    return (element!.widget as AppScope).notifier!;
  }
}

import 'dart:typed_data';
import 'package:luma_finanzas/data/repositories/finance_repository.dart';
import 'package:luma_finanzas/data/services/financial_insights_service.dart';
import 'package:luma_finanzas/data/services/screenshot_ai_service.dart';
import 'package:luma_finanzas/domain/models/finance_models.dart';
import 'package:material_ui/material_ui.dart';

class FinanceViewModel extends ChangeNotifier {
  FinanceViewModel({
    required this._repository,
    required this._screenshotAiService,
    required this._insightsService,
  });

  final FinanceRepository _repository;
  final ScreenshotAiService _screenshotAiService;
  final FinancialInsightsService _insightsService;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  bool _hideAmounts = false;
  bool get hideAmounts => _hideAmounts;

  bool _darkMode = false;
  bool get darkMode => _darkMode;

  String _userName = 'Felipe';
  String get userName => _userName;

  String _geminiApiKey = '';
  String get geminiApiKey => _geminiApiKey;
  bool get hasGeminiApiKey => _geminiApiKey.trim().isNotEmpty;

  CurrencyCode _primaryCurrency = CurrencyCode.cop;
  CurrencyCode get primaryCurrency => _primaryCurrency;

  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime get selectedMonth => _selectedMonth;

  List<FinanceAccount> _accounts = const [];
  List<FinanceAccount> get accounts => List.unmodifiable(_accounts);

  List<FinanceTransaction> _transactions = const [];
  List<FinanceTransaction> get transactions => List.unmodifiable(_transactions);

  List<BudgetLimit> _budgets = const [];
  List<BudgetLimit> get budgets => List.unmodifiable(_budgets);

  List<SavingsGoal> _goals = const [];
  List<SavingsGoal> get goals => List.unmodifiable(_goals);

  List<RecurringBill> _recurringBills = const [];
  List<RecurringBill> get recurringBills => List.unmodifiable(_recurringBills);

  List<QuincenaPayment> _quincenaPayments = const [];
  List<QuincenaPayment> get quincenaPayments =>
      List.unmodifiable(_quincenaPayments);

  bool _isDemoData = false;
  bool get isDemoData => _isDemoData;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    try {
      final snapshot = await _repository.loadOrInitialize();
      _applySnapshot(snapshot);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _applySnapshot(FinanceSnapshot snapshot) {
    _accounts = List<FinanceAccount>.from(snapshot.accounts);
    _transactions = List<FinanceTransaction>.from(snapshot.transactions)
      ..sort((a, b) => b.date.compareTo(a.date));
    _budgets = List<BudgetLimit>.from(snapshot.budgets);
    _goals = List<SavingsGoal>.from(snapshot.goals);
    _recurringBills = List<RecurringBill>.from(snapshot.recurringBills);
    _quincenaPayments = List<QuincenaPayment>.from(snapshot.quincenaPayments);
    _primaryCurrency = snapshot.primaryCurrency;
    _userName = snapshot.userName;
    _geminiApiKey = snapshot.geminiApiKey;
    _darkMode = snapshot.darkMode;
    _isDemoData = snapshot.isDemoData;
  }

  FinanceSnapshot _currentSnapshot() => FinanceSnapshot(
        accounts: _accounts,
        transactions: _transactions,
        budgets: _budgets,
        goals: _goals,
        recurringBills: _recurringBills,
        quincenaPayments: _quincenaPayments,
        primaryCurrency: _primaryCurrency,
        userName: _userName,
        geminiApiKey: _geminiApiKey,
        darkMode: _darkMode,
        isDemoData: _isDemoData,
      );

  Future<void> _persist() async {
    await _repository.save(_currentSnapshot());
  }

  // ---- Computed Financial Metrics ----

  double get netWorthCop =>
      _accounts.fold<double>(0, (sum, a) => sum + a.balanceCop);

  double get totalAssetsCop => _accounts
      .where((a) => a.balanceCop > 0)
      .fold<double>(0, (sum, a) => sum + a.balanceCop);

  double get totalDebtCop => _accounts
      .where((a) => a.balanceCop < 0)
      .fold<double>(0, (sum, a) => sum + a.balanceCop.abs());

  List<FinanceTransaction> get currentMonthTransactions =>
      transactionsForMonth(_selectedMonth);

  List<FinanceTransaction> transactionsForMonth(DateTime month) {
    return _transactions
        .where((t) => t.date.year == month.year && t.date.month == month.month)
        .toList(growable: false);
  }

  double get currentMonthIncomeCop => currentMonthTransactions
      .where((t) => t.type == TransactionType.income)
      .fold<double>(0, (sum, t) => sum + t.amountInCop);

  double get currentMonthExpenseCop => currentMonthTransactions
      .where((t) => t.type == TransactionType.expense)
      .fold<double>(0, (sum, t) => sum + t.amountInCop);

  double get currentMonthNetFlowCop =>
      currentMonthIncomeCop - currentMonthExpenseCop;

  double spentInCategoryForCurrentMonthCop(String categoryId) {
    return currentMonthTransactions
        .where(
          (t) =>
              t.type == TransactionType.expense && t.categoryId == categoryId,
        )
        .fold<double>(0, (sum, t) => sum + t.amountInCop);
  }

  FinancialHealthReport get healthReport => _insightsService.computeHealthReport(
        monthTransactions: currentMonthTransactions,
        budgets: _budgets,
        accounts: _accounts,
        displayCurrency: _primaryCurrency,
      );

  List<CategorySpendSlice> get categoryBreakdown =>
      _insightsService.computeCategoryBreakdown(currentMonthTransactions);

  List<MonthlyCashflowPoint> cashflowSeries({int monthsCount = 6}) =>
      _insightsService.computeCashflowSeries(
        _transactions,
        monthsCount: monthsCount,
      );

  List<MerchantSummary> get topMerchants =>
      _insightsService.computeTopMerchants(currentMonthTransactions);

  List<RecurringBill> get upcomingBills {
    final now = DateTime.now();
    final active = _recurringBills.where((b) => b.isActive).toList()
      ..sort(
        (a, b) => a.daysUntilNextDue(now).compareTo(b.daysUntilNextDue(now)),
      );
    return active;
  }

  double get totalMonthlySubscriptionsCop => _recurringBills
      .where((b) => b.isActive && b.type == TransactionType.expense)
      .fold<double>(0, (s, b) => s + b.amountInCop);

  FinanceAccount? accountById(String id) {
    for (final a in _accounts) {
      if (a.id == id) return a;
    }
    return null;
  }

  // ---- UI Toggles & Preferences ----

  void toggleHideAmounts() {
    _hideAmounts = !_hideAmounts;
    notifyListeners();
  }

  Future<void> toggleDarkMode() async {
    _darkMode = !_darkMode;
    notifyListeners();
    await _persist();
  }

  Future<void> setPrimaryCurrency(CurrencyCode currency) async {
    _primaryCurrency = currency;
    notifyListeners();
    await _persist();
  }

  Future<void> setUserName(String name) async {
    if (name.trim().isEmpty) return;
    _userName = name.trim();
    notifyListeners();
    await _persist();
  }

  Future<void> setGeminiApiKey(String key) async {
    _geminiApiKey = key.trim();
    notifyListeners();
    await _persist();
  }

  void changeSelectedMonth(int deltaMonths) {
    _selectedMonth = DateTime(
      _selectedMonth.year,
      _selectedMonth.month + deltaMonths,
    );
    notifyListeners();
  }

  // ---- Transactions CRUD ----

  Future<void> addTransaction(FinanceTransaction tx) async {
    _transactions = [tx, ..._transactions]
      ..sort((a, b) => b.date.compareTo(a.date));
    _applyBalanceDelta(tx, multiplier: 1);
    notifyListeners();
    await _persist();
  }

  Future<void> updateTransaction(
    FinanceTransaction oldTx,
    FinanceTransaction newTx,
  ) async {
    _applyBalanceDelta(oldTx, multiplier: -1);
    _transactions = _transactions
        .map((t) => t.id == oldTx.id ? newTx : t)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    _applyBalanceDelta(newTx, multiplier: 1);
    notifyListeners();
    await _persist();
  }

  Future<void> deleteTransaction(FinanceTransaction tx) async {
    _transactions = _transactions.where((t) => t.id != tx.id).toList();
    _applyBalanceDelta(tx, multiplier: -1);
    notifyListeners();
    await _persist();
  }

  void _applyBalanceDelta(FinanceTransaction tx, {required int multiplier}) {
    final deltaCop = tx.amountInCop * multiplier;
    _accounts = _accounts.map((acc) {
      if (tx.type == TransactionType.income && acc.id == tx.accountId) {
        return acc.copyWith(balanceCop: acc.balanceCop + deltaCop);
      }
      if (tx.type == TransactionType.expense && acc.id == tx.accountId) {
        return acc.copyWith(balanceCop: acc.balanceCop - deltaCop);
      }
      if (tx.type == TransactionType.transfer) {
        if (acc.id == tx.accountId) {
          return acc.copyWith(balanceCop: acc.balanceCop - deltaCop);
        }
        if (acc.id == tx.toAccountId) {
          return acc.copyWith(balanceCop: acc.balanceCop + deltaCop);
        }
      }
      return acc;
    }).toList();
  }

  /// Checks if a very similar transaction already exists on the same day.
  bool hasPotentialDuplicate(ScannedTransactionCandidate candidate) {
    final cop = candidate.currency.convertTo(candidate.amount, CurrencyCode.cop);
    return _transactions.any((tx) {
      final sameDay = tx.date.year == candidate.date.year &&
          tx.date.month == candidate.date.month &&
          tx.date.day == candidate.date.day;
      final sameAmount = (tx.amountInCop - cop).abs() < 50;
      return sameDay && sameAmount && tx.type == candidate.type;
    });
  }

  // ---- Screenshot AI Scanning ----

  Future<ScreenshotScanResponse> scanScreenshotImage({
    required Uint8List imageBytes,
    required String mimeType,
    required String fileName,
    String? additionalContextText,
  }) {
    return _screenshotAiService.analyzeImage(
      imageBytes: imageBytes,
      mimeType: mimeType,
      fileName: fileName,
      accounts: _accounts,
      apiKey: _geminiApiKey,
      additionalContextText: additionalContextText,
    );
  }

  ScreenshotScanResponse scanReceiptText(String text) {
    return _screenshotAiService.analyzeText(
      text: text,
      accounts: _accounts,
    );
  }

  Future<GeminiConnectionTestResult> testGeminiApiKey(String apiKey) {
    return _screenshotAiService.testApiKey(apiKey);
  }

  /// Finds an existing account matching [bankName] or creates one automatically
  /// with official colors/type from ColombianBankCatalog.
  Future<FinanceAccount> ensureAccountForBank(String bankName) async {
    final trimmed = bankName.trim();
    final lower = trimmed.toLowerCase();
    for (final acc in _accounts) {
      if (acc.institution.toLowerCase() == lower ||
          acc.name.toLowerCase().contains(lower) ||
          lower.contains(acc.institution.toLowerCase())) {
        return acc;
      }
    }

    final preset = ColombianBankCatalog.findByNameOrAlias(trimmed);
    final resolvedName = preset?.name ?? trimmed;
    final newAcc = FinanceAccount(
      id: 'acc_${DateTime.now().microsecondsSinceEpoch}',
      name: resolvedName,
      institution: resolvedName,
      type: preset?.defaultAccountType ?? AccountType.bank,
      balanceCop: 0,
      colorValue: preset?.colorValue ?? 0xFF0EA57A,
    );
    await addAccount(newAcc);
    return newAcc;
  }

  // ---- Accounts, Budgets, Goals, Recurring ----

  Future<void> addAccount(FinanceAccount account) async {
    _accounts = [..._accounts, account];
    notifyListeners();
    await _persist();
  }

  Future<void> updateAccount(FinanceAccount updated) async {
    _accounts =
        _accounts.map((a) => a.id == updated.id ? updated : a).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> deleteAccount(String accountId) async {
    if (_accounts.length <= 1) return;
    _accounts = _accounts.where((a) => a.id != accountId).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> setPrimaryAccount(String accountId) async {
    final idx = _accounts.indexWhere((a) => a.id == accountId);
    if (idx <= 0) return;
    final selected = _accounts[idx];
    _accounts = [selected, ..._accounts.where((a) => a.id != accountId)];
    notifyListeners();
    await _persist();
  }

  /// Wipes all demo data and initializes a clean 100% personal profile
  /// with only the user's real accounts, preserving their Gemini API key and theme.
  Future<void> startFreshWithUserSetup({
    required String userName,
    required CurrencyCode currency,
    required List<FinanceAccount> accounts,
  }) async {
    _userName = userName;
    _primaryCurrency = currency;
    _accounts = List<FinanceAccount>.from(accounts);
    _transactions = [];
    _budgets = [];
    _goals = [];
    _recurringBills = [];
    _quincenaPayments = [];
    _isDemoData = false;
    notifyListeners();
    await _persist();
  }

  /// Imports a previously exported JSON backup while preserving the current Gemini API key.
  Future<bool> importJsonBackup(String rawJson) async {
    final parsed = _repository.parseJson(rawJson);
    if (parsed == null || parsed.accounts.isEmpty) return false;
    final preservedKey = _geminiApiKey;
    _applySnapshot(parsed);
    if (_geminiApiKey.trim().isEmpty && preservedKey.trim().isNotEmpty) {
      _geminiApiKey = preservedKey;
    }
    _isDemoData = false;
    notifyListeners();
    await _persist();
    return true;
  }

  // ---- Quincena Pending Payments Checklist ----

  List<QuincenaPayment> paymentsForQuincena(int quincenaNumber) {
    final list = _quincenaPayments
        .where((p) => p.appliesToQuincena(quincenaNumber))
        .toList()
      ..sort((a, b) => a.dueDay.compareTo(b.dueDay));
    return list;
  }

  Future<void> addQuincenaPayment(QuincenaPayment payment) async {
    _quincenaPayments = [..._quincenaPayments, payment];
    notifyListeners();
    await _persist();
  }

  Future<void> updateQuincenaPayment(QuincenaPayment updated) async {
    _quincenaPayments = _quincenaPayments
        .map((p) => p.id == updated.id ? updated : p)
        .toList();
    notifyListeners();
    await _persist();
  }

  Future<void> deleteQuincenaPayment(String id) async {
    _quincenaPayments = _quincenaPayments.where((p) => p.id != id).toList();
    notifyListeners();
    await _persist();
  }

  /// Marks or unmarks a quincena payment for [cycleKey] (e.g. '2026-12-Q2').
  /// When marking as paid and [recordExpenseTransaction] is true, also creates
  /// an expense transaction deducting from the selected account.
  Future<void> setQuincenaPaymentPaid({
    required QuincenaPayment payment,
    required String cycleKey,
    required bool paid,
    bool recordExpenseTransaction = false,
    String? accountIdOverride,
  }) async {
    final updatedCycles = List<String>.from(payment.paidCycles);
    if (paid) {
      if (!updatedCycles.contains(cycleKey)) {
        updatedCycles.add(cycleKey);
      }
    } else {
      updatedCycles.remove(cycleKey);
    }

    _quincenaPayments = _quincenaPayments
        .map(
          (p) => p.id == payment.id ? p.copyWith(paidCycles: updatedCycles) : p,
        )
        .toList();

    if (paid && recordExpenseTransaction) {
      final accountId = accountIdOverride ??
          (accountById(payment.accountId)?.id ??
              (_accounts.isNotEmpty ? _accounts.first.id : ''));
      await addTransaction(
        FinanceTransaction(
          id: 'tx_qp_${DateTime.now().microsecondsSinceEpoch}',
          title: payment.title,
          amount: payment.amountCop,
          currency: CurrencyCode.cop,
          type: TransactionType.expense,
          categoryId: payment.categoryId,
          accountId: accountId,
          date: DateTime.now(),
          merchant: payment.title,
          isRecurring: true,
          note: 'Pago de quincena ($cycleKey)',
        ),
      );
      return;
    }

    notifyListeners();
    await _persist();
  }

  Future<void> upsertBudget(String categoryId, double limitCop) async {
    final exists = _budgets.any((b) => b.categoryId == categoryId);
    if (exists) {
      _budgets = _budgets
          .map(
            (b) => b.categoryId == categoryId
                ? b.copyWith(monthlyLimitCop: limitCop)
                : b,
          )
          .toList();
    } else {
      _budgets = [
        ..._budgets,
        BudgetLimit(categoryId: categoryId, monthlyLimitCop: limitCop),
      ];
    }
    notifyListeners();
    await _persist();
  }

  Future<void> deleteBudget(String categoryId) async {
    _budgets = _budgets.where((b) => b.categoryId != categoryId).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> addGoal(SavingsGoal goal) async {
    _goals = [..._goals, goal];
    notifyListeners();
    await _persist();
  }

  Future<void> contributeToGoal({
    required String goalId,
    required double amountCop,
    required String sourceAccountId,
  }) async {
    if (amountCop <= 0) return;
    final goal = _goals.firstWhere((g) => g.id == goalId);
    _goals = _goals
        .map(
          (g) => g.id == goalId
              ? g.copyWith(currentCop: g.currentCop + amountCop)
              : g,
        )
        .toList();

    final tx = FinanceTransaction(
      id: 'tx_goal_${DateTime.now().microsecondsSinceEpoch}',
      title: 'Aporte a ${goal.name}',
      amount: amountCop,
      currency: CurrencyCode.cop,
      type: TransactionType.expense,
      categoryId: 'ahorro_aporte',
      accountId: sourceAccountId,
      date: DateTime.now(),
      merchant: 'Meta ${goal.emoji}',
      note: 'Ahorro automático a bolsillo',
    );
    await addTransaction(tx);
  }

  Future<void> addRecurringBill(RecurringBill bill) async {
    _recurringBills = [..._recurringBills, bill];
    notifyListeners();
    await _persist();
  }

  Future<void> registerRecurringBillNow(RecurringBill bill) async {
    final now = DateTime.now();
    final monthKey = '${now.year}-${now.month}';
    _recurringBills = _recurringBills
        .map(
          (b) => b.id == bill.id ? b.copyWith(lastPaidMonthKey: monthKey) : b,
        )
        .toList();
    final tx = FinanceTransaction(
      id: 'tx_rec_${DateTime.now().microsecondsSinceEpoch}',
      title: bill.name,
      amount: bill.amount,
      currency: bill.currency,
      type: bill.type,
      categoryId: bill.categoryId,
      accountId: bill.accountId,
      date: now,
      merchant: bill.name,
      isRecurring: true,
      note: 'Registrado desde pagos recurrentes',
    );
    await addTransaction(tx);
  }

  // ---- Luma Coach AI & Exports ----

  Future<String> askLumaCoach(String question) {
    return _insightsService.askLumaCoach(
      question: question,
      monthTransactions: currentMonthTransactions,
      accounts: _accounts,
      goals: _goals,
      displayCurrency: _primaryCurrency,
      apiKey: _geminiApiKey,
    );
  }

  String exportCsv() => _repository.exportCsv(_transactions, _accounts);

  String exportJson() => _repository.exportJson(_currentSnapshot());

  Future<void> resetDemoData() async {
    final preservedKey = _geminiApiKey;
    final snapshot = await _repository.resetToDemoData();
    _applySnapshot(snapshot);
    if (_geminiApiKey.trim().isEmpty && preservedKey.trim().isNotEmpty) {
      _geminiApiKey = preservedKey;
      await _persist();
    }
    notifyListeners();
  }
}

import 'package:material_ui/material_ui.dart';

enum CurrencyCode {
  cop('COP', r'$', 'Peso Colombiano', 1.0, 0),
  usd('USD', r'US$', 'Dólar Estadounidense', 4150.0, 2),
  eur('EUR', '€', 'Euro', 4500.0, 2),
  mxn('MXN', r'MX$', 'Peso Mexicano', 210.0, 2);

  const CurrencyCode(
    this.code,
    this.symbol,
    this.label,
    this.rateToCop,
    this.decimals,
  );

  final String code;
  final String symbol;
  final String label;
  final double rateToCop;
  final int decimals;

  static CurrencyCode fromCode(String? code) {
    return CurrencyCode.values.firstWhere(
      (c) => c.code.toUpperCase() == (code ?? 'COP').toUpperCase(),
      orElse: () => CurrencyCode.cop,
    );
  }

  /// Converts an amount from this currency to [target].
  double convertTo(double amount, CurrencyCode target) {
    if (this == target) return amount;
    final inCop = amount * rateToCop;
    return inCop / target.rateToCop;
  }
}

enum TransactionType {
  expense('Gasto'),
  income('Ingreso'),
  transfer('Transferencia');

  const TransactionType(this.label);
  final String label;

  static TransactionType fromName(String? value) {
    return TransactionType.values.firstWhere(
      (t) => t.name == value,
      orElse: () => TransactionType.expense,
    );
  }
}

enum AccountType {
  wallet('Billetera digital', Icons.smartphone_rounded),
  bank('Cuenta bancaria', Icons.account_balance_rounded),
  savings('Cuenta de ahorros', Icons.savings_rounded),
  credit('Tarjeta de crédito', Icons.credit_card_rounded),
  cash('Efectivo', Icons.payments_rounded);

  const AccountType(this.label, this.icon);
  final String label;
  final IconData icon;

  static AccountType fromName(String? value) {
    return AccountType.values.firstWhere(
      (t) => t.name == value,
      orElse: () => AccountType.bank,
    );
  }
}

enum BudgetBucket {
  needs('Necesidades (50%)'),
  wants('Gustos (30%)'),
  savings('Ahorro e Inversión (20%)');

  const BudgetBucket(this.label);
  final String label;
}

class CategoryInfo {
  const CategoryInfo({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.isIncome,
    required this.bucket,
  });

  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final bool isIncome;
  final BudgetBucket bucket;
}

class FinanceCategories {
  static const List<CategoryInfo> all = [
    // Gastos
    CategoryInfo(
      id: 'alimentacion',
      name: 'Alimentación',
      icon: Icons.restaurant_rounded,
      color: Color(0xFFF97316),
      isIncome: false,
      bucket: BudgetBucket.needs,
    ),
    CategoryInfo(
      id: 'supermercado',
      name: 'Mercado',
      icon: Icons.shopping_cart_rounded,
      color: Color(0xFF10B981),
      isIncome: false,
      bucket: BudgetBucket.needs,
    ),
    CategoryInfo(
      id: 'transporte',
      name: 'Transporte',
      icon: Icons.directions_car_rounded,
      color: Color(0xFF3B82F6),
      isIncome: false,
      bucket: BudgetBucket.needs,
    ),
    CategoryInfo(
      id: 'vivienda',
      name: 'Vivienda y Arriendo',
      icon: Icons.home_rounded,
      color: Color(0xFF6366F1),
      isIncome: false,
      bucket: BudgetBucket.needs,
    ),
    CategoryInfo(
      id: 'servicios',
      name: 'Servicios Públicos',
      icon: Icons.bolt_rounded,
      color: Color(0xFFEAB308),
      isIncome: false,
      bucket: BudgetBucket.needs,
    ),
    CategoryInfo(
      id: 'salud',
      name: 'Salud y Bienestar',
      icon: Icons.favorite_rounded,
      color: Color(0xFFEF4444),
      isIncome: false,
      bucket: BudgetBucket.needs,
    ),
    CategoryInfo(
      id: 'entretenimiento',
      name: 'Entretenimiento',
      icon: Icons.movie_rounded,
      color: Color(0xFF8B5CF6),
      isIncome: false,
      bucket: BudgetBucket.wants,
    ),
    CategoryInfo(
      id: 'suscripciones',
      name: 'Suscripciones',
      icon: Icons.subscriptions_rounded,
      color: Color(0xFFEC4899),
      isIncome: false,
      bucket: BudgetBucket.wants,
    ),
    CategoryInfo(
      id: 'compras',
      name: 'Compras y Ropa',
      icon: Icons.shopping_bag_rounded,
      color: Color(0xFF14B8A6),
      isIncome: false,
      bucket: BudgetBucket.wants,
    ),
    CategoryInfo(
      id: 'educacion',
      name: 'Educación',
      icon: Icons.school_rounded,
      color: Color(0xFF0EA5E9),
      isIncome: false,
      bucket: BudgetBucket.needs,
    ),
    CategoryInfo(
      id: 'viajes',
      name: 'Viajes',
      icon: Icons.flight_takeoff_rounded,
      color: Color(0xFF06B6D4),
      isIncome: false,
      bucket: BudgetBucket.wants,
    ),
    CategoryInfo(
      id: 'ahorro_aporte',
      name: 'Ahorro / Bolsillo',
      icon: Icons.savings_rounded,
      color: Color(0xFF059669),
      isIncome: false,
      bucket: BudgetBucket.savings,
    ),
    CategoryInfo(
      id: 'otros_gastos',
      name: 'Otros Gastos',
      icon: Icons.category_rounded,
      color: Color(0xFF64748B),
      isIncome: false,
      bucket: BudgetBucket.wants,
    ),
    // Ingresos
    CategoryInfo(
      id: 'salario',
      name: 'Salario / Nómina',
      icon: Icons.work_rounded,
      color: Color(0xFF0EA57A),
      isIncome: true,
      bucket: BudgetBucket.savings,
    ),
    CategoryInfo(
      id: 'freelance',
      name: 'Freelance / Negocio',
      icon: Icons.laptop_mac_rounded,
      color: Color(0xFF2563EB),
      isIncome: true,
      bucket: BudgetBucket.savings,
    ),
    CategoryInfo(
      id: 'transferencia_recibida',
      name: 'Transferencia Recibida',
      icon: Icons.call_received_rounded,
      color: Color(0xFF7C3AED),
      isIncome: true,
      bucket: BudgetBucket.savings,
    ),
    CategoryInfo(
      id: 'inversiones',
      name: 'Rendimientos e Inversión',
      icon: Icons.trending_up_rounded,
      color: Color(0xFF16A34A),
      isIncome: true,
      bucket: BudgetBucket.savings,
    ),
    CategoryInfo(
      id: 'reembolso',
      name: 'Reembolso / Regalo',
      icon: Icons.card_giftcard_rounded,
      color: Color(0xFFF59E0B),
      isIncome: true,
      bucket: BudgetBucket.savings,
    ),
    CategoryInfo(
      id: 'otros_ingresos',
      name: 'Otros Ingresos',
      icon: Icons.attach_money_rounded,
      color: Color(0xFF0D9488),
      isIncome: true,
      bucket: BudgetBucket.savings,
    ),
  ];

  static List<CategoryInfo> get expenseCategories =>
      all.where((c) => !c.isIncome).toList(growable: false);

  static List<CategoryInfo> get incomeCategories =>
      all.where((c) => c.isIncome).toList(growable: false);

  static CategoryInfo byId(String id) {
    return all.firstWhere(
      (c) => c.id == id,
      orElse: () => all.firstWhere((c) => c.id == 'otros_gastos'),
    );
  }
}

class FinanceAccount {
  const FinanceAccount({
    required this.id,
    required this.name,
    required this.institution,
    required this.type,
    required this.balanceCop,
    required this.colorValue,
    this.creditLimitCop,
    this.lastFourDigits,
  });

  final String id;
  final String name;
  final String institution;
  final AccountType type;
  final double balanceCop;
  final int colorValue;
  final double? creditLimitCop;
  final String? lastFourDigits;

  Color get color => Color(colorValue);

  FinanceAccount copyWith({
    String? id,
    String? name,
    String? institution,
    AccountType? type,
    double? balanceCop,
    int? colorValue,
    double? creditLimitCop,
    String? lastFourDigits,
  }) {
    return FinanceAccount(
      id: id ?? this.id,
      name: name ?? this.name,
      institution: institution ?? this.institution,
      type: type ?? this.type,
      balanceCop: balanceCop ?? this.balanceCop,
      colorValue: colorValue ?? this.colorValue,
      creditLimitCop: creditLimitCop ?? this.creditLimitCop,
      lastFourDigits: lastFourDigits ?? this.lastFourDigits,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'institution': institution,
        'type': type.name,
        'balanceCop': balanceCop,
        'colorValue': colorValue,
        'creditLimitCop': creditLimitCop,
        'lastFourDigits': lastFourDigits,
      };

  factory FinanceAccount.fromJson(Map<String, dynamic> json) {
    return FinanceAccount(
      id: json['id'] as String,
      name: json['name'] as String,
      institution: json['institution'] as String? ?? 'Personal',
      type: AccountType.fromName(json['type'] as String?),
      balanceCop: (json['balanceCop'] as num?)?.toDouble() ?? 0,
      colorValue: json['colorValue'] as int? ?? 0xFF0EA57A,
      creditLimitCop: (json['creditLimitCop'] as num?)?.toDouble(),
      lastFourDigits: json['lastFourDigits'] as String?,
    );
  }
}

class FinanceTransaction {
  const FinanceTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.currency,
    required this.type,
    required this.categoryId,
    required this.accountId,
    required this.date,
    this.toAccountId,
    this.merchant,
    this.bankSource,
    this.note,
    this.fromScreenshot = false,
    this.aiConfidence,
    this.aiReason,
    this.isRecurring = false,
  });

  final String id;
  final String title;
  final double amount;
  final CurrencyCode currency;
  final TransactionType type;
  final String categoryId;
  final String accountId;
  final String? toAccountId;
  final DateTime date;
  final String? merchant;
  final String? bankSource;
  final String? note;
  final bool fromScreenshot;
  final double? aiConfidence;
  final String? aiReason;
  final bool isRecurring;

  double get amountInCop => currency.convertTo(amount, CurrencyCode.cop);

  FinanceTransaction copyWith({
    String? id,
    String? title,
    double? amount,
    CurrencyCode? currency,
    TransactionType? type,
    String? categoryId,
    String? accountId,
    String? toAccountId,
    DateTime? date,
    String? merchant,
    String? bankSource,
    String? note,
    bool? fromScreenshot,
    double? aiConfidence,
    String? aiReason,
    bool? isRecurring,
  }) {
    return FinanceTransaction(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      accountId: accountId ?? this.accountId,
      toAccountId: toAccountId ?? this.toAccountId,
      date: date ?? this.date,
      merchant: merchant ?? this.merchant,
      bankSource: bankSource ?? this.bankSource,
      note: note ?? this.note,
      fromScreenshot: fromScreenshot ?? this.fromScreenshot,
      aiConfidence: aiConfidence ?? this.aiConfidence,
      aiReason: aiReason ?? this.aiReason,
      isRecurring: isRecurring ?? this.isRecurring,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'currency': currency.code,
        'type': type.name,
        'categoryId': categoryId,
        'accountId': accountId,
        'toAccountId': toAccountId,
        'date': date.toIso8601String(),
        'merchant': merchant,
        'bankSource': bankSource,
        'note': note,
        'fromScreenshot': fromScreenshot,
        'aiConfidence': aiConfidence,
        'aiReason': aiReason,
        'isRecurring': isRecurring,
      };

  factory FinanceTransaction.fromJson(Map<String, dynamic> json) {
    return FinanceTransaction(
      id: json['id'] as String,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: CurrencyCode.fromCode(json['currency'] as String?),
      type: TransactionType.fromName(json['type'] as String?),
      categoryId: json['categoryId'] as String? ?? 'otros_gastos',
      accountId: json['accountId'] as String? ?? 'acc_nequi',
      toAccountId: json['toAccountId'] as String?,
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      merchant: json['merchant'] as String?,
      bankSource: json['bankSource'] as String?,
      note: json['note'] as String?,
      fromScreenshot: json['fromScreenshot'] as bool? ?? false,
      aiConfidence: (json['aiConfidence'] as num?)?.toDouble(),
      aiReason: json['aiReason'] as String?,
      isRecurring: json['isRecurring'] as bool? ?? false,
    );
  }
}

class BudgetLimit {
  const BudgetLimit({
    required this.categoryId,
    required this.monthlyLimitCop,
  });

  final String categoryId;
  final double monthlyLimitCop;

  BudgetLimit copyWith({
    String? categoryId,
    double? monthlyLimitCop,
  }) {
    return BudgetLimit(
      categoryId: categoryId ?? this.categoryId,
      monthlyLimitCop: monthlyLimitCop ?? this.monthlyLimitCop,
    );
  }

  Map<String, dynamic> toJson() => {
        'categoryId': categoryId,
        'monthlyLimitCop': monthlyLimitCop,
      };

  factory BudgetLimit.fromJson(Map<String, dynamic> json) {
    return BudgetLimit(
      categoryId: json['categoryId'] as String,
      monthlyLimitCop: (json['monthlyLimitCop'] as num).toDouble(),
    );
  }
}

class SavingsGoal {
  const SavingsGoal({
    required this.id,
    required this.name,
    required this.targetCop,
    required this.currentCop,
    required this.targetDate,
    required this.emoji,
    required this.colorValue,
  });

  final String id;
  final String name;
  final double targetCop;
  final double currentCop;
  final DateTime targetDate;
  final String emoji;
  final int colorValue;

  double get progress =>
      targetCop <= 0 ? 0 : (currentCop / targetCop).clamp(0.0, 1.0);
  double get remainingCop => (targetCop - currentCop).clamp(0.0, double.infinity);
  Color get color => Color(colorValue);

  SavingsGoal copyWith({
    String? id,
    String? name,
    double? targetCop,
    double? currentCop,
    DateTime? targetDate,
    String? emoji,
    int? colorValue,
  }) {
    return SavingsGoal(
      id: id ?? this.id,
      name: name ?? this.name,
      targetCop: targetCop ?? this.targetCop,
      currentCop: currentCop ?? this.currentCop,
      targetDate: targetDate ?? this.targetDate,
      emoji: emoji ?? this.emoji,
      colorValue: colorValue ?? this.colorValue,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'targetCop': targetCop,
        'currentCop': currentCop,
        'targetDate': targetDate.toIso8601String(),
        'emoji': emoji,
        'colorValue': colorValue,
      };

  factory SavingsGoal.fromJson(Map<String, dynamic> json) {
    return SavingsGoal(
      id: json['id'] as String,
      name: json['name'] as String,
      targetCop: (json['targetCop'] as num).toDouble(),
      currentCop: (json['currentCop'] as num).toDouble(),
      targetDate: DateTime.tryParse(json['targetDate'] as String? ?? '') ??
          DateTime.now().add(const Duration(days: 180)),
      emoji: json['emoji'] as String? ?? '🎯',
      colorValue: json['colorValue'] as int? ?? 0xFF0EA57A,
    );
  }
}

class RecurringBill {
  const RecurringBill({
    required this.id,
    required this.name,
    required this.amount,
    required this.currency,
    required this.type,
    required this.categoryId,
    required this.accountId,
    required this.dayOfMonth,
    this.isActive = true,
    this.lastPaidMonthKey,
  });

  final String id;
  final String name;
  final double amount;
  final CurrencyCode currency;
  final TransactionType type;
  final String categoryId;
  final String accountId;
  final int dayOfMonth;
  final bool isActive;
  final String? lastPaidMonthKey;

  double get amountInCop => currency.convertTo(amount, CurrencyCode.cop);

  int daysUntilNextDue(DateTime now) {
    final safeDay = dayOfMonth.clamp(1, 28);
    var next = DateTime(now.year, now.month, safeDay);
    final today = DateTime(now.year, now.month, now.day);
    if (next.isBefore(today)) {
      next = DateTime(now.year, now.month + 1, safeDay);
    }
    return next.difference(today).inDays;
  }

  RecurringBill copyWith({
    String? id,
    String? name,
    double? amount,
    CurrencyCode? currency,
    TransactionType? type,
    String? categoryId,
    String? accountId,
    int? dayOfMonth,
    bool? isActive,
    String? lastPaidMonthKey,
  }) {
    return RecurringBill(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      accountId: accountId ?? this.accountId,
      dayOfMonth: dayOfMonth ?? this.dayOfMonth,
      isActive: isActive ?? this.isActive,
      lastPaidMonthKey: lastPaidMonthKey ?? this.lastPaidMonthKey,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'amount': amount,
        'currency': currency.code,
        'type': type.name,
        'categoryId': categoryId,
        'accountId': accountId,
        'dayOfMonth': dayOfMonth,
        'isActive': isActive,
        'lastPaidMonthKey': lastPaidMonthKey,
      };

  factory RecurringBill.fromJson(Map<String, dynamic> json) {
    return RecurringBill(
      id: json['id'] as String,
      name: json['name'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: CurrencyCode.fromCode(json['currency'] as String?),
      type: TransactionType.fromName(json['type'] as String?),
      categoryId: json['categoryId'] as String? ?? 'suscripciones',
      accountId: json['accountId'] as String? ?? 'acc_bancolombia',
      dayOfMonth: json['dayOfMonth'] as int? ?? 1,
      isActive: json['isActive'] as bool? ?? true,
      lastPaidMonthKey: json['lastPaidMonthKey'] as String?,
    );
  }
}

class ScannedTransactionCandidate {
  const ScannedTransactionCandidate({
    required this.title,
    required this.amount,
    required this.currency,
    required this.type,
    required this.categoryId,
    required this.date,
    required this.confidence,
    required this.reason,
    required this.engineLabel,
    this.merchant,
    this.bankSource,
    this.note,
    this.suggestedAccountId,
  });

  final String title;
  final double amount;
  final CurrencyCode currency;
  final TransactionType type;
  final String categoryId;
  final DateTime date;
  final double confidence; // 0.0 to 1.0
  final String reason;
  final String engineLabel;
  final String? merchant;
  final String? bankSource;
  final String? note;
  final String? suggestedAccountId;

  ScannedTransactionCandidate copyWith({
    String? title,
    double? amount,
    CurrencyCode? currency,
    TransactionType? type,
    String? categoryId,
    DateTime? date,
    double? confidence,
    String? reason,
    String? engineLabel,
    String? merchant,
    String? bankSource,
    String? note,
    String? suggestedAccountId,
  }) {
    return ScannedTransactionCandidate(
      title: title ?? this.title,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      confidence: confidence ?? this.confidence,
      reason: reason ?? this.reason,
      engineLabel: engineLabel ?? this.engineLabel,
      merchant: merchant ?? this.merchant,
      bankSource: bankSource ?? this.bankSource,
      note: note ?? this.note,
      suggestedAccountId: suggestedAccountId ?? this.suggestedAccountId,
    );
  }
}

class FinancialHealthReport {
  const FinancialHealthReport({
    required this.score,
    required this.gradeLabel,
    required this.headline,
    required this.savingsRate,
    required this.needsRatio,
    required this.wantsRatio,
    required this.savingsRatio,
    required this.tips,
  });

  final int score; // 0 - 100
  final String gradeLabel;
  final String headline;
  final double savingsRate;
  final double needsRatio;
  final double wantsRatio;
  final double savingsRatio;
  final List<String> tips;
}

enum QuincenaPeriod {
  first('1ra Quincena (1–15)'),
  second('2da Quincena (16–30)'),
  both('Ambas quincenas');

  const QuincenaPeriod(this.label);
  final String label;

  static QuincenaPeriod fromName(String? value) {
    return QuincenaPeriod.values.firstWhere(
      (q) => q.name == value,
      orElse: () => QuincenaPeriod.first,
    );
  }
}

class QuincenaPayment {
  const QuincenaPayment({
    required this.id,
    required this.title,
    required this.amountCop,
    required this.quincena,
    required this.dueDay,
    required this.categoryId,
    required this.accountId,
    this.paidCycles = const [],
    this.note,
  });

  final String id;
  final String title;
  final double amountCop;
  final QuincenaPeriod quincena;
  final int dueDay; // 1-31
  final String categoryId;
  final String accountId;

  /// Cycle keys where this item was paid, e.g. '2026-12-Q1' or '2026-12-Q2'.
  final List<String> paidCycles;
  final String? note;

  static String cycleKey(int year, int month, int quincenaNumber) =>
      '$year-${month.toString().padLeft(2, '0')}-Q$quincenaNumber';

  static int quincenaForDate(DateTime date) => date.day <= 15 ? 1 : 2;

  bool appliesToQuincena(int quincenaNumber) {
    if (quincena == QuincenaPeriod.both) return true;
    return quincenaNumber == 1
        ? quincena == QuincenaPeriod.first
        : quincena == QuincenaPeriod.second;
  }

  bool isPaidForCycle(String cycle) => paidCycles.contains(cycle);

  QuincenaPayment copyWith({
    String? id,
    String? title,
    double? amountCop,
    QuincenaPeriod? quincena,
    int? dueDay,
    String? categoryId,
    String? accountId,
    List<String>? paidCycles,
    String? note,
  }) {
    return QuincenaPayment(
      id: id ?? this.id,
      title: title ?? this.title,
      amountCop: amountCop ?? this.amountCop,
      quincena: quincena ?? this.quincena,
      dueDay: dueDay ?? this.dueDay,
      categoryId: categoryId ?? this.categoryId,
      accountId: accountId ?? this.accountId,
      paidCycles: paidCycles ?? this.paidCycles,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amountCop': amountCop,
        'quincena': quincena.name,
        'dueDay': dueDay,
        'categoryId': categoryId,
        'accountId': accountId,
        'paidCycles': paidCycles,
        'note': note,
      };

  factory QuincenaPayment.fromJson(Map<String, dynamic> json) {
    return QuincenaPayment(
      id: json['id'] as String,
      title: json['title'] as String,
      amountCop: (json['amountCop'] as num?)?.toDouble() ?? 0,
      quincena: QuincenaPeriod.fromName(json['quincena'] as String?),
      dueDay: json['dueDay'] as int? ?? 15,
      categoryId: json['categoryId'] as String? ?? 'servicios',
      accountId: json['accountId'] as String? ?? '',
      paidCycles: (json['paidCycles'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      note: json['note'] as String?,
    );
  }
}

class FinanceSnapshot {
  const FinanceSnapshot({
    required this.accounts,
    required this.transactions,
    required this.budgets,
    required this.goals,
    required this.recurringBills,
    required this.primaryCurrency,
    required this.userName,
    required this.geminiApiKey,
    required this.darkMode,
    this.quincenaPayments = const [],
    this.isDemoData = false,
  });

  final List<FinanceAccount> accounts;
  final List<FinanceTransaction> transactions;
  final List<BudgetLimit> budgets;
  final List<SavingsGoal> goals;
  final List<RecurringBill> recurringBills;
  final List<QuincenaPayment> quincenaPayments;
  final CurrencyCode primaryCurrency;
  final String userName;
  final String geminiApiKey;
  final bool darkMode;
  final bool isDemoData;

  Map<String, dynamic> toJson() => {
        'accounts': accounts.map((a) => a.toJson()).toList(),
        'transactions': transactions.map((t) => t.toJson()).toList(),
        'budgets': budgets.map((b) => b.toJson()).toList(),
        'goals': goals.map((g) => g.toJson()).toList(),
        'recurringBills': recurringBills.map((r) => r.toJson()).toList(),
        'quincenaPayments': quincenaPayments.map((q) => q.toJson()).toList(),
        'primaryCurrency': primaryCurrency.code,
        'userName': userName,
        'geminiApiKey': geminiApiKey,
        'darkMode': darkMode,
        'isDemoData': isDemoData,
      };

  factory FinanceSnapshot.fromJson(Map<String, dynamic> json) {
    return FinanceSnapshot(
      accounts: (json['accounts'] as List<dynamic>? ?? [])
          .map((e) => FinanceAccount.fromJson(e as Map<String, dynamic>))
          .toList(),
      transactions: (json['transactions'] as List<dynamic>? ?? [])
          .map((e) => FinanceTransaction.fromJson(e as Map<String, dynamic>))
          .toList(),
      budgets: (json['budgets'] as List<dynamic>? ?? [])
          .map((e) => BudgetLimit.fromJson(e as Map<String, dynamic>))
          .toList(),
      goals: (json['goals'] as List<dynamic>? ?? [])
          .map((e) => SavingsGoal.fromJson(e as Map<String, dynamic>))
          .toList(),
      recurringBills: (json['recurringBills'] as List<dynamic>? ?? [])
          .map((e) => RecurringBill.fromJson(e as Map<String, dynamic>))
          .toList(),
      quincenaPayments: (json['quincenaPayments'] as List<dynamic>? ?? [])
          .map((e) => QuincenaPayment.fromJson(e as Map<String, dynamic>))
          .toList(),
      primaryCurrency: CurrencyCode.fromCode(json['primaryCurrency'] as String?),
      userName: json['userName'] as String? ?? 'Felipe',
      geminiApiKey: json['geminiApiKey'] as String? ?? '',
      darkMode: json['darkMode'] as bool? ?? false,
      isDemoData: json['isDemoData'] as bool? ?? false,
    );
  }
}

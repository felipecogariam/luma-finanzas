import 'dart:convert';
import 'package:luma_finanzas/domain/models/finance_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _storageKey = 'luma_finanzas_snapshot_v1';

  Future<FinanceSnapshot?> loadSnapshot() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return FinanceSnapshot.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSnapshot(FinanceSnapshot snapshot) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(snapshot.toJson()));
  }

  Future<void> clearSnapshot() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }

  String exportTransactionsToCsv(
    List<FinanceTransaction> transactions,
    List<FinanceAccount> accounts,
  ) {
    final accountMap = {for (final a in accounts) a.id: a.name};
    final buffer = StringBuffer();
    buffer.writeln(
      'Fecha,Tipo,Título,Categoría,Monto,Moneda,Monto_COP,Cuenta,Comercio,Banco_App,Escaneado_IA,Nota',
    );
    for (final tx in transactions) {
      final cat = FinanceCategories.byId(tx.categoryId).name;
      final acc = accountMap[tx.accountId] ?? tx.accountId;
      String escape(String? v) =>
          '"${(v ?? '').replaceAll('"', '""').replaceAll('\n', ' ')}"';
      buffer.writeln(
        [
          tx.date.toIso8601String(),
          tx.type.label,
          escape(tx.title),
          escape(cat),
          tx.amount.toStringAsFixed(tx.currency.decimals),
          tx.currency.code,
          tx.amountInCop.toStringAsFixed(0),
          escape(acc),
          escape(tx.merchant),
          escape(tx.bankSource),
          tx.fromScreenshot ? 'Sí' : 'No',
          escape(tx.note),
        ].join(','),
      );
    }
    return buffer.toString();
  }

  String exportSnapshotToJson(FinanceSnapshot snapshot) {
    final sanitized = FinanceSnapshot(
      accounts: snapshot.accounts,
      transactions: snapshot.transactions,
      budgets: snapshot.budgets,
      goals: snapshot.goals,
      recurringBills: snapshot.recurringBills,
      quincenaPayments: snapshot.quincenaPayments,
      primaryCurrency: snapshot.primaryCurrency,
      userName: snapshot.userName,
      geminiApiKey: '', // Never leak API key in exported backups
      darkMode: snapshot.darkMode,
      isDemoData: snapshot.isDemoData,
    );
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(sanitized.toJson());
  }

  /// Creates a rich, realistic Colombian/Latam starter dataset so the app
  /// shines immediately on first launch.
  FinanceSnapshot buildStarterSnapshot() {
    final now = DateTime.now();
    DateTime daysAgo(int days, [int hour = 12, int minute = 30]) {
      final d = now.subtract(Duration(days: days));
      return DateTime(d.year, d.month, d.day, hour, minute);
    }

    final accounts = [
      const FinanceAccount(
        id: 'acc_bancolombia',
        name: 'Bancolombia Ahorros',
        institution: 'Bancolombia',
        type: AccountType.bank,
        balanceCop: 4850000,
        colorValue: 0xFFFDDA24,
        lastFourDigits: '4821',
      ),
      const FinanceAccount(
        id: 'acc_nequi',
        name: 'Nequi Disponible',
        institution: 'Nequi',
        type: AccountType.wallet,
        balanceCop: 920000,
        colorValue: 0xFFDA0081,
        lastFourDigits: '3104',
      ),
      const FinanceAccount(
        id: 'acc_nu',
        name: 'Nu Cajitas (12% E.A.)',
        institution: 'Nu Colombia',
        type: AccountType.savings,
        balanceCop: 7300000,
        colorValue: 0xFF820AD1,
        lastFourDigits: '9012',
      ),
      const FinanceAccount(
        id: 'acc_daviplata',
        name: 'Daviplata',
        institution: 'Daviplata',
        type: AccountType.wallet,
        balanceCop: 345000,
        colorValue: 0xFFE11D48,
        lastFourDigits: '7741',
      ),
      const FinanceAccount(
        id: 'acc_credit',
        name: 'Tarjeta Nu Crédito',
        institution: 'Nu Colombia',
        type: AccountType.credit,
        balanceCop: -680000,
        creditLimitCop: 6000000,
        colorValue: 0xFF4F46E5,
        lastFourDigits: '5519',
      ),
      const FinanceAccount(
        id: 'acc_cash',
        name: 'Efectivo Billetera',
        institution: 'Efectivo',
        type: AccountType.cash,
        balanceCop: 185000,
        colorValue: 0xFF0EA57A,
      ),
    ];

    final transactions = [
      FinanceTransaction(
        id: 'tx_1',
        title: 'Nómina Mensual Tech Studio',
        amount: 6200000,
        currency: CurrencyCode.cop,
        type: TransactionType.income,
        categoryId: 'salario',
        accountId: 'acc_bancolombia',
        date: daysAgo(12, 8, 15),
        merchant: 'Tech Studio SAS',
        bankSource: 'Bancolombia',
        note: 'Pago nómina quincena/mes',
        isRecurring: true,
      ),
      FinanceTransaction(
        id: 'tx_2',
        title: 'Proyecto Diseño Freelance',
        amount: 320,
        currency: CurrencyCode.usd,
        type: TransactionType.income,
        categoryId: 'freelance',
        accountId: 'acc_bancolombia',
        date: daysAgo(5, 16, 40),
        merchant: 'Cliente Internacional',
        bankSource: 'Bancolombia',
        note: 'Pago cliente en USD',
        fromScreenshot: true,
        aiConfidence: 0.96,
        aiReason: 'Detectado "Abono internacional recibido" → Ingreso en USD',
      ),
      FinanceTransaction(
        id: 'tx_3',
        title: 'Arriendo Apartamento',
        amount: 1850000,
        currency: CurrencyCode.cop,
        type: TransactionType.expense,
        categoryId: 'vivienda',
        accountId: 'acc_bancolombia',
        date: daysAgo(10, 9, 0),
        merchant: 'Inmobiliaria Central',
        bankSource: 'PSE / Bancolombia',
        note: 'Canon mensual',
        isRecurring: true,
      ),
      FinanceTransaction(
        id: 'tx_4',
        title: 'Mercado Semanal Éxito',
        amount: 342500,
        currency: CurrencyCode.cop,
        type: TransactionType.expense,
        categoryId: 'supermercado',
        accountId: 'acc_credit',
        date: daysAgo(2, 18, 22),
        merchant: 'Almacenes Éxito',
        bankSource: 'Nu Crédito',
        fromScreenshot: true,
        aiConfidence: 0.94,
        aiReason: 'Comprobante de compra aprobada en Almacenes Éxito → Gasto',
      ),
      FinanceTransaction(
        id: 'tx_5',
        title: 'Almuerzo Crepes & Waffles',
        amount: 68500,
        currency: CurrencyCode.cop,
        type: TransactionType.expense,
        categoryId: 'alimentacion',
        accountId: 'acc_nequi',
        date: daysAgo(0, 13, 15),
        merchant: 'Crepes & Waffles',
        bankSource: 'Nequi QR',
        fromScreenshot: true,
        aiConfidence: 0.97,
        aiReason: 'Captura de Nequi "Pagaste con QR" → Gasto en Alimentación',
      ),
      FinanceTransaction(
        id: 'tx_6',
        title: 'Uber al Aeropuerto',
        amount: 46000,
        currency: CurrencyCode.cop,
        type: TransactionType.expense,
        categoryId: 'transporte',
        accountId: 'acc_credit',
        date: daysAgo(1, 7, 45),
        merchant: 'Uber Colombia',
        bankSource: 'Nu Crédito',
      ),
      FinanceTransaction(
        id: 'tx_7',
        title: 'Café Juan Valdez',
        amount: 19500,
        currency: CurrencyCode.cop,
        type: TransactionType.expense,
        categoryId: 'alimentacion',
        accountId: 'acc_nequi',
        date: daysAgo(1, 15, 10),
        merchant: 'Juan Valdez',
        bankSource: 'Nequi',
      ),
      FinanceTransaction(
        id: 'tx_8',
        title: 'Reembolso Cena con Amigos',
        amount: 115000,
        currency: CurrencyCode.cop,
        type: TransactionType.income,
        categoryId: 'transferencia_recibida',
        accountId: 'acc_nequi',
        date: daysAgo(2, 21, 5),
        merchant: 'Laura Gómez',
        bankSource: 'Nequi',
        fromScreenshot: true,
        aiConfidence: 0.98,
        aiReason: 'Detectado "¡Recibiste plata!" en Nequi → Ingreso',
      ),
      FinanceTransaction(
        id: 'tx_9',
        title: 'Factura Energía e Internet',
        amount: 248000,
        currency: CurrencyCode.cop,
        type: TransactionType.expense,
        categoryId: 'servicios',
        accountId: 'acc_bancolombia',
        date: daysAgo(6, 11, 20),
        merchant: 'Enel / ETB Fibra',
        bankSource: 'PSE',
        isRecurring: true,
      ),
      FinanceTransaction(
        id: 'tx_10',
        title: 'Netflix Estándar',
        amount: 38900,
        currency: CurrencyCode.cop,
        type: TransactionType.expense,
        categoryId: 'suscripciones',
        accountId: 'acc_credit',
        date: daysAgo(4, 6, 0),
        merchant: 'Netflix',
        bankSource: 'Nu Crédito',
        isRecurring: true,
      ),
      FinanceTransaction(
        id: 'tx_11',
        title: 'Spotify Duo',
        amount: 22900,
        currency: CurrencyCode.cop,
        type: TransactionType.expense,
        categoryId: 'suscripciones',
        accountId: 'acc_credit',
        date: daysAgo(7, 6, 0),
        merchant: 'Spotify',
        bankSource: 'Nu Crédito',
        isRecurring: true,
      ),
      FinanceTransaction(
        id: 'tx_12',
        title: 'Farmatodo Vitaminas',
        amount: 94000,
        currency: CurrencyCode.cop,
        type: TransactionType.expense,
        categoryId: 'salud',
        accountId: 'acc_daviplata',
        date: daysAgo(3, 17, 30),
        merchant: 'Farmatodo',
        bankSource: 'Daviplata',
      ),
      FinanceTransaction(
        id: 'tx_13',
        title: 'Cine Colombia + Combos',
        amount: 86000,
        currency: CurrencyCode.cop,
        type: TransactionType.expense,
        categoryId: 'entretenimiento',
        accountId: 'acc_nequi',
        date: daysAgo(4, 20, 0),
        merchant: 'Cine Colombia',
        bankSource: 'Nequi',
      ),
      FinanceTransaction(
        id: 'tx_14',
        title: 'Rendimientos Cajita Nu',
        amount: 74500,
        currency: CurrencyCode.cop,
        type: TransactionType.income,
        categoryId: 'inversiones',
        accountId: 'acc_nu',
        date: daysAgo(3, 8, 0),
        merchant: 'Nu Colombia',
        bankSource: 'Nu',
      ),
      FinanceTransaction(
        id: 'tx_15',
        title: 'Compras Tiendas D1',
        amount: 127000,
        currency: CurrencyCode.cop,
        type: TransactionType.expense,
        categoryId: 'supermercado',
        accountId: 'acc_nequi',
        date: daysAgo(8, 19, 15),
        merchant: 'Tiendas D1',
        bankSource: 'Nequi',
      ),
      FinanceTransaction(
        id: 'tx_16',
        title: 'Rappi Domicilio Cena',
        amount: 54000,
        currency: CurrencyCode.cop,
        type: TransactionType.expense,
        categoryId: 'alimentacion',
        accountId: 'acc_credit',
        date: daysAgo(5, 20, 45),
        merchant: 'Rappi',
        bankSource: 'Nu Crédito',
      ),
      // Historical transactions from previous 2 months for rich charts
      FinanceTransaction(
        id: 'tx_prev1',
        title: 'Nómina Mes Anterior',
        amount: 6200000,
        currency: CurrencyCode.cop,
        type: TransactionType.income,
        categoryId: 'salario',
        accountId: 'acc_bancolombia',
        date: daysAgo(36, 8, 0),
        merchant: 'Tech Studio SAS',
        bankSource: 'Bancolombia',
      ),
      FinanceTransaction(
        id: 'tx_prev2',
        title: 'Arriendo + Servicios Mes Anterior',
        amount: 2120000,
        currency: CurrencyCode.cop,
        type: TransactionType.expense,
        categoryId: 'vivienda',
        accountId: 'acc_bancolombia',
        date: daysAgo(35, 10, 0),
        merchant: 'Inmobiliaria Central',
        bankSource: 'Bancolombia',
      ),
      FinanceTransaction(
        id: 'tx_prev3',
        title: 'Mercado y Comidas Mes Anterior',
        amount: 1380000,
        currency: CurrencyCode.cop,
        type: TransactionType.expense,
        categoryId: 'supermercado',
        accountId: 'acc_credit',
        date: daysAgo(33, 17, 0),
        merchant: 'Almacenes Éxito',
        bankSource: 'Nu Crédito',
      ),
      FinanceTransaction(
        id: 'tx_prev4',
        title: 'Viaje Fin de Semana Medellín',
        amount: 950000,
        currency: CurrencyCode.cop,
        type: TransactionType.expense,
        categoryId: 'viajes',
        accountId: 'acc_credit',
        date: daysAgo(39, 14, 0),
        merchant: 'Avianca / Airbnb',
        bankSource: 'Nu Crédito',
      ),
      FinanceTransaction(
        id: 'tx_prev5',
        title: 'Nómina Hace 2 Meses',
        amount: 5900000,
        currency: CurrencyCode.cop,
        type: TransactionType.income,
        categoryId: 'salario',
        accountId: 'acc_bancolombia',
        date: daysAgo(66, 8, 0),
        merchant: 'Tech Studio SAS',
        bankSource: 'Bancolombia',
      ),
      FinanceTransaction(
        id: 'tx_prev6',
        title: 'Gastos Fijos Hace 2 Meses',
        amount: 3450000,
        currency: CurrencyCode.cop,
        type: TransactionType.expense,
        categoryId: 'vivienda',
        accountId: 'acc_bancolombia',
        date: daysAgo(64, 11, 0),
        merchant: 'Varios',
        bankSource: 'Bancolombia',
      ),
    ];

    final budgets = [
      const BudgetLimit(categoryId: 'alimentacion', monthlyLimitCop: 500000),
      const BudgetLimit(categoryId: 'supermercado', monthlyLimitCop: 650000),
      const BudgetLimit(categoryId: 'transporte', monthlyLimitCop: 300000),
      const BudgetLimit(categoryId: 'entretenimiento', monthlyLimitCop: 250000),
      const BudgetLimit(categoryId: 'suscripciones', monthlyLimitCop: 120000),
      const BudgetLimit(categoryId: 'servicios', monthlyLimitCop: 320000),
      const BudgetLimit(categoryId: 'salud', monthlyLimitCop: 200000),
    ];

    final goals = [
      SavingsGoal(
        id: 'goal_emergency',
        name: 'Fondo de Emergencia',
        targetCop: 15000000,
        currentCop: 9800000,
        targetDate: now.add(const Duration(days: 160)),
        emoji: '🛡️',
        colorValue: 0xFF0EA57A,
      ),
      SavingsGoal(
        id: 'goal_trip',
        name: 'Viaje a Cartagena',
        targetCop: 4200000,
        currentCop: 2650000,
        targetDate: now.add(const Duration(days: 95)),
        emoji: '🏝️',
        colorValue: 0xFF0EA5E9,
      ),
      SavingsGoal(
        id: 'goal_laptop',
        name: 'MacBook Pro M4',
        targetCop: 8500000,
        currentCop: 3400000,
        targetDate: now.add(const Duration(days: 220)),
        emoji: '💻',
        colorValue: 0xFF7C3AED,
      ),
    ];

    final recurringBills = [
      const RecurringBill(
        id: 'rec_rent',
        name: 'Arriendo Apartamento',
        amount: 1850000,
        currency: CurrencyCode.cop,
        type: TransactionType.expense,
        categoryId: 'vivienda',
        accountId: 'acc_bancolombia',
        dayOfMonth: 5,
      ),
      const RecurringBill(
        id: 'rec_netflix',
        name: 'Netflix Estándar',
        amount: 38900,
        currency: CurrencyCode.cop,
        type: TransactionType.expense,
        categoryId: 'suscripciones',
        accountId: 'acc_credit',
        dayOfMonth: 18,
      ),
      const RecurringBill(
        id: 'rec_spotify',
        name: 'Spotify Duo',
        amount: 22900,
        currency: CurrencyCode.cop,
        type: TransactionType.expense,
        categoryId: 'suscripciones',
        accountId: 'acc_credit',
        dayOfMonth: 22,
      ),
      const RecurringBill(
        id: 'rec_gym',
        name: 'Smart Fit Plan Black',
        amount: 109900,
        currency: CurrencyCode.cop,
        type: TransactionType.expense,
        categoryId: 'salud',
        accountId: 'acc_credit',
        dayOfMonth: 1,
      ),
      const RecurringBill(
        id: 'rec_internet',
        name: 'Fibra Óptica Hogar',
        amount: 119000,
        currency: CurrencyCode.cop,
        type: TransactionType.expense,
        categoryId: 'servicios',
        accountId: 'acc_bancolombia',
        dayOfMonth: 12,
      ),
      const RecurringBill(
        id: 'rec_salary',
        name: 'Nómina Mensual',
        amount: 6200000,
        currency: CurrencyCode.cop,
        type: TransactionType.income,
        categoryId: 'salario',
        accountId: 'acc_bancolombia',
        dayOfMonth: 30,
      ),
    ];

    final currentQ1 = QuincenaPayment.cycleKey(now.year, now.month, 1);
    final quincenaPayments = [
      QuincenaPayment(
        id: 'qp_rent',
        title: 'Arriendo Apartamento',
        amountCop: 1850000,
        quincena: QuincenaPeriod.first,
        dueDay: 5,
        categoryId: 'vivienda',
        accountId: 'acc_bancolombia',
        paidCycles: [currentQ1],
      ),
      const QuincenaPayment(
        id: 'qp_internet',
        title: 'Internet Fibra Óptica',
        amountCop: 119000,
        quincena: QuincenaPeriod.first,
        dueDay: 12,
        categoryId: 'servicios',
        accountId: 'acc_bancolombia',
      ),
      const QuincenaPayment(
        id: 'qp_energy',
        title: 'Energía y Agua',
        amountCop: 248000,
        quincena: QuincenaPeriod.second,
        dueDay: 20,
        categoryId: 'servicios',
        accountId: 'acc_bancolombia',
      ),
      const QuincenaPayment(
        id: 'qp_phone',
        title: 'Plan Celular Postpago',
        amountCop: 65000,
        quincena: QuincenaPeriod.second,
        dueDay: 25,
        categoryId: 'servicios',
        accountId: 'acc_nequi',
      ),
      const QuincenaPayment(
        id: 'qp_market',
        title: 'Mercado Quincenal',
        amountCop: 320000,
        quincena: QuincenaPeriod.both,
        dueDay: 15,
        categoryId: 'supermercado',
        accountId: 'acc_nequi',
      ),
    ];

    return FinanceSnapshot(
      accounts: accounts,
      transactions: transactions,
      budgets: budgets,
      goals: goals,
      recurringBills: recurringBills,
      quincenaPayments: quincenaPayments,
      primaryCurrency: CurrencyCode.cop,
      userName: 'Felipe',
      geminiApiKey: const String.fromEnvironment('GEMINI_API_KEY'),
      darkMode: false,
      isDemoData: true,
    );
  }

  FinanceSnapshot? parseSnapshotFromJson(String rawJson) {
    try {
      final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
      return FinanceSnapshot.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }
}

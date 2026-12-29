import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:luma_finanzas/domain/models/finance_models.dart';
import 'package:luma_finanzas/ui/core/formatters.dart';

class MonthlyCashflowPoint {
  const MonthlyCashflowPoint({
    required this.year,
    required this.month,
    required this.incomeCop,
    required this.expenseCop,
  });

  final int year;
  final int month;
  final double incomeCop;
  final double expenseCop;
}

class CategorySpendSlice {
  const CategorySpendSlice({
    required this.category,
    required this.amountCop,
    required this.percentage,
  });

  final CategoryInfo category;
  final double amountCop;
  final double percentage;
}

class MerchantSummary {
  const MerchantSummary({
    required this.name,
    required this.totalCop,
    required this.count,
  });

  final String name;
  final double totalCop;
  final int count;
}

class FinancialInsightsService {
  FinancialHealthReport computeHealthReport({
    required List<FinanceTransaction> monthTransactions,
    required List<BudgetLimit> budgets,
    required List<FinanceAccount> accounts,
    required CurrencyCode displayCurrency,
  }) {
    double income = 0;
    double expense = 0;
    double needs = 0;
    double wants = 0;

    final spendByCat = <String, double>{};
    for (final tx in monthTransactions) {
      if (tx.type == TransactionType.income) {
        income += tx.amountInCop;
      } else if (tx.type == TransactionType.expense) {
        final cop = tx.amountInCop;
        expense += cop;
        spendByCat[tx.categoryId] = (spendByCat[tx.categoryId] ?? 0) + cop;
        final cat = FinanceCategories.byId(tx.categoryId);
        if (cat.bucket == BudgetBucket.needs) {
          needs += cop;
        } else if (cat.bucket == BudgetBucket.wants) {
          wants += cop;
        }
      }
    }

    final savingsRate =
        income > 0 ? ((income - expense) / income).clamp(-1.0, 1.0) : 0.0;
    final needsRatio = income > 0 ? (needs / income).clamp(0.0, 1.5) : 0.0;
    final wantsRatio = income > 0 ? (wants / income).clamp(0.0, 1.5) : 0.0;
    final savingsRatio =
        income > 0 ? ((income - expense) / income).clamp(0.0, 1.0) : 0.0;

    // Score calculation (0 - 100)
    int score = 50;
    if (savingsRate >= 0.30) {
      score += 30;
    } else if (savingsRate >= 0.20) {
      score += 22;
    } else if (savingsRate >= 0.10) {
      score += 12;
    } else if (savingsRate < 0) {
      score -= 20;
    }

    // Budget adherence bonus
    int overBudgetCount = 0;
    for (final b in budgets) {
      final spent = spendByCat[b.categoryId] ?? 0;
      if (b.monthlyLimitCop > 0 && spent > b.monthlyLimitCop) {
        overBudgetCount++;
      }
    }
    if (overBudgetCount == 0 && budgets.isNotEmpty) {
      score += 15;
    } else {
      score -= overBudgetCount * 7;
    }

    // Liquid reserve bonus
    final totalLiquid = accounts
        .where((a) => a.type != AccountType.credit)
        .fold<double>(0, (s, a) => s + a.balanceCop);
    if (totalLiquid > expense * 2 && expense > 0) {
      score += 5;
    }
    score = score.clamp(15, 99);

    final String gradeLabel;
    final String headline;
    if (score >= 85) {
      gradeLabel = 'Excelente';
      headline = '¡Vas increíble! Tus finanzas están súper saludables este mes.';
    } else if (score >= 70) {
      gradeLabel = 'Muy bien';
      headline = 'Buen ritmo de ahorro y control de tus gastos principales.';
    } else if (score >= 55) {
      gradeLabel = 'En equilibrio';
      headline = 'Vas bien, pero ajustar 1 o 2 categorías impulsará tu ahorro.';
    } else {
      gradeLabel = 'Atención';
      headline = 'Tus gastos están altos frente a tus ingresos este mes.';
    }

    final tips = <String>[];
    if (income > 0) {
      final pct = (savingsRate * 100).round();
      tips.add(
        pct >= 20
            ? 'Estás ahorrando el $pct% de tus ingresos (meta ideal: ≥20%).'
            : 'Tu tasa de ahorro actual es del $pct%. Intenta apartar el 20% al recibir ingresos.',
      );
    }

    // Top expense category tip
    if (spendByCat.isNotEmpty) {
      final topEntry = spendByCat.entries.reduce(
        (a, b) => a.value >= b.value ? a : b,
      );
      final topCat = FinanceCategories.byId(topEntry.key);
      tips.add(
        'Tu categoría más alta este mes es ${topCat.name} (${FinanceFormatters.formatFromCop(topEntry.value, displayCurrency)}).',
      );
    }

    // Subscriptions ratio tip
    final subSpend = spendByCat['suscripciones'] ?? 0;
    if (subSpend > 0) {
      tips.add(
        'Tus suscripciones suman ${FinanceFormatters.formatFromCop(subSpend, displayCurrency)} este mes.',
      );
    }

    if (overBudgetCount > 0) {
      tips.add(
        'Superaste el límite en $overBudgetCount presupuesto${overBudgetCount == 1 ? '' : 's'}. Revisa la pestaña Plan.',
      );
    }

    return FinancialHealthReport(
      score: score,
      gradeLabel: gradeLabel,
      headline: headline,
      savingsRate: savingsRate,
      needsRatio: needsRatio,
      wantsRatio: wantsRatio,
      savingsRatio: savingsRatio,
      tips: tips,
    );
  }

  List<CategorySpendSlice> computeCategoryBreakdown(
    List<FinanceTransaction> transactions,
  ) {
    final totals = <String, double>{};
    double grandTotal = 0;
    for (final tx in transactions) {
      if (tx.type != TransactionType.expense) continue;
      final cop = tx.amountInCop;
      totals[tx.categoryId] = (totals[tx.categoryId] ?? 0) + cop;
      grandTotal += cop;
    }
    if (grandTotal <= 0) return const [];

    final slices = totals.entries.map((entry) {
      return CategorySpendSlice(
        category: FinanceCategories.byId(entry.key),
        amountCop: entry.value,
        percentage: (entry.value / grandTotal) * 100,
      );
    }).toList()
      ..sort((a, b) => b.amountCop.compareTo(a.amountCop));

    return slices;
  }

  List<MonthlyCashflowPoint> computeCashflowSeries(
    List<FinanceTransaction> allTransactions, {
    int monthsCount = 6,
  }) {
    final now = DateTime.now();
    final points = <MonthlyCashflowPoint>[];
    for (int i = monthsCount - 1; i >= 0; i--) {
      final ref = DateTime(now.year, now.month - i, 1);
      double inc = 0;
      double exp = 0;
      for (final tx in allTransactions) {
        if (tx.date.year == ref.year && tx.date.month == ref.month) {
          if (tx.type == TransactionType.income) inc += tx.amountInCop;
          if (tx.type == TransactionType.expense) exp += tx.amountInCop;
        }
      }
      points.add(
        MonthlyCashflowPoint(
          year: ref.year,
          month: ref.month,
          incomeCop: inc,
          expenseCop: exp,
        ),
      );
    }
    return points;
  }

  List<MerchantSummary> computeTopMerchants(
    List<FinanceTransaction> transactions,
  ) {
    final totals = <String, double>{};
    final counts = <String, int>{};
    for (final tx in transactions) {
      if (tx.type != TransactionType.expense) continue;
      final key = (tx.merchant?.trim().isNotEmpty == true)
          ? tx.merchant!.trim()
          : tx.title;
      totals[key] = (totals[key] ?? 0) + tx.amountInCop;
      counts[key] = (counts[key] ?? 0) + 1;
    }
    final list = totals.entries
        .map(
          (e) => MerchantSummary(
            name: e.key,
            totalCop: e.value,
            count: counts[e.key] ?? 1,
          ),
        )
        .toList()
      ..sort((a, b) => b.totalCop.compareTo(a.totalCop));
    return list.take(5).toList();
  }

  /// Answers a natural-language question about the user's finances.
  /// Uses Gemini (`gemini-helium`) when an API key is configured, otherwise
  /// computes a crisp, personalized local analytical answer.
  Future<String> askLumaCoach({
    required String question,
    required List<FinanceTransaction> monthTransactions,
    required List<FinanceAccount> accounts,
    required List<SavingsGoal> goals,
    required CurrencyCode displayCurrency,
    String? apiKey,
  }) async {
    final income = monthTransactions
        .where((t) => t.type == TransactionType.income)
        .fold<double>(0, (s, t) => s + t.amountInCop);
    final expense = monthTransactions
        .where((t) => t.type == TransactionType.expense)
        .fold<double>(0, (s, t) => s + t.amountInCop);
    final netWorth = accounts.fold<double>(0, (s, a) => s + a.balanceCop);
    final slices = computeCategoryBreakdown(monthTransactions);
    final topCat = slices.isNotEmpty ? slices.first : null;

    final trimmedKey = (apiKey ?? '').trim();
    if (trimmedKey.isNotEmpty) {
      try {
        final contextSummary = '''
Resumen financiero actual del usuario (moneda principal: ${displayCurrency.code}):
- Patrimonio neto: ${FinanceFormatters.formatFromCop(netWorth, displayCurrency)}
- Ingresos del mes: ${FinanceFormatters.formatFromCop(income, displayCurrency)}
- Gastos del mes: ${FinanceFormatters.formatFromCop(expense, displayCurrency)}
- Ahorro neto del mes: ${FinanceFormatters.formatFromCop(income - expense, displayCurrency)}
- Top categorías de gasto: ${slices.take(4).map((s) => '${s.category.name}: ${FinanceFormatters.formatFromCop(s.amountCop, displayCurrency)} (${s.percentage.toStringAsFixed(0)}%)').join(', ')}
- Metas activas: ${goals.map((g) => '${g.name} (${(g.progress * 100).round()}%)').join(', ')}

Pregunta del usuario: "$question"
Responde en español, con tono súper amigable, claro, práctico y en máximo 3 párrafos cortos.
''';
        final response = await http
            .post(
              Uri.parse('https://generativelanguage.googleapis.com/v1/interactions'),
              headers: {
                'Content-Type': 'application/json',
                'x-goog-api-key': trimmedKey,
              },
              body: jsonEncode({
                'model': 'gemini-helium',
                'store': false,
                'input': contextSummary,
              }),
            )
            .timeout(const Duration(seconds: 18));
        if (response.statusCode >= 200 && response.statusCode < 300) {
          final decoded = jsonDecode(response.body) as Map<String, dynamic>;
          final steps = decoded['steps'] as List<dynamic>? ?? const [];
          for (final step in steps.reversed) {
            if (step is Map<String, dynamic> &&
                step['type'] == 'model_output') {
              final content = step['content'] as List<dynamic>? ?? const [];
              final text = content
                  .whereType<Map<String, dynamic>>()
                  .where((c) => c['type'] == 'text')
                  .map((c) => c['text'] ?? '')
                  .join();
              if (text.trim().isNotEmpty) return text.trim();
            }
          }
        }
      } catch (_) {
        // Fall through to local analytical response
      }
    }

    final q = question.toLowerCase();
    if (q.contains('ahorr') || q.contains('meta') || q.contains('bolsillo')) {
      final freeCash = (income - expense).clamp(0.0, double.infinity);
      final suggested = freeCash * 0.35;
      return 'Este mes tienes un excedente de ${FinanceFormatters.formatFromCop(freeCash, displayCurrency)}. '
          'Te sugiero mover ${FinanceFormatters.formatFromCop(suggested, displayCurrency)} a tus metas de ahorro '
          '${goals.isNotEmpty ? '(especialmente "${goals.first.name}", que ya va al ${(goals.first.progress * 100).round()}%)' : ''}.';
    }
    if (q.contains('gast') || q.contains('reducir') || q.contains('recort')) {
      if (topCat == null) {
        return 'Todavía no tienes gastos registrados este mes. ¡Excelente punto de partida!';
      }
      final save15 = topCat.amountCop * 0.15;
      return 'Tu mayor gasto este mes está en ${topCat.category.name} con ${FinanceFormatters.formatFromCop(topCat.amountCop, displayCurrency)} (${topCat.percentage.toStringAsFixed(0)}% del total). '
          'Si reduces un 15% esta categoría, liberarías ${FinanceFormatters.formatFromCop(save15, displayCurrency)} extra al mes.';
    }

    final rate = income > 0 ? (((income - expense) / income) * 100).round() : 0;
    return 'Resumen rápido de tu mes: llevas ${FinanceFormatters.formatFromCop(income, displayCurrency)} en ingresos y '
        '${FinanceFormatters.formatFromCop(expense, displayCurrency)} en gastos (tasa de ahorro del $rate%). '
        '${topCat != null ? 'Tu categoría principal es ${topCat.category.name}. ' : ''}'
        'Tu patrimonio neto actual suma ${FinanceFormatters.formatFromCop(netWorth, displayCurrency)}.';
  }
}

import 'package:luma_finanzas/domain/models/finance_models.dart';
import 'package:luma_finanzas/ui/core/app_theme.dart';
import 'package:luma_finanzas/ui/core/formatters.dart';
import 'package:luma_finanzas/ui/core/widgets/common_widgets.dart';
import 'package:luma_finanzas/ui/features/app_shell/view_models/finance_view_model.dart';
import 'package:luma_finanzas/ui/features/planning/views/quincena_payments_section.dart';
import 'package:material_ui/material_ui.dart';

enum _PlanningTab { quincenas, budgets, goals, recurring }

class PlanningView extends StatefulWidget {
  const PlanningView({super.key, required this.viewModel});

  final FinanceViewModel viewModel;

  @override
  State<PlanningView> createState() => _PlanningViewState();
}

class _PlanningViewState extends State<PlanningView> {
  _PlanningTab _tab = _PlanningTab.quincenas;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vm = widget.viewModel;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
      children: [
        Text(
          'Planificación Financiera',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Pagos por quincena, presupuestos, bolsillos de ahorro y suscripciones.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                avatar: const Icon(Icons.checklist_rounded, size: 17),
                label: const Text('Quincenas'),
                selected: _tab == _PlanningTab.quincenas,
                onSelected: (_) => setState(() => _tab = _PlanningTab.quincenas),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                avatar: const Icon(Icons.pie_chart_outline_rounded, size: 17),
                label: const Text('Presupuestos'),
                selected: _tab == _PlanningTab.budgets,
                onSelected: (_) => setState(() => _tab = _PlanningTab.budgets),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                avatar: const Icon(Icons.savings_outlined, size: 17),
                label: const Text('Metas'),
                selected: _tab == _PlanningTab.goals,
                onSelected: (_) => setState(() => _tab = _PlanningTab.goals),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                avatar: const Icon(Icons.repeat_rounded, size: 17),
                label: const Text('Fijos'),
                selected: _tab == _PlanningTab.recurring,
                onSelected: (_) => setState(() => _tab = _PlanningTab.recurring),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (_tab == _PlanningTab.quincenas)
          QuincenaPaymentsSection(viewModel: vm),
        if (_tab == _PlanningTab.budgets) _buildBudgetsTab(context, vm),
        if (_tab == _PlanningTab.goals) _buildGoalsTab(context, vm),
        if (_tab == _PlanningTab.recurring) _buildRecurringTab(context, vm),
      ],
    );
  }

  Widget _buildBudgetsTab(BuildContext context, FinanceViewModel vm) {
    final theme = Theme.of(context);
    final health = vm.healthReport;
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final remainingDays = (daysInMonth - now.day + 1).clamp(1, 31);

    final totalBudgetCop =
        vm.budgets.fold<double>(0, (s, b) => s + b.monthlyLimitCop);
    final totalBudgetSpentCop = vm.budgets.fold<double>(
      0,
      (s, b) => s + vm.spentInCategoryForCurrentMonthCop(b.categoryId),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 50/30/20 Rule Visualizer Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Regla 50 / 30 / 20 este mes',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                _RuleRatioRow(
                  label: 'Necesidades (Meta 50%)',
                  ratio: health.needsRatio,
                  color: const Color(0xFF3B82F6),
                ),
                const SizedBox(height: 8),
                _RuleRatioRow(
                  label: 'Gustos y estilo de vida (Meta 30%)',
                  ratio: health.wantsRatio,
                  color: LumaColors.violetAi,
                ),
                const SizedBox(height: 8),
                _RuleRatioRow(
                  label: 'Ahorro neto (Meta ≥20%)',
                  ratio: health.savingsRatio,
                  color: LumaColors.income,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        SectionHeader(
          title: 'Límites por categoría',
          subtitle:
              'Gastado ${FinanceFormatters.formatFromCop(totalBudgetSpentCop, vm.primaryCurrency, hideAmounts: vm.hideAmounts, compact: true)} de ${FinanceFormatters.formatFromCop(totalBudgetCop, vm.primaryCurrency, hideAmounts: vm.hideAmounts, compact: true)}',
          actionLabel: '+ Nuevo',
          onActionTap: () => _showBudgetDialog(context, vm),
        ),
        const SizedBox(height: 8),

        ...vm.budgets.map((budget) {
          final cat = FinanceCategories.byId(budget.categoryId);
          final spent = vm.spentInCategoryForCurrentMonthCop(budget.categoryId);
          final ratio = budget.monthlyLimitCop > 0
              ? (spent / budget.monthlyLimitCop)
              : 0.0;
          final remaining =
              (budget.monthlyLimitCop - spent).clamp(0.0, double.infinity);
          final dailySafe = remaining / remainingDays;
          final statusColor = ratio >= 1.0
              ? LumaColors.expense
              : (ratio >= 0.78 ? LumaColors.warning : LumaColors.income);

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () => _showBudgetDialog(
                  context,
                  vm,
                  initialCategoryId: budget.categoryId,
                  initialLimitCop: budget.monthlyLimitCop,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CategoryIconBadge(category: cat, size: 42),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cat.name,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  ratio >= 1.0
                                      ? 'Excedido por ${FinanceFormatters.formatFromCop(spent - budget.monthlyLimitCop, vm.primaryCurrency, hideAmounts: vm.hideAmounts)}'
                                      : 'Disponible: ${FinanceFormatters.formatFromCop(dailySafe, vm.primaryCurrency, hideAmounts: vm.hideAmounts, compact: true)}/día',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: ratio >= 1.0
                                        ? LumaColors.expense
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${(ratio * 100).round()}%',
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: statusColor,
                                ),
                              ),
                              Text(
                                '${FinanceFormatters.formatFromCop(spent, vm.primaryCurrency, hideAmounts: vm.hideAmounts, compact: true)} / ${FinanceFormatters.formatFromCop(budget.monthlyLimitCop, vm.primaryCurrency, hideAmounts: vm.hideAmounts, compact: true)}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: ratio.clamp(0.0, 1.0),
                          minHeight: 8,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildGoalsTab(BuildContext context, FinanceViewModel vm) {
    final theme = Theme.of(context);
    final totalSaved =
        vm.goals.fold<double>(0, (sum, g) => sum + g.currentCop);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF0EA57A), Color(0xFF0D9488)],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total ahorrado en Bolsillos y Metas',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      FinanceFormatters.formatFromCop(
                        totalSaved,
                        vm.primaryCurrency,
                        hideAmounts: vm.hideAmounts,
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: LumaColors.primaryDark,
                ),
                onPressed: () => _showAddGoalDialog(context, vm),
                child: const Text('+ Nueva Meta'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        ...vm.goals.map((goal) {
          final daysLeft =
              goal.targetDate.difference(DateTime.now()).inDays.clamp(1, 9999);
          final monthsLeft = (daysLeft / 30).ceil().clamp(1, 120);
          final monthlySuggested = goal.remainingCop / monthsLeft;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: goal.color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            goal.emoji,
                            style: const TextStyle(fontSize: 24),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                goal.name,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Sugerido: ${FinanceFormatters.formatFromCop(monthlySuggested, vm.primaryCurrency, hideAmounts: vm.hideAmounts, compact: true)}/mes',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        FilledButton.tonal(
                          onPressed: () =>
                              _showContributeGoalDialog(context, vm, goal),
                          child: const Text('+ Abonar'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: goal.progress,
                        minHeight: 9,
                        color: goal.color,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${FinanceFormatters.formatFromCop(goal.currentCop, vm.primaryCurrency, hideAmounts: vm.hideAmounts)} (${(goal.progress * 100).round()}%)',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: goal.color,
                          ),
                        ),
                        Text(
                          'Meta: ${FinanceFormatters.formatFromCop(goal.targetCop, vm.primaryCurrency, hideAmounts: vm.hideAmounts)}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildRecurringTab(BuildContext context, FinanceViewModel vm) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final currentMonthKey = '${now.year}-${now.month}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Compromisos fijos mensuales',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        FinanceFormatters.formatFromCop(
                          vm.totalMonthlySubscriptionsCop,
                          vm.primaryCurrency,
                          hideAmounts: vm.hideAmounts,
                        ),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _showAddRecurringDialog(context, vm),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Agregar'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        ...vm.upcomingBills.map((bill) {
          final cat = FinanceCategories.byId(bill.categoryId);
          final days = bill.daysUntilNextDue(now);
          final paidThisMonth = bill.lastPaidMonthKey == currentMonthKey;

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    CategoryIconBadge(category: cat, size: 42),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bill.name,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Día ${bill.dayOfMonth} de cada mes · ${days == 0 ? 'Vence hoy' : 'En $days días'}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          FinanceFormatters.formatFromCop(
                            bill.amountInCop,
                            vm.primaryCurrency,
                            hideAmounts: vm.hideAmounts,
                          ),
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: bill.type == TransactionType.income
                                ? LumaColors.income
                                : null,
                          ),
                        ),
                        const SizedBox(height: 4),
                        paidThisMonth
                            ? const Text(
                                '✓ Registrado',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: LumaColors.income,
                                ),
                              )
                            : TextButton(
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 2,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed: () async {
                                  await vm.registerRecurringBillNow(bill);
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        '"${bill.name}" registrado en tus movimientos.',
                                      ),
                                    ),
                                  );
                                },
                                child: const Text('Registrar hoy'),
                              ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Future<void> _showBudgetDialog(
    BuildContext context,
    FinanceViewModel vm, {
    String? initialCategoryId,
    double? initialLimitCop,
  }) async {
    String categoryId =
        initialCategoryId ?? FinanceCategories.expenseCategories.first.id;
    final amountController = TextEditingController(
      text: initialLimitCop != null ? initialLimitCop.toStringAsFixed(0) : '',
    );

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Presupuesto mensual'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: categoryId,
                decoration: const InputDecoration(labelText: 'Categoría'),
                items: FinanceCategories.expenseCategories
                    .map(
                      (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => categoryId = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Límite mensual (COP)',
                  prefixText: r'$ ',
                ),
              ),
            ],
          ),
          actions: [
            if (initialCategoryId != null)
              TextButton(
                onPressed: () async {
                  await vm.deleteBudget(initialCategoryId);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text(
                  'Eliminar',
                  style: TextStyle(color: LumaColors.expense),
                ),
              ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final val = double.tryParse(
                      amountController.text.replaceAll('.', '').trim(),
                    ) ??
                    0;
                if (val > 0) {
                  await vm.upsertBudget(categoryId, val);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddGoalDialog(
    BuildContext context,
    FinanceViewModel vm,
  ) async {
    final nameController = TextEditingController();
    final targetController = TextEditingController();
    String selectedEmoji = '🎯';
    const emojis = ['🎯', '🏝️', '🏠', '🚗', '💻', '🎓', '🛡️', '✈️'];

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Nueva meta / bolsillo'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 6,
                children: emojis
                    .map(
                      (e) => ChoiceChip(
                        label: Text(e, style: const TextStyle(fontSize: 18)),
                        selected: selectedEmoji == e,
                        onSelected: (_) =>
                            setDialogState(() => selectedEmoji = e),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nombre de la meta',
                  hintText: 'Ej: Viaje a Europa',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: targetController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Monto objetivo (COP)',
                  prefixText: r'$ ',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final target = double.tryParse(
                      targetController.text.replaceAll('.', '').trim(),
                    ) ??
                    0;
                if (nameController.text.trim().isNotEmpty && target > 0) {
                  await vm.addGoal(
                    SavingsGoal(
                      id: 'goal_${DateTime.now().microsecondsSinceEpoch}',
                      name: nameController.text.trim(),
                      targetCop: target,
                      currentCop: 0,
                      targetDate: DateTime.now().add(const Duration(days: 180)),
                      emoji: selectedEmoji,
                      colorValue: 0xFF0EA57A,
                    ),
                  );
                  if (ctx.mounted) Navigator.of(ctx).pop();
                }
              },
              child: const Text('Crear meta'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showContributeGoalDialog(
    BuildContext context,
    FinanceViewModel vm,
    SavingsGoal goal,
  ) async {
    final amountController = TextEditingController(text: '200000');
    String accountId = vm.accounts.isNotEmpty ? vm.accounts.first.id : '';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Abonar a ${goal.emoji} ${goal.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Monto a abonar (COP)',
                  prefixText: r'$ ',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: accountId,
                decoration: const InputDecoration(labelText: 'Desde cuenta'),
                items: vm.accounts
                    .map((a) => DropdownMenuItem(value: a.id, child: Text(a.name)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => accountId = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final val = double.tryParse(
                      amountController.text.replaceAll('.', '').trim(),
                    ) ??
                    0;
                if (val > 0 && accountId.isNotEmpty) {
                  await vm.contributeToGoal(
                    goalId: goal.id,
                    amountCop: val,
                    sourceAccountId: accountId,
                  );
                  if (ctx.mounted) Navigator.of(ctx).pop();
                }
              },
              child: const Text('Abonar ahora'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddRecurringDialog(
    BuildContext context,
    FinanceViewModel vm,
  ) async {
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    int day = 15;
    TransactionType type = TransactionType.expense;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Nuevo pago o ingreso recurrente'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SegmentedButton<TransactionType>(
                segments: const [
                  ButtonSegment(
                    value: TransactionType.expense,
                    label: Text('Gasto fijo'),
                  ),
                  ButtonSegment(
                    value: TransactionType.income,
                    label: Text('Ingreso fijo'),
                  ),
                ],
                selected: {type},
                onSelectionChanged: (s) =>
                    setDialogState(() => type = s.first),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  hintText: 'Ej: Gimnasio, Internet, Nómina',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Monto mensual (COP)',
                  prefixText: r'$ ',
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<int>(
                initialValue: day,
                decoration: const InputDecoration(labelText: 'Día del mes'),
                items: List.generate(
                  28,
                  (i) => DropdownMenuItem(
                    value: i + 1,
                    child: Text('Día ${i + 1}'),
                  ),
                ),
                onChanged: (v) {
                  if (v != null) setDialogState(() => day = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final amt = double.tryParse(
                      amountController.text.replaceAll('.', '').trim(),
                    ) ??
                    0;
                if (nameController.text.trim().isNotEmpty && amt > 0) {
                  await vm.addRecurringBill(
                    RecurringBill(
                      id: 'rec_${DateTime.now().microsecondsSinceEpoch}',
                      name: nameController.text.trim(),
                      amount: amt,
                      currency: CurrencyCode.cop,
                      type: type,
                      categoryId: type == TransactionType.income
                          ? 'salario'
                          : 'suscripciones',
                      accountId:
                          vm.accounts.isNotEmpty ? vm.accounts.first.id : '',
                      dayOfMonth: day,
                    ),
                  );
                  if (ctx.mounted) Navigator.of(ctx).pop();
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RuleRatioRow extends StatelessWidget {
  const _RuleRatioRow({
    required this.label,
    required this.ratio,
    required this.color,
  });

  final String label;
  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final pct = (ratio * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 12.5)),
            Text(
              '$pct%',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: color,
                fontSize: 12.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: ratio.clamp(0.0, 1.0),
            minHeight: 7,
            color: color,
          ),
        ),
      ],
    );
  }
}

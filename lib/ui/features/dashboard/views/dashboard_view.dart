import 'package:luma_finanzas/domain/models/finance_models.dart';
import 'package:luma_finanzas/ui/core/app_theme.dart';
import 'package:luma_finanzas/ui/core/formatters.dart';
import 'package:luma_finanzas/ui/core/widgets/common_widgets.dart';
import 'package:luma_finanzas/ui/features/app_shell/view_models/finance_view_model.dart';
import 'package:luma_finanzas/ui/features/onboarding/views/personal_setup_sheet.dart';
import 'package:luma_finanzas/ui/features/planning/views/quincena_payments_section.dart';
import 'package:luma_finanzas/ui/features/scanner/views/screenshot_scanner_sheet.dart';
import 'package:luma_finanzas/ui/features/settings/views/account_editor_dialog.dart';
import 'package:luma_finanzas/ui/features/transactions/views/transaction_form_sheet.dart';
import 'package:material_ui/material_ui.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({
    super.key,
    required this.viewModel,
    required this.onNavigateTab,
  });

  final FinanceViewModel viewModel;
  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final health = viewModel.healthReport;
    final recentTx = viewModel.transactions.take(6).toList();
    final upcoming = viewModel.upcomingBills.take(3).toList();
    final now = DateTime.now();

    final alertBudgets = viewModel.budgets.where((b) {
      final spent = viewModel.spentInCategoryForCurrentMonthCop(b.categoryId);
      return b.monthlyLimitCop > 0 && (spent / b.monthlyLimitCop) >= 0.78;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
      children: [
        // Friendly Top Greeting Bar
        Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: LumaColors.primary.withValues(alpha: 0.16),
              child: Text(
                viewModel.userName.isNotEmpty
                    ? viewModel.userName[0].toUpperCase()
                    : 'L',
                style: const TextStyle(
                  color: LumaColors.primary,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '¡Hola, ${viewModel.userName}!',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'Tu dinero claro y bajo control · ${FinanceFormatters.formatMonthYear(viewModel.selectedMonth)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: viewModel.hideAmounts
                  ? 'Mostrar saldos'
                  : 'Ocultar saldos',
              onPressed: viewModel.toggleHideAmounts,
              icon: Icon(
                viewModel.hideAmounts
                    ? Icons.visibility_off_rounded
                    : Icons.visibility_rounded,
              ),
            ),
            IconButton(
              tooltip: viewModel.darkMode ? 'Modo claro' : 'Modo oscuro',
              onPressed: viewModel.toggleDarkMode,
              icon: Icon(
                viewModel.darkMode
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        if (viewModel.isDemoData) ...[
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => showPersonalSetupSheet(
              context,
              viewModel: viewModel,
            ),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: LumaColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: LumaColors.primary.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: LumaColors.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.verified_user_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '¿Quieres usar TUS datos 100% reales?',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Toca aquí para borrar el demo y configurar tus bancos reales (ej. Banco de Bogotá).',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Hero Net Worth & Monthly Cashflow Card
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                LumaColors.indigoDeep,
                LumaColors.indigo,
                Color(0xFF0E6E59),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: LumaColors.indigo.withValues(alpha: 0.25),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Patrimonio neto total',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      viewModel.primaryCurrency.code,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                FinanceFormatters.formatFromCop(
                  viewModel.netWorthCop,
                  viewModel.primaryCurrency,
                  hideAmounts: viewModel.hideAmounts,
                ),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: LumaColors.income.withValues(alpha: 0.24),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Ahorro del mes: ${(health.savingsRate * 100).round()}%',
                      style: const TextStyle(
                        color: Color(0xFF6EE7B7),
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (viewModel.totalDebtCop > 0)
                    Text(
                      'Crédito: ${FinanceFormatters.formatFromCop(viewModel.totalDebtCop, viewModel.primaryCurrency, hideAmounts: viewModel.hideAmounts, compact: true)}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _HeroCashflowMetric(
                      label: 'Ingresos mes',
                      value: FinanceFormatters.formatFromCop(
                        viewModel.currentMonthIncomeCop,
                        viewModel.primaryCurrency,
                        hideAmounts: viewModel.hideAmounts,
                        compact: true,
                      ),
                      icon: Icons.arrow_upward_rounded,
                      color: const Color(0xFF34D399),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _HeroCashflowMetric(
                      label: 'Gastos mes',
                      value: FinanceFormatters.formatFromCop(
                        viewModel.currentMonthExpenseCop,
                        viewModel.primaryCurrency,
                        hideAmounts: viewModel.hideAmounts,
                        compact: true,
                      ),
                      icon: Icons.arrow_downward_rounded,
                      color: const Color(0xFFFCA5A5),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Quick Actions Strip (including AI Screenshot Scanner highlight)
        Row(
          children: [
            Expanded(
              child: _QuickActionPill(
                icon: Icons.document_scanner_rounded,
                label: 'Captura IA',
                color: LumaColors.violetAi,
                highlighted: true,
                onTap: () => showScreenshotScannerSheet(
                  context,
                  viewModel: viewModel,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickActionPill(
                icon: Icons.remove_circle_outline_rounded,
                label: 'Gasto',
                color: LumaColors.expense,
                onTap: () => showTransactionFormSheet(
                  context,
                  viewModel: viewModel,
                  initialType: TransactionType.expense,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickActionPill(
                icon: Icons.add_circle_outline_rounded,
                label: 'Ingreso',
                color: LumaColors.income,
                onTap: () => showTransactionFormSheet(
                  context,
                  viewModel: viewModel,
                  initialType: TransactionType.income,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickActionPill(
                icon: Icons.swap_horiz_rounded,
                label: 'Transferir',
                color: const Color(0xFF3B82F6),
                onTap: () => showTransactionFormSheet(
                  context,
                  viewModel: viewModel,
                  initialType: TransactionType.transfer,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Live Quincena Pending vs Paid Alert Card
        QuincenaDashboardAlertCard(
          viewModel: viewModel,
          onOpenQuincenas: () => onNavigateTab(2),
        ),
        const SizedBox(height: 16),

        // AI Screenshot Banner Callout
        InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () =>
              showScreenshotScannerSheet(context, viewModel: viewModel),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  LumaColors.violetAi.withValues(alpha: 0.13),
                  LumaColors.primary.withValues(alpha: 0.11),
                ],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: LumaColors.violetAi.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: LumaColors.violetAi,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Escanea capturas de Banco de Bogotá, Nequi o recibos',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'La IA detecta automáticamente si es ingreso o gasto, monto y categoría.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Financial Health Score Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                SizedBox(
                  width: 64,
                  height: 64,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: health.score / 100,
                        strokeWidth: 7,
                        backgroundColor:
                            theme.colorScheme.surfaceContainerHighest,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          health.score >= 75
                              ? LumaColors.income
                              : (health.score >= 55
                                  ? LumaColors.warning
                                  : LumaColors.expense),
                        ),
                      ),
                      Center(
                        child: Text(
                          '${health.score}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Salud Financiera · ',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            health.gradeLabel,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: LumaColors.primary,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        health.headline,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Ver análisis',
                  onPressed: () => onNavigateTab(3),
                  icon: const Icon(Icons.insights_rounded),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),

        // Accounts Carousel
        SectionHeader(
          title: 'Mis cuentas y billeteras',
          subtitle: 'Toca una cuenta para editar saldo · ${viewModel.accounts.length} activas',
          actionLabel: '+ Agregar',
          onActionTap: () => showAccountEditorDialog(
            context,
            viewModel: viewModel,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 122,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: viewModel.accounts.length + 1,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              if (index == viewModel.accounts.length) {
                return InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => showAccountEditorDialog(
                    context,
                    viewModel: viewModel,
                  ),
                  child: Container(
                    width: 132,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: LumaColors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: LumaColors.primary.withValues(alpha: 0.35),
                      ),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_circle_outline_rounded,
                          color: LumaColors.primary,
                          size: 28,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Agregar banco\no billetera',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: LumaColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              final acc = viewModel.accounts[index];
              return InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () => showAccountEditorDialog(
                  context,
                  viewModel: viewModel,
                  existingAccount: acc,
                ),
                child: Container(
                  width: 178,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.cardTheme.color,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: theme.brightness == Brightness.dark
                          ? LumaColors.darkBorder
                          : LumaColors.lightBorder,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: acc.color.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              acc.type.icon,
                              size: 16,
                              color: acc.color,
                            ),
                          ),
                          const Spacer(),
                          if (index == 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    LumaColors.primary.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Principal',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  color: LumaColors.primary,
                                ),
                              ),
                            )
                          else if (acc.lastFourDigits != null)
                            Text(
                              '••${acc.lastFourDigits}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            acc.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            FinanceFormatters.formatFromCop(
                              acc.balanceCop,
                              viewModel.primaryCurrency,
                              hideAmounts: viewModel.hideAmounts,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: acc.balanceCop < 0
                                  ? LumaColors.expense
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        // Budget Alerts if any category >= 78%
        if (alertBudgets.isNotEmpty) ...[
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Alertas de presupuesto',
            actionLabel: 'Ver plan',
            onActionTap: () => onNavigateTab(2),
          ),
          const SizedBox(height: 8),
          ...alertBudgets.map((b) {
            final cat = FinanceCategories.byId(b.categoryId);
            final spent =
                viewModel.spentInCategoryForCurrentMonthCop(b.categoryId);
            final pct = (spent / b.monthlyLimitCop * 100).round();
            final isOver = spent >= b.monthlyLimitCop;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      CategoryIconBadge(category: cat, size: 40),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isOver
                                  ? '${cat.name} superó su límite ($pct%)'
                                  : '${cat.name} está al $pct% del presupuesto',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: (spent / b.monthlyLimitCop)
                                    .clamp(0.0, 1.0),
                                minHeight: 6,
                                color: isOver
                                    ? LumaColors.expense
                                    : LumaColors.warning,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],

        // Upcoming Recurring Bills
        if (upcoming.isNotEmpty) ...[
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Próximos pagos y suscripciones',
            actionLabel: 'Ver todos',
            onActionTap: () => onNavigateTab(2),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (int i = 0; i < upcoming.length; i++) ...[
                  if (i > 0) const Divider(height: 1, indent: 64),
                  ListTile(
                    leading: CategoryIconBadge(
                      category: FinanceCategories.byId(upcoming[i].categoryId),
                      size: 40,
                    ),
                    title: Text(
                      upcoming[i].name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      upcoming[i].daysUntilNextDue(now) == 0
                          ? 'Vence hoy'
                          : 'En ${upcoming[i].daysUntilNextDue(now)} días · Día ${upcoming[i].dayOfMonth}',
                    ),
                    trailing: Text(
                      FinanceFormatters.formatFromCop(
                        upcoming[i].amountInCop,
                        viewModel.primaryCurrency,
                        hideAmounts: viewModel.hideAmounts,
                      ),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: upcoming[i].type == TransactionType.income
                            ? LumaColors.income
                            : null,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],

        // Recent Transactions
        const SizedBox(height: 22),
        SectionHeader(
          title: 'Últimos movimientos',
          actionLabel: 'Ver historial',
          onActionTap: () => onNavigateTab(1),
        ),
        const SizedBox(height: 8),
        if (recentTx.isEmpty)
          EmptyStateCard(
            icon: Icons.receipt_long_rounded,
            title: 'Aún no hay movimientos',
            subtitle:
                'Registra tu primer gasto o escanea una captura bancaria con IA.',
            actionLabel: 'Escanear captura',
            onAction: () =>
                showScreenshotScannerSheet(context, viewModel: viewModel),
          )
        else
          Card(
            child: Column(
              children: [
                for (int i = 0; i < recentTx.length; i++) ...[
                  if (i > 0) const Divider(height: 1, indent: 70),
                  TransactionRowTile(
                    transaction: recentTx[i],
                    displayCurrency: viewModel.primaryCurrency,
                    hideAmounts: viewModel.hideAmounts,
                    accountName:
                        viewModel.accountById(recentTx[i].accountId)?.name,
                    onTap: () => showTransactionFormSheet(
                      context,
                      viewModel: viewModel,
                      existingTransaction: recentTx[i],
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _HeroCashflowMetric extends StatelessWidget {
  const _HeroCashflowMetric({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.22),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 15, color: color),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 11,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionPill extends StatelessWidget {
  const _QuickActionPill({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: highlighted ? color : theme.cardTheme.color,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: highlighted
                ? color
                : (theme.brightness == Brightness.dark
                    ? LumaColors.darkBorder
                    : LumaColors.lightBorder),
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 22,
              color: highlighted ? Colors.white : color,
            ),
            const SizedBox(height: 5),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: highlighted ? Colors.white : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

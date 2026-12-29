import 'package:luma_finanzas/domain/models/finance_models.dart';
import 'package:luma_finanzas/ui/core/app_theme.dart';
import 'package:luma_finanzas/ui/core/formatters.dart';
import 'package:luma_finanzas/ui/core/widgets/common_widgets.dart';
import 'package:luma_finanzas/ui/features/app_shell/view_models/finance_view_model.dart';
import 'package:luma_finanzas/ui/features/scanner/views/screenshot_scanner_sheet.dart';
import 'package:luma_finanzas/ui/features/transactions/views/transaction_form_sheet.dart';
import 'package:material_ui/material_ui.dart';

enum _TxFilter { all, expense, income, aiOnly }

class TransactionsView extends StatefulWidget {
  const TransactionsView({super.key, required this.viewModel});

  final FinanceViewModel viewModel;

  @override
  State<TransactionsView> createState() => _TransactionsViewState();
}

class _TransactionsViewState extends State<TransactionsView> {
  final TextEditingController _searchController = TextEditingController();
  _TxFilter _filter = _TxFilter.all;
  String? _selectedAccountId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final theme = Theme.of(context);
    final query = _searchController.text.trim().toLowerCase();

    final filtered = vm.currentMonthTransactions.where((tx) {
      if (_filter == _TxFilter.expense && tx.type != TransactionType.expense) {
        return false;
      }
      if (_filter == _TxFilter.income && tx.type != TransactionType.income) {
        return false;
      }
      if (_filter == _TxFilter.aiOnly && !tx.fromScreenshot) {
        return false;
      }
      if (_selectedAccountId != null && tx.accountId != _selectedAccountId) {
        return false;
      }
      if (query.isNotEmpty) {
        final cat = FinanceCategories.byId(tx.categoryId).name.toLowerCase();
        final hay =
            '${tx.title} ${tx.merchant ?? ''} ${tx.bankSource ?? ''} ${tx.note ?? ''} $cat'
                .toLowerCase();
        if (!hay.contains(query)) return false;
      }
      return true;
    }).toList();

    // Group by calendar date
    final grouped = <DateTime, List<FinanceTransaction>>{};
    for (final tx in filtered) {
      final dayKey = DateTime(tx.date.year, tx.date.month, tx.date.day);
      grouped.putIfAbsent(dayKey, () => []).add(tx);
    }
    final sortedDays = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
      children: [
        // Header + Month Switcher
        Row(
          children: [
            Text(
              'Movimientos',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            const Spacer(),
            IconButton(
              onPressed: () => vm.changeSelectedMonth(-1),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Text(
              FinanceFormatters.formatMonthYear(vm.selectedMonth),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            IconButton(
              onPressed: () => vm.changeSelectedMonth(1),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Monthly Mini Summary Card
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: _MiniStat(
                    label: 'Ingresos',
                    value: FinanceFormatters.formatFromCop(
                      vm.currentMonthIncomeCop,
                      vm.primaryCurrency,
                      hideAmounts: vm.hideAmounts,
                      compact: true,
                    ),
                    color: LumaColors.income,
                  ),
                ),
                Container(
                  width: 1,
                  height: 30,
                  color: theme.dividerColor.withValues(alpha: 0.4),
                ),
                Expanded(
                  child: _MiniStat(
                    label: 'Gastos',
                    value: FinanceFormatters.formatFromCop(
                      vm.currentMonthExpenseCop,
                      vm.primaryCurrency,
                      hideAmounts: vm.hideAmounts,
                      compact: true,
                    ),
                    color: LumaColors.expense,
                  ),
                ),
                Container(
                  width: 1,
                  height: 30,
                  color: theme.dividerColor.withValues(alpha: 0.4),
                ),
                Expanded(
                  child: _MiniStat(
                    label: 'Balance',
                    value: FinanceFormatters.formatFromCop(
                      vm.currentMonthNetFlowCop,
                      vm.primaryCurrency,
                      hideAmounts: vm.hideAmounts,
                      showSign: true,
                      compact: true,
                    ),
                    color: vm.currentMonthNetFlowCop >= 0
                        ? LumaColors.primary
                        : LumaColors.expense,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Search Bar
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Buscar comercio, banco, categoría o nota...',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.clear_rounded),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 10),

        // Filter Chips
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('Todos'),
                selected: _filter == _TxFilter.all,
                onSelected: (_) => setState(() => _filter = _TxFilter.all),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Gastos'),
                selected: _filter == _TxFilter.expense,
                onSelected: (_) => setState(() => _filter = _TxFilter.expense),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Ingresos'),
                selected: _filter == _TxFilter.income,
                onSelected: (_) => setState(() => _filter = _TxFilter.income),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                avatar: const Icon(
                  Icons.auto_awesome_rounded,
                  size: 15,
                  color: LumaColors.violetAi,
                ),
                label: const Text('Capturas IA'),
                selected: _filter == _TxFilter.aiOnly,
                onSelected: (_) => setState(() => _filter = _TxFilter.aiOnly),
              ),
              const SizedBox(width: 8),
              ...vm.accounts.map(
                (acc) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(acc.institution),
                    selected: _selectedAccountId == acc.id,
                    onSelected: (selected) {
                      setState(() {
                        _selectedAccountId = selected ? acc.id : null;
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (sortedDays.isEmpty)
          EmptyStateCard(
            icon: Icons.search_off_rounded,
            title: 'No encontramos movimientos',
            subtitle:
                'Prueba cambiando de mes, limpiando los filtros o escaneando una captura bancaria.',
            actionLabel: 'Escanear captura IA',
            onAction: () =>
                showScreenshotScannerSheet(context, viewModel: vm),
          )
        else
          ...sortedDays.map((day) {
            final dayTxs = grouped[day]!;
            final dayNet = dayTxs.fold<double>(0, (sum, tx) {
              if (tx.type == TransactionType.income) return sum + tx.amountInCop;
              if (tx.type == TransactionType.expense) return sum - tx.amountInCop;
              return sum;
            });

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                    child: Row(
                      children: [
                        Text(
                          FinanceFormatters.formatDayHeader(day),
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          FinanceFormatters.formatFromCop(
                            dayNet,
                            vm.primaryCurrency,
                            hideAmounts: vm.hideAmounts,
                            showSign: true,
                          ),
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: dayNet >= 0
                                ? LumaColors.income
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Card(
                    child: Column(
                      children: [
                        for (int i = 0; i < dayTxs.length; i++) ...[
                          if (i > 0) const Divider(height: 1, indent: 70),
                          Dismissible(
                            key: ValueKey(dayTxs[i].id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              decoration: BoxDecoration(
                                color: LumaColors.expense,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Icon(
                                Icons.delete_rounded,
                                color: Colors.white,
                              ),
                            ),
                            onDismissed: (_) {
                              final deleted = dayTxs[i];
                              vm.deleteTransaction(deleted);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '"${deleted.title}" eliminado',
                                  ),
                                  action: SnackBarAction(
                                    label: 'Deshacer',
                                    onPressed: () =>
                                        vm.addTransaction(deleted),
                                  ),
                                ),
                              );
                            },
                            child: TransactionRowTile(
                              transaction: dayTxs[i],
                              displayCurrency: vm.primaryCurrency,
                              hideAmounts: vm.hideAmounts,
                              accountName:
                                  vm.accountById(dayTxs[i].accountId)?.name,
                              onTap: () => showTransactionFormSheet(
                                context,
                                viewModel: vm,
                                existingTransaction: dayTxs[i],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
      ],
    );
  }
}

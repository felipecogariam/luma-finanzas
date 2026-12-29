import 'package:luma_finanzas/domain/models/finance_models.dart';
import 'package:luma_finanzas/ui/core/app_theme.dart';
import 'package:luma_finanzas/ui/core/formatters.dart';
import 'package:luma_finanzas/ui/core/widgets/common_widgets.dart';
import 'package:luma_finanzas/ui/features/app_shell/view_models/finance_view_model.dart';
import 'package:material_ui/material_ui.dart';

/// Compact live alert card shown directly on the Dashboard (Inicio)
/// so the user immediately sees what is paid and what is still pending this quincena.
class QuincenaDashboardAlertCard extends StatelessWidget {
  const QuincenaDashboardAlertCard({
    super.key,
    required this.viewModel,
    required this.onOpenQuincenas,
  });

  final FinanceViewModel viewModel;
  final VoidCallback onOpenQuincenas;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final qNum = QuincenaPayment.quincenaForDate(now);
    final cycleKey = QuincenaPayment.cycleKey(now.year, now.month, qNum);
    final items = viewModel.paymentsForQuincena(qNum);

    if (items.isEmpty) {
      return Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onOpenQuincenas,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: LumaColors.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.checklist_rounded,
                    color: LumaColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lista de pagos por quincena',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Agrega tus pagos de 1ra y 2da quincena para saber qué ya pagaste y qué te falta.',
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
      );
    }

    final pending = items.where((p) => !p.isPaidForCycle(cycleKey)).toList();
    final paid = items.where((p) => p.isPaidForCycle(cycleKey)).toList();
    final pendingTotal = pending.fold<double>(0, (s, p) => s + p.amountCop);
    final progress = items.isEmpty ? 1.0 : paid.length / items.length;
    final allPaid = pending.isEmpty;
    final qLabel = qNum == 1 ? '1ra Quincena (1–15)' : '2da Quincena (16–30)';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: (allPaid ? LumaColors.income : LumaColors.warning)
                        .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    allPaid
                        ? Icons.check_circle_rounded
                        : Icons.notifications_active_rounded,
                    color: allPaid ? LumaColors.income : LumaColors.warning,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        allPaid
                            ? '¡Al día en la $qLabel!'
                            : '$qLabel · ${pending.length} pendiente${pending.length == 1 ? '' : 's'}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        allPaid
                            ? 'Ya pagaste tus ${paid.length} compromisos de esta quincena.'
                            : 'Falta por pagar ${FinanceFormatters.formatFromCop(pendingTotal, viewModel.primaryCurrency, hideAmounts: viewModel.hideAmounts)} · ${paid.length}/${items.length} pagados',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: onOpenQuincenas,
                  child: const Text(
                    'Ver lista',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 7,
                color: allPaid ? LumaColors.income : LumaColors.warning,
              ),
            ),
            if (pending.isNotEmpty) ...[
              const SizedBox(height: 10),
              ...pending.take(2).map((item) {
                final cat = FinanceCategories.byId(item.categoryId);
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    children: [
                      CategoryIconBadge(category: cat, size: 34),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              _dueStatusLabel(item, now, qNum),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: _isOverdue(item, now, qNum)
                                    ? LumaColors.expense
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        FinanceFormatters.formatFromCop(
                          item.amountCop,
                          viewModel.primaryCurrency,
                          hideAmounts: viewModel.hideAmounts,
                          compact: true,
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(width: 6),
                      FilledButton.tonal(
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => showConfirmPayQuincenaDialog(
                          context,
                          viewModel: viewModel,
                          payment: item,
                          cycleKey: cycleKey,
                        ),
                        child: const Text(
                          'Pagar',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}

/// Full interactive Quincena Checklist section inside PlanningView.
class QuincenaPaymentsSection extends StatefulWidget {
  const QuincenaPaymentsSection({super.key, required this.viewModel});

  final FinanceViewModel viewModel;

  @override
  State<QuincenaPaymentsSection> createState() =>
      _QuincenaPaymentsSectionState();
}

class _QuincenaPaymentsSectionState extends State<QuincenaPaymentsSection> {
  late int _year;
  late int _month;
  late int _quincenaNumber; // 1 or 2

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _year = now.year;
    _month = now.month;
    _quincenaNumber = QuincenaPayment.quincenaForDate(now);
  }

  void _stepQuincena(int delta) {
    setState(() {
      if (delta > 0) {
        if (_quincenaNumber == 1) {
          _quincenaNumber = 2;
        } else {
          _quincenaNumber = 1;
          final next = DateTime(_year, _month + 1, 1);
          _year = next.year;
          _month = next.month;
        }
      } else {
        if (_quincenaNumber == 2) {
          _quincenaNumber = 1;
        } else {
          _quincenaNumber = 2;
          final prev = DateTime(_year, _month - 1, 1);
          _year = prev.year;
          _month = prev.month;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final theme = Theme.of(context);
    final now = DateTime.now();
    final cycleKey = QuincenaPayment.cycleKey(_year, _month, _quincenaNumber);
    final items = vm.paymentsForQuincena(_quincenaNumber);
    final pending = items.where((p) => !p.isPaidForCycle(cycleKey)).toList();
    final paid = items.where((p) => p.isPaidForCycle(cycleKey)).toList();

    final totalCop = items.fold<double>(0, (s, p) => s + p.amountCop);
    final paidCop = paid.fold<double>(0, (s, p) => s + p.amountCop);
    final pendingCop = pending.fold<double>(0, (s, p) => s + p.amountCop);
    final progress = items.isEmpty ? 0.0 : paid.length / items.length;
    final monthLabel = FinanceFormatters.formatMonthYear(DateTime(_year, _month));
    final isCurrentCycle = _year == now.year &&
        _month == now.month &&
        _quincenaNumber == QuincenaPayment.quincenaForDate(now);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Quincena period navigator
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Quincena anterior',
                  onPressed: () => _stepQuincena(-1),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _quincenaNumber == 1
                                ? '1ra Quincena (1–15)'
                                : '2da Quincena (16–30)',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          if (isCurrentCycle) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    LumaColors.primary.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                'Actual',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: LumaColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Text(
                        monthLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Siguiente quincena',
                  onPressed: () => _stepQuincena(1),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Quick Q1 / Q2 toggle pills
        Row(
          children: [
            Expanded(
              child: ChoiceChip(
                label: const Center(child: Text('1ra Quincena (1–15)')),
                selected: _quincenaNumber == 1,
                onSelected: (_) => setState(() => _quincenaNumber = 1),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ChoiceChip(
                label: const Center(child: Text('2da Quincena (16–30)')),
                selected: _quincenaNumber == 2,
                onSelected: (_) => setState(() => _quincenaNumber = 2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Summary Progress Banner
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: pending.isEmpty && items.isNotEmpty
                  ? const [Color(0xFF0EA57A), Color(0xFF059669)]
                  : const [LumaColors.indigoDeep, LumaColors.indigo],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pending.isEmpty && items.isNotEmpty
                              ? '🎉 ¡Todo pagado esta quincena!'
                              : 'Pendiente por pagar esta quincena',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          FinanceFormatters.formatFromCop(
                            pendingCop,
                            vm.primaryCurrency,
                            hideAmounts: vm.hideAmounts,
                          ),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: LumaColors.indigoDeep,
                    ),
                    onPressed: () => showQuincenaPaymentDialog(
                      context,
                      viewModel: vm,
                      defaultQuincena: _quincenaNumber == 1
                          ? QuincenaPeriod.first
                          : QuincenaPeriod.second,
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Agregar'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF34D399),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Pagado: ${FinanceFormatters.formatFromCop(paidCop, vm.primaryCurrency, hideAmounts: vm.hideAmounts, compact: true)} (${paid.length}/${items.length})',
                    style: const TextStyle(
                      color: Color(0xFF6EE7B7),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    'Total: ${FinanceFormatters.formatFromCop(totalCop, vm.primaryCurrency, hideAmounts: vm.hideAmounts, compact: true)}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.78),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        if (items.isEmpty)
          EmptyStateCard(
            icon: Icons.checklist_rounded,
            title: 'Sin pagos en esta quincena',
            subtitle:
                'Agrega tu arriendo, servicios, tarjeta, celular o mercado para marcar qué ya pagaste y qué te falta.',
            actionLabel: '+ Agregar pago pendiente',
            onAction: () => showQuincenaPaymentDialog(
              context,
              viewModel: vm,
              defaultQuincena: _quincenaNumber == 1
                  ? QuincenaPeriod.first
                  : QuincenaPeriod.second,
            ),
          )
        else ...[
          // Pending Payments List
          SectionHeader(
            title: '⏳ Pendientes por pagar (${pending.length})',
            subtitle: pending.isEmpty
                ? '¡No te falta ningún pago en esta quincena!'
                : 'Toca el check o "Pagar" cuando completes un pago',
          ),
          const SizedBox(height: 8),
          if (pending.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(
                      Icons.celebration_rounded,
                      color: LumaColors.income,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '¡Excelente! Ya pagaste todos los compromisos de esta quincena.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...pending.map(
              (item) => _QuincenaPaymentCard(
                item: item,
                isPaid: false,
                cycleKey: cycleKey,
                quincenaNumber: _quincenaNumber,
                isCurrentCycle: isCurrentCycle,
                viewModel: vm,
              ),
            ),

          // Paid Payments List
          if (paid.isNotEmpty) ...[
            const SizedBox(height: 18),
            SectionHeader(
              title: '✅ Ya pagados (${paid.length})',
              subtitle: 'Toca el check si necesitas devolverlo a pendiente',
            ),
            const SizedBox(height: 8),
            ...paid.map(
              (item) => _QuincenaPaymentCard(
                item: item,
                isPaid: true,
                cycleKey: cycleKey,
                quincenaNumber: _quincenaNumber,
                isCurrentCycle: isCurrentCycle,
                viewModel: vm,
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _QuincenaPaymentCard extends StatelessWidget {
  const _QuincenaPaymentCard({
    required this.item,
    required this.isPaid,
    required this.cycleKey,
    required this.quincenaNumber,
    required this.isCurrentCycle,
    required this.viewModel,
  });

  final QuincenaPayment item;
  final bool isPaid;
  final String cycleKey;
  final int quincenaNumber;
  final bool isCurrentCycle;
  final FinanceViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cat = FinanceCategories.byId(item.categoryId);
    final accountName = viewModel.accountById(item.accountId)?.name;
    final now = DateTime.now();
    final overdue = !isPaid && isCurrentCycle && _isOverdue(item, now, quincenaNumber);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => showQuincenaPaymentDialog(
            context,
            viewModel: viewModel,
            existingPayment: item,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Checkbox(
                  value: isPaid,
                  activeColor: LumaColors.income,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  onChanged: (checked) async {
                    if (checked == true) {
                      await showConfirmPayQuincenaDialog(
                        context,
                        viewModel: viewModel,
                        payment: item,
                        cycleKey: cycleKey,
                      );
                    } else {
                      await viewModel.setQuincenaPaymentPaid(
                        payment: item,
                        cycleKey: cycleKey,
                        paid: false,
                      );
                    }
                  },
                ),
                CategoryIconBadge(category: cat, size: 40),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          decoration:
                              isPaid ? TextDecoration.lineThrough : null,
                          color: isPaid
                              ? theme.colorScheme.onSurfaceVariant
                              : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: (isPaid
                                      ? LumaColors.income
                                      : (overdue
                                          ? LumaColors.expense
                                          : LumaColors.warning))
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              isPaid
                                  ? 'Pagado'
                                  : (isCurrentCycle
                                      ? _dueStatusLabel(
                                          item, now, quincenaNumber)
                                      : 'Día ${item.dueDay}'),
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: isPaid
                                    ? LumaColors.income
                                    : (overdue
                                        ? LumaColors.expense
                                        : LumaColors.warning),
                              ),
                            ),
                          ),
                          if (accountName != null)
                            Text(
                              accountName,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      FinanceFormatters.formatFromCop(
                        item.amountCop,
                        viewModel.primaryCurrency,
                        hideAmounts: viewModel.hideAmounts,
                      ),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: isPaid
                            ? theme.colorScheme.onSurfaceVariant
                            : null,
                      ),
                    ),
                    if (!isPaid)
                      TextButton(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => showConfirmPayQuincenaDialog(
                          context,
                          viewModel: viewModel,
                          payment: item,
                          cycleKey: cycleKey,
                        ),
                        child: const Text(
                          'Marcar pagado',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> showConfirmPayQuincenaDialog(
  BuildContext context, {
  required FinanceViewModel viewModel,
  required QuincenaPayment payment,
  required String cycleKey,
}) async {
  bool recordExpense = true;
  String accountId = viewModel.accountById(payment.accountId)?.id ??
      (viewModel.accounts.isNotEmpty ? viewModel.accounts.first.id : '');

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        title: Text('Confirmar pago: ${payment.title}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Monto: ${FinanceFormatters.formatFromCop(payment.amountCop, viewModel.primaryCurrency)}',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Descontar de mi cuenta',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              subtitle: const Text(
                'Registra el gasto en tus movimientos automáticamente',
                style: TextStyle(fontSize: 12),
              ),
              value: recordExpense,
              onChanged: (v) => setDialogState(() => recordExpense = v),
            ),
            if (recordExpense && viewModel.accounts.isNotEmpty) ...[
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: accountId,
                decoration: const InputDecoration(
                  labelText: 'Cuenta con la que pagaste',
                ),
                items: viewModel.accounts
                    .map((a) => DropdownMenuItem(value: a.id, child: Text(a.name)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => accountId = v);
                },
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton.icon(
            onPressed: () async {
              await viewModel.setQuincenaPaymentPaid(
                payment: payment,
                cycleKey: cycleKey,
                paid: true,
                recordExpenseTransaction: recordExpense,
                accountIdOverride: accountId,
              );
              if (ctx.mounted) {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: LumaColors.income,
                    content: Text(
                      recordExpense
                          ? '✅ "${payment.title}" marcado como pagado y descontado.'
                          : '✅ "${payment.title}" marcado como pagado.',
                    ),
                  ),
                );
              }
            },
            icon: const Icon(Icons.check_rounded, size: 18),
            label: const Text('Confirmar pago'),
          ),
        ],
      ),
    ),
  );
}

Future<void> showQuincenaPaymentDialog(
  BuildContext context, {
  required FinanceViewModel viewModel,
  QuincenaPayment? existingPayment,
  QuincenaPeriod defaultQuincena = QuincenaPeriod.first,
}) async {
  final isEditing = existingPayment != null;
  final titleCtrl = TextEditingController(text: existingPayment?.title ?? '');
  final amountCtrl = TextEditingController(
    text: existingPayment != null
        ? existingPayment.amountCop.toStringAsFixed(0)
        : '',
  );
  QuincenaPeriod quincena = existingPayment?.quincena ?? defaultQuincena;
  int dueDay = existingPayment?.dueDay ??
      (quincena == QuincenaPeriod.second ? 25 : 10);
  String categoryId = existingPayment?.categoryId ?? 'servicios';
  String accountId = viewModel.accountById(existingPayment?.accountId ?? '')?.id ??
      (viewModel.accounts.isNotEmpty ? viewModel.accounts.first.id : '');

  const quickTemplates = [
    ('Arriendo', 'vivienda'),
    ('Energía / Agua', 'servicios'),
    ('Internet', 'servicios'),
    ('Plan Celular', 'servicios'),
    ('Tarjeta Crédito', 'otros_gastos'),
    ('Mercado', 'supermercado'),
    ('Transporte', 'transporte'),
    ('Gimnasio', 'salud'),
  ];

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        title: Text(
          isEditing ? 'Editar pago de quincena' : 'Nuevo pago por quincena',
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isEditing) ...[
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: quickTemplates
                      .map(
                        (tpl) => ActionChip(
                          label: Text(tpl.$1, style: const TextStyle(fontSize: 12)),
                          onPressed: () {
                            setDialogState(() {
                              titleCtrl.text = tpl.$1;
                              categoryId = tpl.$2;
                            });
                          },
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 10),
              ],
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nombre del pago',
                  hintText: 'Ej: Arriendo, Luz, Cuota carro...',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Valor aproximado (COP)',
                  prefixText: r'$ ',
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<QuincenaPeriod>(
                initialValue: quincena,
                decoration: const InputDecoration(labelText: '¿En cuál quincena?'),
                items: QuincenaPeriod.values
                    .map((q) => DropdownMenuItem(value: q, child: Text(q.label)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    setDialogState(() {
                      quincena = v;
                      if (v == QuincenaPeriod.first && dueDay > 15) {
                        dueDay = 15;
                      } else if (v == QuincenaPeriod.second && dueDay < 16) {
                        dueDay = 25;
                      }
                    });
                  }
                },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<int>(
                initialValue: dueDay.clamp(1, 30),
                decoration: const InputDecoration(labelText: 'Día límite de pago'),
                items: List.generate(
                  30,
                  (i) => DropdownMenuItem(
                    value: i + 1,
                    child: Text('Día ${i + 1} de cada mes'),
                  ),
                ),
                onChanged: (v) {
                  if (v != null) setDialogState(() => dueDay = v);
                },
              ),
              const SizedBox(height: 10),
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
              if (viewModel.accounts.isNotEmpty) ...[
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: accountId,
                  decoration: const InputDecoration(labelText: 'Cuenta habitual'),
                  items: viewModel.accounts
                      .map(
                        (a) => DropdownMenuItem(value: a.id, child: Text(a.name)),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setDialogState(() => accountId = v);
                  },
                ),
              ],
            ],
          ),
        ),
        actions: [
          if (isEditing)
            TextButton(
              onPressed: () async {
                await viewModel.deleteQuincenaPayment(existingPayment.id);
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
              final amt = double.tryParse(
                    amountCtrl.text.replaceAll('.', '').replaceAll(',', '.').trim(),
                  ) ??
                  0;
              if (titleCtrl.text.trim().isEmpty || amt <= 0) return;

              if (isEditing) {
                await viewModel.updateQuincenaPayment(
                  existingPayment.copyWith(
                    title: titleCtrl.text.trim(),
                    amountCop: amt,
                    quincena: quincena,
                    dueDay: dueDay,
                    categoryId: categoryId,
                    accountId: accountId,
                  ),
                );
              } else {
                await viewModel.addQuincenaPayment(
                  QuincenaPayment(
                    id: 'qp_${DateTime.now().microsecondsSinceEpoch}',
                    title: titleCtrl.text.trim(),
                    amountCop: amt,
                    quincena: quincena,
                    dueDay: dueDay,
                    categoryId: categoryId,
                    accountId: accountId,
                  ),
                );
              }
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    ),
  );
}

int _effectiveDueDay(QuincenaPayment item, int quincenaNumber) {
  if (item.quincena == QuincenaPeriod.both) {
    return quincenaNumber == 1 ? 15 : 30;
  }
  return item.dueDay;
}

bool _isOverdue(QuincenaPayment item, DateTime now, int quincenaNumber) {
  final due = _effectiveDueDay(item, quincenaNumber);
  return now.day > due;
}

String _dueStatusLabel(QuincenaPayment item, DateTime now, int quincenaNumber) {
  final due = _effectiveDueDay(item, quincenaNumber);
  final diff = due - now.day;
  if (diff < 0) {
    final late = diff.abs();
    return 'Atrasado $late día${late == 1 ? '' : 's'} (día $due)';
  }
  if (diff == 0) return 'Vence hoy (día $due)';
  if (diff == 1) return 'Vence mañana (día $due)';
  return 'Vence en $diff días (día $due)';
}

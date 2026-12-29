import 'package:luma_finanzas/domain/models/finance_models.dart';
import 'package:luma_finanzas/ui/core/app_theme.dart';
import 'package:luma_finanzas/ui/core/formatters.dart';
import 'package:luma_finanzas/ui/features/app_shell/view_models/finance_view_model.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showTransactionFormSheet(
  BuildContext context, {
  required FinanceViewModel viewModel,
  TransactionType initialType = TransactionType.expense,
  FinanceTransaction? existingTransaction,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _TransactionFormSheet(
      viewModel: viewModel,
      initialType: existingTransaction?.type ?? initialType,
      existingTransaction: existingTransaction,
    ),
  );
}

class _TransactionFormSheet extends StatefulWidget {
  const _TransactionFormSheet({
    required this.viewModel,
    required this.initialType,
    this.existingTransaction,
  });

  final FinanceViewModel viewModel;
  final TransactionType initialType;
  final FinanceTransaction? existingTransaction;

  @override
  State<_TransactionFormSheet> createState() => _TransactionFormSheetState();
}

class _TransactionFormSheetState extends State<_TransactionFormSheet> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  late TransactionType _type;
  late CurrencyCode _currency;
  late String _categoryId;
  late String _accountId;
  String? _toAccountId;
  late DateTime _date;
  bool _isRecurring = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingTransaction;
    _type = existing?.type ?? widget.initialType;
    _currency = existing?.currency ?? widget.viewModel.primaryCurrency;
    _categoryId = existing?.categoryId ??
        (_type == TransactionType.income ? 'salario' : 'alimentacion');
    _accountId = existing?.accountId ??
        (widget.viewModel.accounts.isNotEmpty
            ? widget.viewModel.accounts.first.id
            : '');
    _toAccountId = existing?.toAccountId ??
        (widget.viewModel.accounts.length > 1
            ? widget.viewModel.accounts[1].id
            : null);
    _date = existing?.date ?? DateTime.now();
    _isRecurring = existing?.isRecurring ?? false;

    if (existing != null) {
      _titleController.text = existing.title;
      _amountController.text = existing.currency == CurrencyCode.cop
          ? existing.amount.toStringAsFixed(0)
          : existing.amount.toStringAsFixed(2);
      _noteController.text = existing.note ?? '';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _addQuickAmount(double delta) {
    final current = double.tryParse(
          _amountController.text.replaceAll('.', '').replaceAll(',', '.'),
        ) ??
        0;
    final next = current + delta;
    _amountController.text = _currency == CurrencyCode.cop
        ? next.toStringAsFixed(0)
        : next.toStringAsFixed(2);
    setState(() {});
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _date = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _date.hour,
          _date.minute,
        );
      });
    }
  }

  Future<void> _save() async {
    final amount = double.tryParse(
          _amountController.text.replaceAll('.', '').replaceAll(',', '.'),
        ) ??
        double.tryParse(_amountController.text.replaceAll(',', '')) ??
        0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa un monto mayor a 0.')),
      );
      return;
    }

    if (_type == TransactionType.transfer &&
        (_toAccountId == null || _toAccountId == _accountId)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Elige una cuenta de destino diferente.'),
        ),
      );
      return;
    }

    final existing = widget.existingTransaction;
    final title = _titleController.text.trim().isNotEmpty
        ? _titleController.text.trim()
        : (_type == TransactionType.transfer
            ? 'Transferencia entre cuentas'
            : FinanceCategories.byId(_categoryId).name);

    final tx = FinanceTransaction(
      id: existing?.id ?? 'tx_${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      amount: amount,
      currency: _currency,
      type: _type,
      categoryId: _type == TransactionType.transfer
          ? 'transferencia_recibida'
          : _categoryId,
      accountId: _accountId,
      toAccountId: _type == TransactionType.transfer ? _toAccountId : null,
      date: _date,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      fromScreenshot: existing?.fromScreenshot ?? false,
      aiConfidence: existing?.aiConfidence,
      aiReason: existing?.aiReason,
      isRecurring: _isRecurring,
    );

    if (existing != null) {
      await widget.viewModel.updateTransaction(existing, tx);
    } else {
      await widget.viewModel.addTransaction(tx);
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = _type == TransactionType.income
        ? FinanceCategories.incomeCategories
        : FinanceCategories.expenseCategories;
    final quickAmounts = _currency == CurrencyCode.cop
        ? const [10000.0, 20000.0, 50000.0, 100000.0]
        : const [5.0, 10.0, 25.0, 100.0];

    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Text(
                  widget.existingTransaction != null
                      ? 'Editar movimiento'
                      : 'Nuevo movimiento',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                if (widget.existingTransaction != null)
                  IconButton(
                    tooltip: 'Eliminar',
                    onPressed: () async {
                      await widget.viewModel
                          .deleteTransaction(widget.existingTransaction!);
                      if (context.mounted) Navigator.of(context).pop();
                    },
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: LumaColors.expense,
                    ),
                  ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<TransactionType>(
                segments: const [
                  ButtonSegment(
                    value: TransactionType.expense,
                    label: Text('Gasto'),
                  ),
                  ButtonSegment(
                    value: TransactionType.income,
                    label: Text('Ingreso'),
                  ),
                  ButtonSegment(
                    value: TransactionType.transfer,
                    label: Text('Transferir'),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (s) {
                  final next = s.first;
                  setState(() {
                    _type = next;
                    if (next == TransactionType.income &&
                        !FinanceCategories.incomeCategories
                            .any((c) => c.id == _categoryId)) {
                      _categoryId = 'salario';
                    } else if (next == TransactionType.expense &&
                        !FinanceCategories.expenseCategories
                            .any((c) => c.id == _categoryId)) {
                      _categoryId = 'alimentacion';
                    }
                  });
                },
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _amountController,
                    autofocus: widget.existingTransaction == null,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Monto',
                      prefixText: '${_currency.symbol} ',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<CurrencyCode>(
                    initialValue: _currency,
                    decoration: const InputDecoration(labelText: 'Moneda'),
                    items: CurrencyCode.values
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(c.code),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _currency = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: quickAmounts
                  .map(
                    (amt) => ActionChip(
                      label: Text(
                        '+${FinanceFormatters.formatAmount(amt, _currency, compact: true)}',
                      ),
                      onPressed: () => _addQuickAmount(amt),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: _type == TransactionType.transfer
                    ? 'Concepto (opcional)'
                    : 'Descripción o comercio',
                hintText: _type == TransactionType.income
                    ? 'Ej: Pago cliente, Nómina...'
                    : 'Ej: Almuerzo, Mercado, Uber...',
              ),
            ),
            if (_type != TransactionType.transfer) ...[
              const SizedBox(height: 14),
              Text(
                'Categoría',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: categories.map((cat) {
                  final selected = cat.id == _categoryId;
                  return ChoiceChip(
                    selected: selected,
                    showCheckmark: false,
                    avatar: Icon(
                      cat.icon,
                      size: 16,
                      color: selected ? Colors.white : cat.color,
                    ),
                    selectedColor: cat.color,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : null,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    label: Text(cat.name),
                    onSelected: (_) => setState(() => _categoryId = cat.id),
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _accountId,
              decoration: InputDecoration(
                labelText: _type == TransactionType.transfer
                    ? 'Desde cuenta'
                    : 'Cuenta / Billetera',
              ),
              items: widget.viewModel.accounts
                  .map(
                    (a) => DropdownMenuItem(
                      value: a.id,
                      child: Text(a.name),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _accountId = v);
              },
            ),
            if (_type == TransactionType.transfer) ...[
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _toAccountId,
                decoration: const InputDecoration(labelText: 'Hacia cuenta'),
                items: widget.viewModel.accounts
                    .map(
                      (a) => DropdownMenuItem(
                        value: a.id,
                        child: Text(a.name),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _toAccountId = v),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_rounded, size: 17),
                    label: Text(FinanceFormatters.formatShortDate(_date)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilterChip(
                    label: const Text('Recurrente'),
                    selected: _isRecurring,
                    onSelected: (v) => setState(() => _isRecurring = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(
                labelText: 'Nota (opcional)',
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _save,
                child: Text(
                  widget.existingTransaction != null
                      ? 'Guardar cambios'
                      : 'Guardar ${_type.label.toLowerCase()}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

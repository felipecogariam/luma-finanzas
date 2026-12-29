import 'package:flutter/services.dart';
import 'package:luma_finanzas/domain/models/finance_models.dart';
import 'package:luma_finanzas/ui/core/app_theme.dart';
import 'package:luma_finanzas/ui/core/formatters.dart';
import 'package:luma_finanzas/ui/features/app_shell/view_models/finance_view_model.dart';
import 'package:material_ui/material_ui.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key, required this.viewModel});

  final FinanceViewModel viewModel;

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  late final TextEditingController _apiKeyController;
  late final TextEditingController _nameController;
  final TextEditingController _converterController =
      TextEditingController(text: '100000');
  CurrencyCode _convertFrom = CurrencyCode.cop;
  CurrencyCode _convertTo = CurrencyCode.usd;
  bool _obscureKey = true;

  @override
  void initState() {
    super.initState();
    _apiKeyController =
        TextEditingController(text: widget.viewModel.geminiApiKey);
    _nameController = TextEditingController(text: widget.viewModel.userName);
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _nameController.dispose();
    _converterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final theme = Theme.of(context);
    final rawConvert = double.tryParse(
          _converterController.text.replaceAll('.', '').replaceAll(',', '.'),
        ) ??
        0;
    final convertedResult = _convertFrom.convertTo(rawConvert, _convertTo);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
      children: [
        Text(
          'Ajustes y Herramientas',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 14),

        // Gemini Vision AI Configuration
        Card(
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
                        color: LumaColors.violetAi.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        color: LumaColors.violetAi,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'IA Vision para Capturas (Gemini)',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            vm.hasGeminiApiKey
                                ? 'Activa · Lectura visual de capturas habilitada'
                                : 'Opcional · Actualmente usando analizador local offline',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: vm.hasGeminiApiKey
                                  ? LumaColors.income
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _apiKeyController,
                  obscureText: _obscureKey,
                  decoration: InputDecoration(
                    labelText: 'Gemini API Key (Google AI Studio)',
                    hintText: 'AIza...',
                    suffixIcon: IconButton(
                      onPressed: () =>
                          setState(() => _obscureKey = !_obscureKey),
                      icon: Icon(
                        _obscureKey
                            ? Icons.visibility_rounded
                            : Icons.visibility_off_rounded,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Se guarda solo en tu dispositivo.',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    FilledButton.tonal(
                      onPressed: () async {
                        await vm.setGeminiApiKey(_apiKeyController.text);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              vm.hasGeminiApiKey
                                  ? 'Gemini Vision IA activado para tus capturas.'
                                  : 'API Key borrada. Modo local activo.',
                            ),
                          ),
                        );
                      },
                      child: const Text('Guardar clave'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Profile, Theme & Primary Currency
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Perfil y moneda principal',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Tu nombre',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.tonal(
                      onPressed: () async {
                        await vm.setUserName(_nameController.text);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Nombre actualizado.')),
                        );
                      },
                      child: const Text('Aplicar'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Moneda principal de visualización',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: CurrencyCode.values
                      .map(
                        (c) => ChoiceChip(
                          label: Text('${c.code} (${c.symbol})'),
                          selected: vm.primaryCurrency == c,
                          onSelected: (_) => vm.setPrimaryCurrency(c),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Modo oscuro',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Descansa tu vista de noche'),
                  value: vm.darkMode,
                  onChanged: (_) => vm.toggleDarkMode(),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Modo privacidad (ocultar montos)',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Muestra •••••• en lugares públicos'),
                  value: vm.hideAmounts,
                  onChanged: (_) => vm.toggleHideAmounts(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Quick Multi-Currency Converter
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Conversor multi-moneda rápido',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _converterController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(labelText: 'Monto'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<CurrencyCode>(
                        initialValue: _convertFrom,
                        items: CurrencyCode.values
                            .map(
                              (c) => DropdownMenuItem(
                                value: c,
                                child: Text(c.code),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _convertFrom = v);
                        },
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(Icons.arrow_forward_rounded, size: 18),
                    ),
                    Expanded(
                      child: DropdownButtonFormField<CurrencyCode>(
                        initialValue: _convertTo,
                        items: CurrencyCode.values
                            .map(
                              (c) => DropdownMenuItem(
                                value: c,
                                child: Text(c.code),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _convertTo = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '= ${FinanceFormatters.formatAmount(convertedResult, _convertTo)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: LumaColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Accounts Manager
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Cuentas y billeteras',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () => _showAddAccountDialog(context, vm),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Agregar'),
                    ),
                  ],
                ),
                ...vm.accounts.map(
                  (acc) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: acc.color.withValues(alpha: 0.16),
                      child: Icon(acc.type.icon, color: acc.color, size: 19),
                    ),
                    title: Text(
                      acc.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text('${acc.institution} · ${acc.type.label}'),
                    trailing: Text(
                      FinanceFormatters.formatFromCop(
                        acc.balanceCop,
                        vm.primaryCurrency,
                        hideAmounts: vm.hideAmounts,
                      ),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color:
                            acc.balanceCop < 0 ? LumaColors.expense : null,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Export & Backup + Cloud Readiness
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Respaldo, exportación y nube',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.table_chart_rounded,
                      color: LumaColors.primary),
                  title: const Text('Exportar movimientos a CSV (Excel)'),
                  subtitle:
                      Text('${vm.transactions.length} movimientos listos'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showExportModal(
                    context,
                    title: 'Exportación CSV (Excel / Sheets)',
                    content: vm.exportCsv(),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.data_object_rounded,
                      color: LumaColors.violetAi),
                  title: const Text('Copia de seguridad completa (JSON)'),
                  subtitle: const Text('Cuentas, presupuestos, metas e historial'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showExportModal(
                    context,
                    title: 'Respaldo completo JSON',
                    content: vm.exportJson(),
                  ),
                ),
                const Divider(height: 1),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.cloud_done_rounded,
                      color: Color(0xFF3B82F6)),
                  title: Text('Almacenamiento local + listo para Firebase'),
                  subtitle: Text(
                    'Tus datos se guardan automáticamente en tu dispositivo sin registro obligatorio.',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.restart_alt_rounded,
                      color: LumaColors.warning),
                  title: const Text('Restaurar datos de ejemplo'),
                  onTap: () async {
                    await vm.resetDemoData();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Datos de ejemplo restaurados.'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showAddAccountDialog(
    BuildContext context,
    FinanceViewModel vm,
  ) async {
    final nameCtrl = TextEditingController();
    final instCtrl = TextEditingController();
    final balCtrl = TextEditingController(text: '0');
    AccountType type = AccountType.wallet;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Nueva cuenta o billetera'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  hintText: 'Ej: RappiPay, Banco de Bogotá',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: instCtrl,
                decoration: const InputDecoration(
                  labelText: 'Banco o app',
                  hintText: 'Ej: RappiPay, BBVA, Nequi',
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<AccountType>(
                initialValue: type,
                decoration: const InputDecoration(labelText: 'Tipo'),
                items: AccountType.values
                    .map((t) => DropdownMenuItem(value: t, child: Text(t.label)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => type = v);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: balCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Saldo inicial (COP)',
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
                if (nameCtrl.text.trim().isEmpty) return;
                final bal = double.tryParse(
                      balCtrl.text.replaceAll('.', '').trim(),
                    ) ??
                    0;
                await vm.addAccount(
                  FinanceAccount(
                    id: 'acc_${DateTime.now().microsecondsSinceEpoch}',
                    name: nameCtrl.text.trim(),
                    institution: instCtrl.text.trim().isEmpty
                        ? nameCtrl.text.trim()
                        : instCtrl.text.trim(),
                    type: type,
                    balanceCop: bal,
                    colorValue: 0xFF0EA57A,
                  ),
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showExportModal(
    BuildContext context, {
    required String title,
    required String content,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                FilledButton.icon(
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: content));
                    if (!ctx.mounted) return;
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(
                        content: Text('Copiado al portapapeles.'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 17),
                  label: const Text('Copiar'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 340),
              child: SingleChildScrollView(
                child: SelectableText(
                  content,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

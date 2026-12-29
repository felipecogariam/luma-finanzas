import 'package:flutter/services.dart';
import 'package:luma_finanzas/domain/models/finance_models.dart';
import 'package:luma_finanzas/ui/core/app_theme.dart';
import 'package:luma_finanzas/ui/core/formatters.dart';
import 'package:luma_finanzas/ui/features/app_shell/view_models/finance_view_model.dart';
import 'package:luma_finanzas/ui/features/onboarding/views/personal_setup_sheet.dart';
import 'package:luma_finanzas/ui/features/settings/views/account_editor_dialog.dart';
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

        // Personal 100% Real Data Setup Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                LumaColors.primary.withValues(alpha: 0.14),
                const Color(0xFF0043A9).withValues(alpha: 0.10),
              ],
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: LumaColors.primary.withValues(alpha: 0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.verified_user_rounded,
                    color: LumaColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      vm.isDemoData
                          ? 'Estás usando datos de ejemplo'
                          : 'Modo 100% Personal y Privado',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                vm.isDemoData
                    ? 'Borra los movimientos y bancos de demostración y configura TUS bancos reales (ej. Banco de Bogotá) con tus saldos reales.'
                    : 'Todos tus datos viven únicamente en tu dispositivo. Puedes reconfigurar tus cuentas desde cero cuando quieras.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => showPersonalSetupSheet(
                  context,
                  viewModel: vm,
                ),
                icon: const Icon(Icons.cleaning_services_rounded, size: 18),
                label: Text(
                  vm.isDemoData
                      ? 'Empezar desde cero con MIS datos reales'
                      : 'Reconfigurar mis bancos desde cero',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Accounts Manager (Full Edit, Primary, Delete, Add)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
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
                            'Mis cuentas y billeteras',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Toca cualquier cuenta para editar saldo, nombre o eliminar',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => showAccountEditorDialog(
                        context,
                        viewModel: vm,
                      ),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Agregar'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (int i = 0; i < vm.accounts.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    onTap: () => showAccountEditorDialog(
                      context,
                      viewModel: vm,
                      existingAccount: vm.accounts[i],
                    ),
                    leading: CircleAvatar(
                      backgroundColor:
                          vm.accounts[i].color.withValues(alpha: 0.16),
                      child: Icon(
                        vm.accounts[i].type.icon,
                        color: vm.accounts[i].color,
                        size: 19,
                      ),
                    ),
                    title: Row(
                      children: [
                        Flexible(
                          child: Text(
                            vm.accounts[i].name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (i == 0) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: LumaColors.primary.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Principal',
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
                    subtitle: Text(
                      '${vm.accounts[i].institution} · ${vm.accounts[i].type.label}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          FinanceFormatters.formatFromCop(
                            vm.accounts[i].balanceCop,
                            vm.primaryCurrency,
                            hideAmounts: vm.hideAmounts,
                          ),
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: vm.accounts[i].balanceCop < 0
                                ? LumaColors.expense
                                : null,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.edit_outlined, size: 16),
                      ],
                    ),
                  ),
                ],
              ],
            ),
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
                Text(
                  'Se guarda solo en tu dispositivo.',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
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
                    OutlinedButton.icon(
                      onPressed: () async {
                        await vm.setGeminiApiKey(_apiKeyController.text);
                        final res = await vm.testGeminiApiKey(
                          _apiKeyController.text,
                        );
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: res.success
                                ? LumaColors.income
                                : LumaColors.expense,
                            content: Text(res.message),
                          ),
                        );
                      },
                      icon: const Icon(Icons.wifi_tethering_rounded, size: 17),
                      label: const Text('Probar conexión'),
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

        // Export, Restore Backup & Privacy
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tus datos, respaldos y privacidad',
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
                  title: const Text('Exportar copia de seguridad (JSON)'),
                  subtitle:
                      const Text('Lleva tus datos a otro celular o computador'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showExportModal(
                    context,
                    title: 'Respaldo completo JSON',
                    content: vm.exportJson(),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.restore_rounded,
                      color: Color(0xFF0EA5E9)),
                  title: const Text('Importar copia de seguridad (JSON)'),
                  subtitle: const Text('Restaura un respaldo guardado'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showImportJsonDialog(context, vm),
                ),
                const Divider(height: 1),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.lock_rounded, color: LumaColors.income),
                  title: Text('100% tuyo · Almacenamiento local privado'),
                  subtitle: Text(
                    'Nadie más tiene acceso a tus cuentas ni saldos. Todo se guarda directamente en tu dispositivo.',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.restart_alt_rounded,
                      color: LumaColors.warning),
                  title: const Text('Cargar datos de ejemplo (demo)'),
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

  Future<void> _showImportJsonDialog(
    BuildContext context,
    FinanceViewModel vm,
  ) async {
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Importar respaldo JSON'),
        content: TextField(
          controller: ctrl,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: 'Pega aquí el contenido JSON de tu copia de seguridad...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              final ok = await vm.importJsonBackup(ctrl.text);
              if (!ctx.mounted) return;
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: ok ? LumaColors.income : LumaColors.expense,
                  content: Text(
                    ok
                        ? '¡Respaldo restaurado con éxito!'
                        : 'El texto JSON no es válido.',
                  ),
                ),
              );
            },
            child: const Text('Restaurar'),
          ),
        ],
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

import 'package:luma_finanzas/data/services/screenshot_ai_service.dart';
import 'package:luma_finanzas/domain/models/finance_models.dart';
import 'package:luma_finanzas/ui/core/app_theme.dart';
import 'package:luma_finanzas/ui/features/app_shell/view_models/finance_view_model.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showPersonalSetupSheet(
  BuildContext context, {
  required FinanceViewModel viewModel,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _PersonalSetupSheet(viewModel: viewModel),
  );
}

class _PersonalSetupSheet extends StatefulWidget {
  const _PersonalSetupSheet({required this.viewModel});

  final FinanceViewModel viewModel;

  @override
  State<_PersonalSetupSheet> createState() => _PersonalSetupSheetState();
}

class _PersonalSetupSheetState extends State<_PersonalSetupSheet> {
  late final TextEditingController _nameController;
  late CurrencyCode _currency;

  static const List<String> _selectableBanks = [
    'Banco de Bogotá',
    'Nequi',
    'Bancolombia',
    'Daviplata',
    'Davivienda',
    'Nu Colombia',
    'BBVA',
    'Banco de Occidente',
    'Banco Popular',
    'Banco AV Villas',
    'Scotiabank Colpatria',
    'Itaú',
    'Banco Caja Social',
    'Banco Agrario',
    'Lulo Bank',
    'RappiPay',
    'Ualá',
    'Dale!',
    'Movii',
    'Banco Falabella',
    'Efectivo',
  ];

  final List<String> _selectedBanks = ['Banco de Bogotá', 'Nequi', 'Efectivo'];
  String _primaryBank = 'Banco de Bogotá';
  final Map<String, TextEditingController> _balanceControllers = {};
  final TextEditingController _customBankController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.viewModel.userName);
    _currency = widget.viewModel.primaryCurrency;
    for (final b in _selectedBanks) {
      _balanceControllers[b] = TextEditingController(text: '0');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _customBankController.dispose();
    for (final ctrl in _balanceControllers.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  void _toggleBank(String bankName) {
    setState(() {
      if (_selectedBanks.contains(bankName)) {
        if (_selectedBanks.length == 1) return;
        _selectedBanks.remove(bankName);
        if (_primaryBank == bankName) {
          _primaryBank = _selectedBanks.first;
        }
      } else {
        _selectedBanks.add(bankName);
        _balanceControllers.putIfAbsent(
          bankName,
          () => TextEditingController(text: '0'),
        );
      }
    });
  }

  void _addCustomBank() {
    final name = _customBankController.text.trim();
    if (name.isEmpty) return;
    setState(() {
      if (!_selectedBanks.contains(name)) {
        _selectedBanks.add(name);
      }
      _balanceControllers.putIfAbsent(
        name,
        () => TextEditingController(text: '0'),
      );
      _customBankController.clear();
    });
  }

  Future<void> _finishSetup() async {
    if (_selectedBanks.isEmpty) return;

    // Order primary bank first
    final ordered = [
      _primaryBank,
      ..._selectedBanks.where((b) => b != _primaryBank),
    ];

    final accounts = <FinanceAccount>[];
    final nowMicros = DateTime.now().microsecondsSinceEpoch;

    for (int i = 0; i < ordered.length; i++) {
      final bankName = ordered[i];
      final rawBal = _balanceControllers[bankName]?.text ?? '0';
      final parsedBal = double.tryParse(
            rawBal.replaceAll('.', '').replaceAll(',', '.').trim(),
          ) ??
          0;
      final balanceCop = _currency.convertTo(parsedBal, CurrencyCode.cop);
      final preset = ColombianBankCatalog.findByNameOrAlias(bankName);
      final isCash = bankName.toLowerCase() == 'efectivo';

      accounts.add(
        FinanceAccount(
          id: 'acc_user_${nowMicros}_$i',
          name: bankName,
          institution: bankName,
          type: isCash
              ? AccountType.cash
              : (preset?.defaultAccountType ?? AccountType.bank),
          balanceCop: balanceCop,
          colorValue: isCash
              ? 0xFF0EA57A
              : (preset?.colorValue ?? 0xFF0043A9),
        ),
      );
    }

    await widget.viewModel.startFreshWithUserSetup(
      userName: _nameController.text.trim().isEmpty
          ? widget.viewModel.userName
          : _nameController.text.trim(),
      currency: _currency,
      accounts: accounts,
    );

    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: LumaColors.income,
        content: Text(
          '¡Listo! Tus finanzas son 100% tuyas · Cuenta principal: $_primaryBank.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      minChildSize: 0.6,
      maxChildSize: 0.96,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: LumaColors.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.verified_user_rounded,
                        color: LumaColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Empieza con TUS finanzas reales',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'Borra los datos de ejemplo y guarda 100% tu info en tu dispositivo.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  children: [
                    // Step 1: Name & Currency
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '1. Tu perfil y moneda',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _nameController,
                              decoration: const InputDecoration(
                                labelText: 'Tu nombre',
                                prefixIcon: Icon(Icons.person_outline_rounded),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              children: CurrencyCode.values
                                  .map(
                                    (c) => ChoiceChip(
                                      label: Text('${c.code} (${c.symbol})'),
                                      selected: _currency == c,
                                      onSelected: (_) =>
                                          setState(() => _currency = c),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Step 2: Select your real banks & wallets
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '2. Selecciona TUS bancos y billeteras',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Solo aparecerán las cuentas que tú elijas aquí.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 7,
                              runSpacing: 7,
                              children: _selectableBanks.map((bank) {
                                final selected = _selectedBanks.contains(bank);
                                return FilterChip(
                                  label: Text(bank),
                                  selected: selected,
                                  onSelected: (_) => _toggleBank(bank),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _customBankController,
                                    decoration: const InputDecoration(
                                      hintText: '¿Otro banco o tarjeta?',
                                    ),
                                    onSubmitted: (_) => _addCustomBank(),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                FilledButton.tonal(
                                  onPressed: _addCustomBank,
                                  child: const Text('+ Agregar'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Step 3: Set primary bank & real balances
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '3. Tu saldo real actual y banco principal',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              r'Toca la estrella ⭐ para marcar tu banco principal. Puedes dejar $0 y ajustarlo luego.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ..._selectedBanks.map((bank) {
                              final isPrimary = _primaryBank == bank;
                              final ctrl = _balanceControllers.putIfAbsent(
                                bank,
                                () => TextEditingController(text: '0'),
                              );
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  children: [
                                    IconButton(
                                      tooltip: 'Marcar como banco principal',
                                      onPressed: () =>
                                          setState(() => _primaryBank = bank),
                                      icon: Icon(
                                        isPrimary
                                            ? Icons.star_rounded
                                            : Icons.star_border_rounded,
                                        color: isPrimary
                                            ? LumaColors.warning
                                            : theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    Expanded(
                                      flex: 3,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            bank,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          if (isPrimary)
                                            const Text(
                                              'Banco principal',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: LumaColors.primary,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      flex: 3,
                                      child: TextField(
                                        controller: ctrl,
                                        keyboardType: const TextInputType
                                            .numberWithOptions(
                                          decimal: true,
                                          signed: true,
                                        ),
                                        decoration: InputDecoration(
                                          labelText: 'Saldo',
                                          prefixText: '${_currency.symbol} ',
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Privacy assurance note
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: LumaColors.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.lock_outline_rounded,
                            color: LumaColors.primary,
                            size: 20,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Tu información es 100% privada y se guarda solo en tu dispositivo. Conservaremos tu Gemini API Key.',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _finishSetup,
                        icon: const Icon(Icons.rocket_launch_rounded),
                        label: const Text('Empezar con MIS datos reales'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

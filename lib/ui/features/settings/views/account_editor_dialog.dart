import 'package:luma_finanzas/data/services/screenshot_ai_service.dart';
import 'package:luma_finanzas/domain/models/finance_models.dart';
import 'package:luma_finanzas/ui/core/app_theme.dart';
import 'package:luma_finanzas/ui/features/app_shell/view_models/finance_view_model.dart';
import 'package:material_ui/material_ui.dart';

/// Shows an add/edit dialog for any bank account or digital wallet,
/// including balance adjustment, primary account toggle, and deletion.
Future<void> showAccountEditorDialog(
  BuildContext context, {
  required FinanceViewModel viewModel,
  FinanceAccount? existingAccount,
}) async {
  final isEditing = existingAccount != null;
  final nameCtrl = TextEditingController(text: existingAccount?.name ?? '');
  final instCtrl =
      TextEditingController(text: existingAccount?.institution ?? '');
  final balCtrl = TextEditingController(
    text: existingAccount != null
        ? existingAccount.balanceCop.toStringAsFixed(0)
        : '0',
  );
  final lastFourCtrl =
      TextEditingController(text: existingAccount?.lastFourDigits ?? '');
  AccountType type = existingAccount?.type ?? AccountType.bank;
  int selectedColorValue = existingAccount?.colorValue ?? 0xFF0043A9;
  bool makePrimary =
      isEditing && viewModel.accounts.firstOrNull?.id == existingAccount.id;

  const quickBanks = [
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
    'Lulo Bank',
    'RappiPay',
    'Ualá',
    'Efectivo',
  ];

  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        title: Text(
          isEditing ? 'Editar cuenta' : 'Nueva cuenta o billetera',
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isEditing) ...[
                Text(
                  'Selección rápida de banco:',
                  style: Theme.of(ctx).textTheme.labelMedium,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: quickBanks.map((bankName) {
                    final preset =
                        ColombianBankCatalog.findByNameOrAlias(bankName);
                    return ActionChip(
                      label:
                          Text(bankName, style: const TextStyle(fontSize: 12)),
                      onPressed: () {
                        setDialogState(() {
                          nameCtrl.text = bankName;
                          instCtrl.text = bankName;
                          if (bankName == 'Efectivo') {
                            type = AccountType.cash;
                            selectedColorValue = 0xFF0EA57A;
                          } else if (preset != null) {
                            type = preset.defaultAccountType;
                            selectedColorValue = preset.colorValue;
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nombre de la cuenta',
                  hintText: 'Ej: Banco de Bogotá Ahorros',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: instCtrl,
                decoration: const InputDecoration(
                  labelText: 'Banco o billetera',
                  hintText: 'Ej: Banco de Bogotá, Nequi, Davivienda',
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
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Saldo real actual (COP)',
                  prefixText: r'$ ',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: lastFourCtrl,
                maxLength: 4,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Últimos 4 dígitos (opcional)',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 6),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: makePrimary,
                title: const Text(
                  'Marcar como cuenta principal',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                ),
                onChanged: (v) =>
                    setDialogState(() => makePrimary = v ?? false),
              ),
            ],
          ),
        ),
        actions: [
          if (isEditing && viewModel.accounts.length > 1)
            TextButton(
              onPressed: () async {
                await viewModel.deleteAccount(existingAccount.id);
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
              if (nameCtrl.text.trim().isEmpty) return;
              final bal = double.tryParse(
                    balCtrl.text.replaceAll('.', '').replaceAll(',', '.').trim(),
                  ) ??
                  0;
              final inst = instCtrl.text.trim().isEmpty
                  ? nameCtrl.text.trim()
                  : instCtrl.text.trim();
              final matchedColor =
                  ColombianBankCatalog.findByNameOrAlias(inst)?.colorValue ??
                      selectedColorValue;
              final last4 = lastFourCtrl.text.trim().isEmpty
                  ? null
                  : lastFourCtrl.text.trim();

              if (isEditing) {
                final updated = existingAccount.copyWith(
                  name: nameCtrl.text.trim(),
                  institution: inst,
                  type: type,
                  balanceCop: bal,
                  colorValue: matchedColor,
                  lastFourDigits: last4,
                );
                await viewModel.updateAccount(updated);
                if (makePrimary) {
                  await viewModel.setPrimaryAccount(updated.id);
                }
              } else {
                final created = FinanceAccount(
                  id: 'acc_${DateTime.now().microsecondsSinceEpoch}',
                  name: nameCtrl.text.trim(),
                  institution: inst,
                  type: type,
                  balanceCop: bal,
                  colorValue: matchedColor,
                  lastFourDigits: last4,
                );
                await viewModel.addAccount(created);
                if (makePrimary) {
                  await viewModel.setPrimaryAccount(created.id);
                }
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

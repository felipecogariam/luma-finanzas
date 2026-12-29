import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:luma_finanzas/data/services/screenshot_ai_service.dart';
import 'package:luma_finanzas/domain/models/finance_models.dart';
import 'package:luma_finanzas/ui/core/app_theme.dart';
import 'package:luma_finanzas/ui/core/formatters.dart';
import 'package:luma_finanzas/ui/features/app_shell/view_models/finance_view_model.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showScreenshotScannerSheet(
  BuildContext context, {
  required FinanceViewModel viewModel,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _ScreenshotScannerSheet(viewModel: viewModel),
  );
}

class _ScreenshotScannerSheet extends StatefulWidget {
  const _ScreenshotScannerSheet({required this.viewModel});

  final FinanceViewModel viewModel;

  @override
  State<_ScreenshotScannerSheet> createState() =>
      _ScreenshotScannerSheetState();
}

class _ScreenshotScannerSheetState extends State<_ScreenshotScannerSheet> {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _pasteController = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  Uint8List? _selectedImageBytes;
  SampleScreenshotPreset? _selectedSample;
  bool _isAnalyzing = false;
  String? _statusMessage;
  bool _usedGemini = false;

  List<ScannedTransactionCandidate> _candidates = const [];
  int _activeIndex = 0;

  TransactionType _editType = TransactionType.expense;
  CurrencyCode _editCurrency = CurrencyCode.cop;
  String _editCategoryId = 'alimentacion';
  String _editAccountId = 'acc_nequi';
  String? _detectedBankName;
  bool _bankHasExistingAccount = true;

  @override
  void initState() {
    super.initState();
    if (widget.viewModel.accounts.isNotEmpty) {
      _editAccountId = widget.viewModel.accounts.first.id;
    }
  }

  @override
  void dispose() {
    _pasteController.dispose();
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _loadCandidateIntoForm(int index) {
    if (index < 0 || index >= _candidates.length) return;
    final c = _candidates[index];
    _activeIndex = index;
    _titleController.text = c.title;
    _amountController.text = c.amount > 0
        ? (c.currency == CurrencyCode.cop
            ? c.amount.toStringAsFixed(0)
            : c.amount.toStringAsFixed(2))
        : '';
    _noteController.text = c.note ?? '';
    _editType = c.type;
    _editCurrency = c.currency;
    _editCategoryId = c.categoryId;
    _detectedBankName = c.bankSource;
    _bankHasExistingAccount = c.suggestedAccountId != null;
    _editAccountId = c.suggestedAccountId ??
        (widget.viewModel.accounts.isNotEmpty
            ? widget.viewModel.accounts.first.id
            : '');
  }

  Future<void> _createAndSelectDetectedBankAccount() async {
    final bank = _detectedBankName?.trim();
    if (bank == null || bank.isEmpty) return;
    final created = await widget.viewModel.ensureAccountForBank(bank);
    if (!mounted) return;
    setState(() {
      _editAccountId = created.id;
      _bankHasExistingAccount = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Cuenta "${created.name}" creada y seleccionada.'),
      ),
    );
  }

  Future<void> _pickScreenshot(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 88,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      final mime = ScreenshotAiService.detectMimeType(bytes, file.name);

      setState(() {
        _selectedImageBytes = bytes;
        _selectedSample = null;
        _isAnalyzing = true;
        _statusMessage = null;
      });

      final result = await widget.viewModel.scanScreenshotImage(
        imageBytes: bytes,
        mimeType: mime,
        fileName: file.name,
        additionalContextText: _pasteController.text,
      );

      if (!mounted) return;
      setState(() {
        _isAnalyzing = false;
        _candidates = result.candidates;
        _usedGemini = result.usedGemini;
        _statusMessage = result.infoMessage;
        if (_candidates.isNotEmpty) {
          _loadCandidateIntoForm(0);
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isAnalyzing = false;
        _statusMessage =
            'No pudimos abrir la imagen. Intenta elegir otra captura o pega el texto del comprobante.';
      });
    }
  }

  void _analyzePastedText() {
    final text = _pasteController.text.trim();
    if (text.isEmpty) return;
    final result = widget.viewModel.scanReceiptText(text);
    setState(() {
      _selectedSample = null;
      _candidates = result.candidates;
      _usedGemini = false;
      _statusMessage =
          'Analizamos el texto del comprobante al instante. Revisa y confirma abajo.';
      if (_candidates.isNotEmpty) {
        _loadCandidateIntoForm(0);
      }
    });
  }

  Future<void> _trySamplePreset(SampleScreenshotPreset preset) async {
    setState(() {
      _selectedImageBytes = null;
      _selectedSample = preset;
      _isAnalyzing = true;
      _statusMessage = null;
    });

    await Future<void>.delayed(const Duration(milliseconds: 520));
    final result = widget.viewModel.scanReceiptText(preset.simulatedOcrText);
    if (!mounted) return;
    setState(() {
      _isAnalyzing = false;
      _candidates = result.candidates;
      _usedGemini = false;
      _statusMessage =
          '¡Captura de ${preset.bankName} identificada automáticamente!';
      if (_candidates.isNotEmpty) {
        _loadCandidateIntoForm(0);
      }
    });
  }

  Future<void> _confirmAndSave() async {
    final parsedAmount = double.tryParse(
          _amountController.text.replaceAll('.', '').replaceAll(',', '.'),
        ) ??
        double.tryParse(_amountController.text.replaceAll(',', '')) ??
        0;
    if (parsedAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingresa un monto válido mayor a 0 para guardar.'),
        ),
      );
      return;
    }

    final activeCandidate =
        _candidates.isNotEmpty ? _candidates[_activeIndex] : null;
    final tx = FinanceTransaction(
      id: 'tx_scan_${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim().isEmpty
          ? FinanceCategories.byId(_editCategoryId).name
          : _titleController.text.trim(),
      amount: parsedAmount,
      currency: _editCurrency,
      type: _editType,
      categoryId: _editCategoryId,
      accountId: _editAccountId,
      date: activeCandidate?.date ?? DateTime.now(),
      merchant: activeCandidate?.merchant,
      bankSource: activeCandidate?.bankSource,
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      fromScreenshot: true,
      aiConfidence: activeCandidate?.confidence ?? 0.9,
      aiReason: activeCandidate?.reason,
    );

    await widget.viewModel.addTransaction(tx);
    if (!mounted) return;

    if (_candidates.length > 1) {
      final remaining = List<ScannedTransactionCandidate>.from(_candidates)
        ..removeAt(_activeIndex);
      setState(() {
        _candidates = remaining;
        _loadCandidateIntoForm(0);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Movimiento guardado. Quedan ${remaining.length} por confirmar.',
          ),
        ),
      );
      return;
    }

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _editType == TransactionType.income
              ? '¡Ingreso guardado desde captura!'
              : '¡Gasto guardado desde captura!',
        ),
        backgroundColor: _editType == TransactionType.income
            ? LumaColors.income
            : LumaColors.indigo,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeCandidate =
        _candidates.isNotEmpty ? _candidates[_activeIndex] : null;
    final isDuplicate = activeCandidate != null &&
        widget.viewModel.hasPotentialDuplicate(activeCandidate);

    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      minChildSize: 0.55,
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
                        gradient: const LinearGradient(
                          colors: [LumaColors.violetAi, LumaColors.primary],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.document_scanner_rounded,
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
                            'Escáner Inteligente de Capturas',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Row(
                            children: [
                              Icon(
                                widget.viewModel.hasGeminiApiKey
                                    ? Icons.auto_awesome_rounded
                                    : Icons.offline_bolt_rounded,
                                size: 13,
                                color: widget.viewModel.hasGeminiApiKey
                                    ? LumaColors.violetAi
                                    : LumaColors.primary,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  widget.viewModel.hasGeminiApiKey
                                      ? 'Gemini Vision IA activo · Detecta gastos e ingresos'
                                      : 'Modo local activo · Configura Gemini IA en Ajustes',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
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
                    // Upload / Camera action cards
                    Row(
                      children: [
                        Expanded(
                          child: _ScannerSourceButton(
                            icon: Icons.photo_library_rounded,
                            title: 'Subir Captura',
                            subtitle: 'Galería o screenshot',
                            color: LumaColors.violetAi,
                            onTap: () => _pickScreenshot(ImageSource.gallery),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _ScannerSourceButton(
                            icon: Icons.camera_alt_rounded,
                            title: 'Foto de Recibo',
                            subtitle: 'Factura o datáfono',
                            color: LumaColors.primary,
                            onTap: () => _pickScreenshot(ImageSource.camera),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Instant Colombian/Latam interactive samples
                    Text(
                      'Prueba al instante con capturas reales de ejemplo',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 108,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: ScreenshotAiService.samplePresets.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (context, i) {
                          final preset = ScreenshotAiService.samplePresets[i];
                          final isSelected = _selectedSample?.id == preset.id;
                          return InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => _trySamplePreset(preset),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 168,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Color(preset.headerColorValue),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.transparent,
                                  width: 2.2,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          preset.bankName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: Color(preset.accentColorValue),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    preset.headline,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.85),
                                      fontSize: 11,
                                    ),
                                  ),
                                  Text(
                                    preset.amountDisplay,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Paste SMS / bank notification box
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'O pega un SMS / notificación bancaria',
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _pasteController,
                              maxLines: 2,
                              decoration: const InputDecoration(
                                hintText:
                                    'Ej: "Bancolombia: Recibiste \$450.000 de Carlos..." o "Nequi: Pagaste \$32.000 en Rappi"',
                              ),
                            ),
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.centerRight,
                              child: FilledButton.tonalIcon(
                                onPressed: _analyzePastedText,
                                icon: const Icon(Icons.auto_awesome_rounded,
                                    size: 18),
                                label: const Text('Identificar texto'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    if (_isAnalyzing) ...[
                      const SizedBox(height: 20),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              const CircularProgressIndicator(),
                              const SizedBox(height: 14),
                              Text(
                                'Leyendo comprobante y clasificando ingreso/gasto...',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],

                    // Preview of selected real screenshot or sample mockup
                    if (!_isAnalyzing && _selectedImageBytes != null) ...[
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 220),
                          child: Image.memory(
                            _selectedImageBytes!,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ] else if (!_isAnalyzing && _selectedSample != null) ...[
                      const SizedBox(height: 16),
                      _SampleReceiptPreviewCard(preset: _selectedSample!),
                    ],

                    if (!_isAnalyzing && _statusMessage != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: (_usedGemini
                                  ? LumaColors.violetAi
                                  : LumaColors.primary)
                              .withValues(alpha: isDark ? 0.18 : 0.10),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _usedGemini
                                  ? Icons.auto_awesome_rounded
                                  : Icons.info_outline_rounded,
                              size: 18,
                              color: _usedGemini
                                  ? LumaColors.violetAi
                                  : LumaColors.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _statusMessage!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Review & confirm detected candidate
                    if (!_isAnalyzing && activeCandidate != null) ...[
                      const SizedBox(height: 16),
                      if (_candidates.length > 1) ...[
                        Wrap(
                          spacing: 8,
                          children: [
                            for (int i = 0; i < _candidates.length; i++)
                              ChoiceChip(
                                label: Text('Movimiento ${i + 1}'),
                                selected: i == _activeIndex,
                                onSelected: (_) =>
                                    setState(() => _loadCandidateIntoForm(i)),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                      ],
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: (_editType ==
                                                  TransactionType.income
                                              ? LumaColors.income
                                              : LumaColors.expense)
                                          .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      _editType == TransactionType.income
                                          ? '↑ INGRESO DETECTADO'
                                          : '↓ GASTO DETECTADO',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 11,
                                        color:
                                            _editType == TransactionType.income
                                                ? LumaColors.income
                                                : LumaColors.expense,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    'Confianza ${(activeCandidate.confidence * 100).round()}%',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: LumaColors.violetAi,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                activeCandidate.reason,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              if (isDuplicate) ...[
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: LumaColors.warning
                                        .withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Row(
                                    children: [
                                      Icon(
                                        Icons.warning_amber_rounded,
                                        size: 18,
                                        color: LumaColors.warning,
                                      ),
                                      SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Posible duplicado: ya tienes un movimiento igual hoy.',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: 14),
                              // Type switcher
                              SegmentedButton<TransactionType>(
                                segments: const [
                                  ButtonSegment(
                                    value: TransactionType.expense,
                                    label: Text('Gasto'),
                                    icon: Icon(Icons.arrow_downward_rounded),
                                  ),
                                  ButtonSegment(
                                    value: TransactionType.income,
                                    label: Text('Ingreso'),
                                    icon: Icon(Icons.arrow_upward_rounded),
                                  ),
                                ],
                                selected: {_editType},
                                onSelectionChanged: (set) {
                                  final next = set.first;
                                  setState(() {
                                    _editType = next;
                                    final validCats =
                                        next == TransactionType.income
                                            ? FinanceCategories.incomeCategories
                                            : FinanceCategories
                                                .expenseCategories;
                                    if (!validCats
                                        .any((c) => c.id == _editCategoryId)) {
                                      _editCategoryId = validCats.first.id;
                                    }
                                  });
                                },
                              ),
                              const SizedBox(height: 14),
                              TextField(
                                controller: _titleController,
                                decoration: const InputDecoration(
                                  labelText: 'Descripción / Comercio',
                                  prefixIcon: Icon(Icons.storefront_rounded),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: TextField(
                                      controller: _amountController,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      decoration: InputDecoration(
                                        labelText: 'Monto',
                                        prefixText: '${_editCurrency.symbol} ',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    flex: 2,
                                    child: DropdownButtonFormField<CurrencyCode>(
                                      initialValue: _editCurrency,
                                      decoration: const InputDecoration(
                                        labelText: 'Moneda',
                                      ),
                                      items: CurrencyCode.values
                                          .map(
                                            (c) => DropdownMenuItem(
                                              value: c,
                                              child: Text(c.code),
                                            ),
                                          )
                                          .toList(),
                                      onChanged: (v) {
                                        if (v != null) {
                                          setState(() => _editCurrency = v);
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              DropdownButtonFormField<String>(
                                initialValue: _editCategoryId,
                                decoration: const InputDecoration(
                                  labelText: 'Categoría',
                                ),
                                items: (_editType == TransactionType.income
                                        ? FinanceCategories.incomeCategories
                                        : FinanceCategories.expenseCategories)
                                    .map(
                                      (c) => DropdownMenuItem(
                                        value: c.id,
                                        child: Row(
                                          children: [
                                            Icon(c.icon,
                                                size: 18, color: c.color),
                                            const SizedBox(width: 8),
                                            Text(c.name),
                                          ],
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() => _editCategoryId = v);
                                  }
                                },
                              ),
                              const SizedBox(height: 12),
                              if (_detectedBankName != null &&
                                  _detectedBankName!.isNotEmpty) ...[
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(11),
                                  decoration: BoxDecoration(
                                    color: (ColombianBankCatalog.findByNameOrAlias(
                                                    _detectedBankName)
                                                ?.colorValue !=
                                            null
                                        ? Color(
                                            ColombianBankCatalog.findByNameOrAlias(
                                                    _detectedBankName)!
                                                .colorValue,
                                          )
                                        : LumaColors.primary)
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.account_balance_rounded,
                                            size: 17,
                                            color: LumaColors.primary,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              'Banco detectado: $_detectedBankName',
                                              style: theme.textTheme.labelLarge
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (!_bankHasExistingAccount) ...[
                                        const SizedBox(height: 8),
                                        FilledButton.tonalIcon(
                                          onPressed:
                                              _createAndSelectDetectedBankAccount,
                                          icon: const Icon(
                                            Icons.add_card_rounded,
                                            size: 17,
                                          ),
                                          label: Text(
                                            'Crear cuenta $_detectedBankName',
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                              DropdownButtonFormField<String>(
                                key: ValueKey(
                                  '${_editAccountId}_${widget.viewModel.accounts.length}',
                                ),
                                initialValue: _editAccountId,
                                decoration: const InputDecoration(
                                  labelText: 'Cuenta / Billetera',
                                ),
                                items: widget.viewModel.accounts
                                    .map(
                                      (a) => DropdownMenuItem(
                                        value: a.id,
                                        child: Text(
                                          '${a.name} (${FinanceFormatters.formatFromCop(a.balanceCop, widget.viewModel.primaryCurrency, hideAmounts: widget.viewModel.hideAmounts, compact: true)})',
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() => _editAccountId = v);
                                  }
                                },
                              ),
                              const SizedBox(height: 12),
                              TextField(
                                controller: _noteController,
                                decoration: const InputDecoration(
                                  labelText: 'Nota o referencia (opcional)',
                                ),
                              ),
                              const SizedBox(height: 18),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  onPressed: _confirmAndSave,
                                  icon: const Icon(Icons.check_circle_rounded),
                                  label: Text(
                                    _editType == TransactionType.income
                                        ? 'Confirmar y Guardar Ingreso'
                                        : 'Confirmar y Guardar Gasto',
                                  ),
                                ),
                              ),
                            ],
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
      },
    );
  }
}

class _ScannerSourceButton extends StatelessWidget {
  const _ScannerSourceButton({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.11),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.28)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SampleReceiptPreviewCard extends StatelessWidget {
  const _SampleReceiptPreviewCard({required this.preset});

  final SampleScreenshotPreset preset;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(preset.headerColorValue),
            Color(preset.headerColorValue).withValues(alpha: 0.86),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Color(preset.accentColorValue),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  preset.bankName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
              const Spacer(),
              const Text(
                'Vista previa captura',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            preset.headline,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            preset.amountDisplay,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          ...preset.details.entries.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    e.key,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  Text(
                    e.value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:luma_finanzas/domain/models/finance_models.dart';

class BankPreset {
  const BankPreset({
    required this.name,
    required this.aliases,
    required this.colorValue,
    required this.defaultAccountType,
  });

  final String name;
  final List<String> aliases;
  final int colorValue;
  final AccountType defaultAccountType;
}

class ColombianBankCatalog {
  static const List<BankPreset> banks = [
    BankPreset(
      name: 'Banco de Bogotá',
      aliases: [
        'banco de bogotá',
        'banco de bogota',
        'b. bogotá',
        'b. bogota',
        'bco bogotá',
        'bco bogota',
        'bco. bogotá',
        'bco. bogota',
        'bco de bogota',
        'bancodebogota',
        'bancobogota',
        'bdb',
      ],
      colorValue: 0xFF0043A9,
      defaultAccountType: AccountType.bank,
    ),
    BankPreset(
      name: 'Bancolombia',
      aliases: ['bancolombia', 'bcolombia', 'a la mano', 'bancolombia a la mano'],
      colorValue: 0xFFFDDA24,
      defaultAccountType: AccountType.bank,
    ),
    BankPreset(
      name: 'Nequi',
      aliases: ['nequi'],
      colorValue: 0xFFDA0081,
      defaultAccountType: AccountType.wallet,
    ),
    BankPreset(
      name: 'Davivienda',
      aliases: ['davivienda', 'bco davivienda'],
      colorValue: 0xFFED1C24,
      defaultAccountType: AccountType.bank,
    ),
    BankPreset(
      name: 'Daviplata',
      aliases: ['daviplata'],
      colorValue: 0xFFE11D48,
      defaultAccountType: AccountType.wallet,
    ),
    BankPreset(
      name: 'Nu Colombia',
      aliases: ['nu colombia', 'nubank', 'cuenta nu', 'cajita nu', 'tarjeta nu'],
      colorValue: 0xFF820AD1,
      defaultAccountType: AccountType.savings,
    ),
    BankPreset(
      name: 'BBVA',
      aliases: ['bbva', 'bbva colombia', 'bbva net'],
      colorValue: 0xFF004481,
      defaultAccountType: AccountType.bank,
    ),
    BankPreset(
      name: 'Banco de Occidente',
      aliases: ['banco de occidente', 'bco occidente', 'occidente'],
      colorValue: 0xFF005DAA,
      defaultAccountType: AccountType.bank,
    ),
    BankPreset(
      name: 'Banco Popular',
      aliases: ['banco popular', 'bco popular'],
      colorValue: 0xFF00843D,
      defaultAccountType: AccountType.bank,
    ),
    BankPreset(
      name: 'Banco AV Villas',
      aliases: ['av villas', 'avvillas', 'banco av villas'],
      colorValue: 0xFFE30613,
      defaultAccountType: AccountType.bank,
    ),
    BankPreset(
      name: 'Scotiabank Colpatria',
      aliases: ['scotiabank', 'colpatria', 'scotiabank colpatria'],
      colorValue: 0xFFEC111A,
      defaultAccountType: AccountType.bank,
    ),
    BankPreset(
      name: 'Itaú',
      aliases: ['itaú', 'itau', 'banco itau', 'banco itaú'],
      colorValue: 0xFFFF6200,
      defaultAccountType: AccountType.bank,
    ),
    BankPreset(
      name: 'Banco Caja Social',
      aliases: ['caja social', 'banco caja social', 'bcs'],
      colorValue: 0xFF0066B3,
      defaultAccountType: AccountType.bank,
    ),
    BankPreset(
      name: 'Banco Agrario',
      aliases: ['banco agrario', 'agrario'],
      colorValue: 0xFF15803D,
      defaultAccountType: AccountType.bank,
    ),
    BankPreset(
      name: 'Lulo Bank',
      aliases: ['lulo bank', 'lulobank', 'lulo'],
      colorValue: 0xFF10B981,
      defaultAccountType: AccountType.bank,
    ),
    BankPreset(
      name: 'RappiPay',
      aliases: ['rappipay', 'rappi cuenta', 'rappicard'],
      colorValue: 0xFFFF441F,
      defaultAccountType: AccountType.wallet,
    ),
    BankPreset(
      name: 'Ualá',
      aliases: ['ualá', 'uala'],
      colorValue: 0xFF2563EB,
      defaultAccountType: AccountType.wallet,
    ),
    BankPreset(
      name: 'Dale!',
      aliases: ['dale!', 'billetera dale', 'dale aval'],
      colorValue: 0xFF7C3AED,
      defaultAccountType: AccountType.wallet,
    ),
    BankPreset(
      name: 'Movii',
      aliases: ['movii'],
      colorValue: 0xFFE11D48,
      defaultAccountType: AccountType.wallet,
    ),
    BankPreset(
      name: 'Banco Falabella',
      aliases: ['falabella', 'banco falabella', 'cmr'],
      colorValue: 0xFF65A30D,
      defaultAccountType: AccountType.bank,
    ),
    BankPreset(
      name: 'Pibank',
      aliases: ['pibank'],
      colorValue: 0xFF0EA5E9,
      defaultAccountType: AccountType.savings,
    ),
    BankPreset(
      name: 'Bancoomeva',
      aliases: ['bancoomeva', 'coomeva'],
      colorValue: 0xFF059669,
      defaultAccountType: AccountType.bank,
    ),
    BankPreset(
      name: 'Banco Finandina',
      aliases: ['finandina', 'banco finandina'],
      colorValue: 0xFF0284C7,
      defaultAccountType: AccountType.bank,
    ),
    BankPreset(
      name: 'Ban100',
      aliases: ['ban100'],
      colorValue: 0xFF1D4ED8,
      defaultAccountType: AccountType.bank,
    ),
    BankPreset(
      name: 'Bold',
      aliases: ['bold'],
      colorValue: 0xFF1E293B,
      defaultAccountType: AccountType.wallet,
    ),
    BankPreset(
      name: 'Mercado Pago',
      aliases: ['mercado pago', 'mercadopago'],
      colorValue: 0xFF009EE3,
      defaultAccountType: AccountType.wallet,
    ),
    BankPreset(
      name: 'PayPal',
      aliases: ['paypal'],
      colorValue: 0xFF003087,
      defaultAccountType: AccountType.wallet,
    ),
    BankPreset(
      name: 'Wise',
      aliases: ['wise', 'transferwise'],
      colorValue: 0xFF9FE870,
      defaultAccountType: AccountType.wallet,
    ),
    BankPreset(
      name: 'Grupo Aval / Aval Pay',
      aliases: ['grupo aval', 'aval pay', 'avalpay'],
      colorValue: 0xFF0033A0,
      defaultAccountType: AccountType.bank,
    ),
    BankPreset(
      name: 'Transfiya / Bre-B',
      aliases: ['transfiya', 'bre-b', 'breb', 'llave bre-b'],
      colorValue: 0xFF0D9488,
      defaultAccountType: AccountType.wallet,
    ),
    BankPreset(
      name: 'PSE',
      aliases: ['pse'],
      colorValue: 0xFF2563EB,
      defaultAccountType: AccountType.bank,
    ),
  ];

  static BankPreset? findByNameOrAlias(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final lower = raw.trim().toLowerCase();
    for (final bank in banks) {
      if (bank.name.toLowerCase() == lower) return bank;
      for (final alias in bank.aliases) {
        if (lower.contains(alias)) return bank;
      }
    }
    if (RegExp(r'\bnu\b').hasMatch(lower)) {
      return banks.firstWhere((b) => b.name == 'Nu Colombia');
    }
    return null;
  }
}

class SampleScreenshotPreset {
  const SampleScreenshotPreset({
    required this.id,
    required this.bankName,
    required this.badgeText,
    required this.headerColorValue,
    required this.accentColorValue,
    required this.headline,
    required this.amountDisplay,
    required this.details,
    required this.simulatedOcrText,
  });

  final String id;
  final String bankName;
  final String badgeText;
  final int headerColorValue;
  final int accentColorValue;
  final String headline;
  final String amountDisplay;
  final Map<String, String> details;
  final String simulatedOcrText;
}

class ScreenshotScanResponse {
  const ScreenshotScanResponse({
    required this.candidates,
    required this.usedGemini,
    this.infoMessage,
  });

  final List<ScannedTransactionCandidate> candidates;
  final bool usedGemini;
  final String? infoMessage;
}

class GeminiConnectionTestResult {
  const GeminiConnectionTestResult({
    required this.success,
    required this.message,
  });

  final bool success;
  final String message;
}

class _GeminiModelTarget {
  const _GeminiModelTarget(this.model, this.thinkingLevel);
  final String model;
  final String thinkingLevel;
}

class ScreenshotAiService {
  static const String _interactionsEndpoint =
      'https://generativelanguage.googleapis.com/v1/interactions';
  static const List<_GeminiModelTarget> _candidateModels = [
    _GeminiModelTarget('gemini-3.5-flash-lite', 'minimal'),
    _GeminiModelTarget('gemini-helium', 'low'),
    _GeminiModelTarget('gemini-4-hydrogen', 'low'),
  ];

  static const List<SampleScreenshotPreset> samplePresets = [
    SampleScreenshotPreset(
      id: 'sample_bdb_expense',
      bankName: 'Banco de Bogotá',
      badgeText: 'Gasto detectado',
      headerColorValue: 0xFF003B95,
      accentColorValue: 0xFF38BDF8,
      headline: 'Transferencia exitosa',
      amountDisplay: r'$ 320.000',
      details: {
        'Cuenta origen': 'Ahorros *6104',
        'Destino': 'Servicios Hogar / EPM',
        'Comprobante': '00948271',
        'Estado': 'Aprobada',
      },
      simulatedOcrText:
          'Banco de Bogotá: Transferencia exitosa por \$ 320.000 desde Cuenta Ahorros *6104 para Servicios Hogar EPM. Comprobante 00948271.',
    ),
    SampleScreenshotPreset(
      id: 'sample_nequi_income',
      bankName: 'Nequi',
      badgeText: 'Ingreso detectado',
      headerColorValue: 0xFF200020,
      accentColorValue: 0xFFDA0081,
      headline: '¡Recibiste plata!',
      amountDisplay: r'$ 285.000,00',
      details: {
        'De': 'Camila Restrepo',
        'Celular': '310 482 9912',
        'Referencia': 'M8392014',
        'Mensaje': 'Pago diseño logo',
      },
      simulatedOcrText:
          'Nequi ¡Recibiste plata! \$ 285.000,00 De: Camila Restrepo Mensaje: Pago diseño logo Referencia M8392014',
    ),
    SampleScreenshotPreset(
      id: 'sample_bancolombia_expense',
      bankName: 'Bancolombia',
      badgeText: 'Gasto detectado',
      headerColorValue: 0xFF2C2A29,
      accentColorValue: 0xFFFDDA24,
      headline: 'Compra aprobada',
      amountDisplay: r'$ 164.800',
      details: {
        'Comercio': 'SUPERMERCADO CARULLA',
        'Producto': 'Tarjeta Débito *4821',
        'Estado': 'Exitosa',
        'Comprobante': '00094812',
      },
      simulatedOcrText:
          'Bancolombia: Compra aprobada por \$164.800 en SUPERMERCADO CARULLA con tu Tarjeta Débito *4821. Comprobante 00094812.',
    ),
    SampleScreenshotPreset(
      id: 'sample_davivienda_income',
      bankName: 'Davivienda',
      badgeText: 'Ingreso detectado',
      headerColorValue: 0xFFB91C1C,
      accentColorValue: 0xFFFCA5A5,
      headline: 'Abono en cuenta',
      amountDisplay: r'$ 1.450.000',
      details: {
        'Concepto': 'Consignación Honorarios',
        'Producto': 'Cuenta Ahorros *3390',
        'Estado': 'Confirmado',
      },
      simulatedOcrText:
          'Davivienda: Abono en cuenta Ahorros *3390 por \$ 1.450.000 Concepto: Consignación Honorarios.',
    ),
    SampleScreenshotPreset(
      id: 'sample_nu_usd',
      bankName: 'Nu Colombia',
      badgeText: 'Suscripción USD',
      headerColorValue: 0xFF820AD1,
      accentColorValue: 0xFFA855F7,
      headline: 'Compra en dólares aprobada',
      amountDisplay: 'USD 15.99',
      details: {
        'Comercio': 'APPLE.COM/BILL / ICLOUD',
        'Tarjeta': 'Nu Virtual *5519',
        'Cuotas': '1 cuota',
      },
      simulatedOcrText:
          'Nu Colombia: Compra aprobada por USD 15.99 en APPLE.COM/BILL ICLOUD con tu tarjeta virtual *5519.',
    ),
  ];

  /// Detects actual image MIME type from file header bytes so iPhone/Web screenshots
  /// with missing or misleading extensions are sent accurately to Gemini Vision.
  static String detectMimeType(Uint8List bytes, String fileName) {
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'image/png';
    }
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return 'image/jpeg';
    }
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return 'image/webp';
    }
    if (bytes.length >= 12 &&
        bytes[4] == 0x66 &&
        bytes[5] == 0x74 &&
        bytes[6] == 0x79 &&
        bytes[7] == 0x70) {
      final brand = String.fromCharCodes(bytes.sublist(8, 12)).toLowerCase();
      if (brand.contains('heic') || brand.contains('mif1')) {
        return 'image/heic';
      }
      if (brand.contains('heif')) {
        return 'image/heif';
      }
    }

    final lower = fileName.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.heic')) return 'image/heic';
    if (lower.endsWith('.heif')) return 'image/heif';
    return 'image/jpeg';
  }

  /// Verifies that the user's Gemini API Key works cleanly.
  Future<GeminiConnectionTestResult> testApiKey(String apiKey) async {
    final trimmed = apiKey.trim();
    if (trimmed.isEmpty) {
      return const GeminiConnectionTestResult(
        success: false,
        message: 'Pega primero tu Gemini API Key.',
      );
    }

    String lastError = 'No se pudo conectar.';
    for (final target in _candidateModels) {
      try {
        final response = await http
            .post(
              Uri.parse(_interactionsEndpoint),
              headers: {
                'Content-Type': 'application/json',
                'x-goog-api-key': trimmed,
              },
              body: jsonEncode({
                'model': target.model,
                'store': false,
                'generation_config': {
                  'thinking_level': target.thinkingLevel,
                },
                'input': 'Responde únicamente: OK',
              }),
            )
            .timeout(const Duration(seconds: 20));

        if (response.statusCode >= 200 && response.statusCode < 300) {
          return GeminiConnectionTestResult(
            success: true,
            message:
                '¡Conexión exitosa! Gemini Vision IA (${target.model}) está listo.',
          );
        }
        lastError = _extractHttpError(response.statusCode, response.body);
        if (response.statusCode == 401 || response.statusCode == 403) {
          break;
        }
      } catch (e) {
        lastError = _friendlyError(e);
      }
    }

    return GeminiConnectionTestResult(
      success: false,
      message: 'No pudimos conectar con Gemini: $lastError',
    );
  }

  /// Analyzes a real screenshot image with Gemini Vision (Interactions API)
  /// when [apiKey] is available, falling back gracefully to smart local parsing.
  Future<ScreenshotScanResponse> analyzeImage({
    required Uint8List imageBytes,
    required String mimeType,
    required String fileName,
    required List<FinanceAccount> accounts,
    String? apiKey,
    String? additionalContextText,
  }) async {
    final effectiveMime = detectMimeType(imageBytes, fileName);
    final trimmedKey = (apiKey ?? '').trim();

    if (trimmedKey.isNotEmpty) {
      try {
        final geminiCandidates = await _callGeminiVision(
          imageBytes: imageBytes,
          mimeType: effectiveMime,
          apiKey: trimmedKey,
          accounts: accounts,
          additionalContextText: additionalContextText,
        );
        if (geminiCandidates.isNotEmpty) {
          final banksDetected = geminiCandidates
              .map((c) => c.bankSource)
              .whereType<String>()
              .where((b) => b.trim().isNotEmpty)
              .toSet()
              .join(', ');
          return ScreenshotScanResponse(
            candidates: geminiCandidates,
            usedGemini: true,
            infoMessage:
                'Analizado con Gemini Vision IA${banksDetected.isNotEmpty ? ' · Banco detectado: $banksDetected' : ''} (${geminiCandidates.length} movimiento${geminiCandidates.length == 1 ? '' : 's'}).',
          );
        }
      } catch (e) {
        final fallback = analyzeText(
          text: additionalContextText?.isNotEmpty == true
              ? additionalContextText!
              : fileName,
          accounts: accounts,
          fallbackImageSelected: true,
        );
        return ScreenshotScanResponse(
          candidates: fallback.candidates,
          usedGemini: false,
          infoMessage:
              'Gemini Vision reportó: ${_friendlyError(e)}. Cargamos el formulario para que confirmes o revises tu API Key en Ajustes.',
        );
      }
    }

    // Local offline fallback when no Gemini API key is configured
    final hintText = [
      if (additionalContextText != null &&
          additionalContextText.trim().isNotEmpty)
        additionalContextText.trim(),
      fileName,
    ].join(' ');
    final local = analyzeText(
      text: hintText,
      accounts: accounts,
      fallbackImageSelected: true,
    );
    return ScreenshotScanResponse(
      candidates: local.candidates,
      usedGemini: false,
      infoMessage:
          'Modo local activo (sin lectura visual de imagen). Configura tu Gemini API Key en Ajustes para leer capturas de Banco de Bogotá, Davivienda, BBVA, Nequi o cualquier banco automáticamente.',
    );
  }

  /// Analyzes pasted bank SMS, notification text, WhatsApp receipt, or sample OCR text.
  ScreenshotScanResponse analyzeText({
    required String text,
    required List<FinanceAccount> accounts,
    bool fallbackImageSelected = false,
  }) {
    final cleaned = text.trim();
    final lower = cleaned.toLowerCase();

    // 1. Detect bank/app source across 30+ Colombian & Latam institutions
    final bankSource = _detectBankSource(lower);

    // 2. Detect currency and amount
    final parsedMoney = _extractAmountAndCurrency(cleaned);

    // 3. Detect Income vs Expense
    final incomeKeywords = <String>[
      'recibiste',
      'te envió',
      'te envio',
      'te transfirió',
      'te transfirio',
      'te transfirieron',
      'transferencia recibida',
      'abono en cuenta',
      'abono a cuenta',
      'abono',
      'consignación',
      'consignacion',
      'nómina',
      'nomina',
      'salario',
      'ingreso',
      'pago recibido',
      'valor recibido',
      'recibiste dinero',
      'recibiste una transferencia',
      'recibiste por transfiya',
      'bre-b recibido',
      'crédito a cuenta',
      'credito a cuenta',
      'devolución',
      'devolucion',
      'reembolso',
      'rendimientos',
      'intereses ganados',
      'cashback',
      'depósito',
      'deposito',
      'te llegó',
      'te llego',
      'received',
      'credited',
      'deposit',
    ];

    final expenseKeywords = <String>[
      'pagaste',
      'enviaste',
      'pasaste plata',
      'compra aprobada',
      'compra exitosa',
      'compra por',
      'compra con tarjeta',
      'compra en',
      'transacción aprobada',
      'transaccion aprobada',
      'transferencia exitosa',
      'transferencia realizada',
      'transferencia a',
      'retiro',
      'débito',
      'debito',
      'pago exitoso',
      'pago realizado',
      'pago de factura',
      'pago pse',
      'pago con llave',
      'valor pagado',
      'valor enviado',
      'valor de la transferencia',
      'monto transferido',
      'factura',
      'total a pagar',
      'total:',
      'cobro',
      'suscripción',
      'suscripcion',
      'cargo',
      'spent',
      'paid',
      'purchase',
      'envío exitoso',
      'envio exitoso',
      'envío por transfiya',
      'envio por transfiya',
    ];

    String? matchedIncome;
    for (final kw in incomeKeywords) {
      if (lower.contains(kw)) {
        matchedIncome = kw;
        break;
      }
    }

    String? matchedExpense;
    for (final kw in expenseKeywords) {
      if (lower.contains(kw)) {
        matchedExpense = kw;
        break;
      }
    }

    final TransactionType detectedType;
    final String reason;
    double confidence;

    if (matchedIncome != null && matchedExpense == null) {
      detectedType = TransactionType.income;
      reason = 'Detectamos "$matchedIncome" → clasificado como Ingreso.';
      confidence = parsedMoney.found ? 0.94 : 0.72;
    } else if (matchedExpense != null) {
      detectedType = TransactionType.expense;
      reason = 'Detectamos "$matchedExpense" → clasificado como Gasto.';
      confidence = parsedMoney.found ? 0.93 : 0.72;
    } else if (cleaned.contains('+') && parsedMoney.found) {
      detectedType = TransactionType.income;
      reason = 'Signo positivo junto al monto → clasificado como Ingreso.';
      confidence = 0.80;
    } else {
      detectedType = TransactionType.expense;
      reason = fallbackImageSelected
          ? 'Captura adjunta lista para confirmar monto, banco y tipo.'
          : 'Clasificado como Gasto por defecto; puedes cambiarlo a Ingreso con 1 toque.';
      confidence = parsedMoney.found ? 0.76 : 0.52;
    }

    // 4. Detect merchant and category
    final merchant = _detectMerchant(cleaned, lower);
    final categoryId = _inferCategoryId(
      lower: lower,
      merchant: merchant,
      type: detectedType,
    );
    final suggestedAccountId = _matchAccountId(bankSource, accounts);

    final title = _buildFriendlyTitle(
      merchant: merchant,
      bankSource: bankSource,
      type: detectedType,
      categoryId: categoryId,
    );

    return ScreenshotScanResponse(
      usedGemini: false,
      candidates: [
        ScannedTransactionCandidate(
          title: title,
          amount: parsedMoney.amount,
          currency: parsedMoney.currency,
          type: detectedType,
          categoryId: categoryId,
          date: DateTime.now(),
          confidence: confidence,
          reason: reason,
          engineLabel: 'Analizador Local Inteligente',
          merchant: merchant,
          bankSource: bankSource,
          note: cleaned.length > 140 ? '${cleaned.substring(0, 140)}...' : cleaned,
          suggestedAccountId: suggestedAccountId,
        ),
      ],
    );
  }

  Future<List<ScannedTransactionCandidate>> _callGeminiVision({
    required Uint8List imageBytes,
    required String mimeType,
    required String apiKey,
    required List<FinanceAccount> accounts,
    String? additionalContextText,
  }) async {
    final validExpenseIds =
        FinanceCategories.expenseCategories.map((c) => c.id).toList();
    final validIncomeIds =
        FinanceCategories.incomeCategories.map((c) => c.id).toList();
    final allCategoryIds = [...validExpenseIds, ...validIncomeIds];

    final prompt = '''
Eres un experto analizador financiero de capturas de pantalla de TODOS los bancos, billeteras y recibos de Colombia y Latinoamérica, incluyendo:
- Bancos tradicionales y Grupo Aval: Banco de Bogotá, Bancolombia, Davivienda, BBVA, Banco de Occidente, Banco Popular, Banco AV Villas, Scotiabank Colpatria, Itaú, Banco Caja Social, Banco Agrario, Banco Falabella, Bancoomeva, Banco Finandina, Ban100.
- Neobancos y billeteras: Nequi, Daviplata, Nu Colombia, Lulo Bank, RappiPay, Ualá, Dale!, Movii, Pibank, Bold, Mercado Pago, PayPal, Wise.
- Redes de pago: PSE, Transfiya, Bre-B, datáfonos (Redeban, Credibanco, Bold), recibos físicos, facturas y notificaciones push/SMS/correo bancario.

Analiza cuidadosamente la imagen adjunta${additionalContextText != null && additionalContextText.trim().isNotEmpty ? ' y este contexto adicional: "$additionalContextText"' : ''}.
Extrae TODOS los movimientos financieros visibles (normalmente 1, o varios si es un historial/extracto de movimientos).

Reglas críticas para identificar el BANCO o APP ("bankSource"):
- Identifica SIEMPRE el nombre exacto del banco o app viendo el logo, encabezado, colores, nombre del producto o texto (ej. "Banco de Bogotá", "Davivienda", "BBVA", "Banco de Occidente", "Nequi", "Bancolombia", "Nu Colombia", "Lulo Bank", "AV Villas", etc.).
- MUY IMPORTANTE en transferencias Bre-B / Transfiya / interbancarias: si el comprobante dice "Desde: [Banco A]" y "Destino: [Banco B]" (por ejemplo: encabezado azul de Banco de Bogotá, "Transferencia exitosa Bre-B", "Desde: Banco de Bogotá", "Para: Juan Pérez", "Destino: DAVIPLATA"), entonces cuando es un GASTO/ENVÍO el campo "bankSource" DEBE ser el banco de ORIGEN ("Banco de Bogotá"), y el nombre en "Para:" va en "merchant" y en "title" (ej. "Transferencia a Juan Pérez").
- No asumas Bancolombia o Nequi si la captura pertenece a otro banco. Si ves encabezado azul de Banco de Bogotá / Grupo Aval / "Banca Móvil" de Banco de Bogotá, devuelve "Banco de Bogotá".

Reglas críticas para distinguir INGRESO ("income") vs GASTO ("expense"):
- "income" (Ingreso): "Recibiste plata", "Te envió", "Transferencia recibida", "Abono en cuenta", "Consignación", "Nómina", "Pago recibido", "Rendimientos", "Devolución", "Crédito", montos con signo "+" o flecha/color verde de entrada.
- "expense" (Gasto): "Pagaste", "Enviaste", "Pasaste plata", "Transferencia exitosa" (cuando envías a otro destino, incluyendo Bre-B), "Compra aprobada", "Transacción aprobada", "Retiro", "Débito", "Factura", "Total a pagar", recibos de tiendas/restaurantes, montos con signo "-".

Reglas de montos en Colombia/Latam:
- "\$ 45.000", "\$50.000,00" o "\$45.000,00" significa 45000 o 50000 en COP (punto = miles, coma = decimales).
- "USD 15.99" o "US\$ 15.99" significa 15.99 en USD.
- NUNCA confundas el número de comprobante, llave, celular o los últimos 4 dígitos de la cuenta/tarjeta con el monto.

Responde ÚNICAMENTE con un objeto JSON válido que cumpla el esquema. Usa español claro en "title" y "reason".
''';

    Object? lastError;
    for (final target in _candidateModels) {
      try {
        final body = {
          'model': target.model,
          'store': false,
          'generation_config': {
            'thinking_level': target.thinkingLevel,
          },
          'input': [
            {'type': 'text', 'text': prompt},
            {
              'type': 'image',
              'data': base64Encode(imageBytes),
              'mime_type': mimeType,
            },
          ],
          'response_format': {
            'type': 'text',
            'mime_type': 'application/json',
            'schema': {
              'type': 'object',
              'properties': {
                'transactions': {
                  'type': 'array',
                  'items': {
                    'type': 'object',
                    'properties': {
                      'title': {'type': 'string'},
                      'amount': {'type': 'number'},
                      'currency': {
                        'type': 'string',
                        'enum': ['COP', 'USD', 'EUR', 'MXN'],
                      },
                      'type': {
                        'type': 'string',
                        'enum': ['income', 'expense'],
                      },
                      'categoryId': {
                        'type': 'string',
                        'enum': allCategoryIds,
                      },
                      'merchant': {'type': 'string'},
                      'bankSource': {'type': 'string'},
                      'dateIso': {'type': 'string'},
                      'confidence': {'type': 'number'},
                      'reason': {'type': 'string'},
                      'note': {'type': 'string'},
                    },
                    'required': [
                      'title',
                      'amount',
                      'currency',
                      'type',
                      'categoryId',
                      'confidence',
                      'reason',
                    ],
                  },
                },
              },
              'required': ['transactions'],
            },
          },
        };

        final response = await http
            .post(
              Uri.parse(_interactionsEndpoint),
              headers: {
                'Content-Type': 'application/json',
                'x-goog-api-key': apiKey,
              },
              body: jsonEncode(body),
            )
            .timeout(const Duration(seconds: 45));

        if (response.statusCode < 200 || response.statusCode >= 300) {
          final errMsg = _extractHttpError(response.statusCode, response.body);
          lastError = Exception(errMsg);
          if (response.statusCode == 401 || response.statusCode == 403) {
            throw lastError;
          }
          continue;
        }

        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final rawText = _extractTextFromInteraction(decoded);
        if (rawText == null || rawText.trim().isEmpty) {
          continue;
        }

        final cleanedJson = _stripCodeFences(rawText);
        final parsed = jsonDecode(cleanedJson) as Map<String, dynamic>;
        final list = parsed['transactions'] as List<dynamic>? ?? const [];
        final results = <ScannedTransactionCandidate>[];

        for (final item in list) {
          if (item is! Map<String, dynamic>) continue;
          final typeStr = (item['type'] as String? ?? 'expense').toLowerCase();
          final type = typeStr == 'income'
              ? TransactionType.income
              : TransactionType.expense;
          final rawBank = (item['bankSource'] as String?)?.trim();
          final normalizedBank =
              ColombianBankCatalog.findByNameOrAlias(rawBank)?.name ??
                  (rawBank?.isNotEmpty == true ? rawBank : null);
          final dateStr = item['dateIso'] as String?;
          final parsedDate =
              dateStr != null ? DateTime.tryParse(dateStr) : null;

          results.add(
            ScannedTransactionCandidate(
              title: (item['title'] as String? ?? 'Movimiento detectado').trim(),
              amount: ((item['amount'] as num?)?.toDouble() ?? 0).abs(),
              currency: CurrencyCode.fromCode(item['currency'] as String?),
              type: type,
              categoryId: item['categoryId'] as String? ??
                  (type == TransactionType.income
                      ? 'otros_ingresos'
                      : 'otros_gastos'),
              date: parsedDate ?? DateTime.now(),
              confidence: ((item['confidence'] as num?)?.toDouble() ?? 0.9)
                  .clamp(0.0, 1.0),
              reason: item['reason'] as String? ??
                  'Detectado visualmente con Gemini Vision IA.',
              engineLabel: 'Gemini Vision IA (${target.model})',
              merchant: (item['merchant'] as String?)?.trim(),
              bankSource: normalizedBank,
              note: (item['note'] as String?)?.trim(),
              suggestedAccountId: _matchAccountId(normalizedBank, accounts),
            ),
          );
        }

        if (results.isNotEmpty) {
          return results;
        }
      } catch (e) {
        lastError = e;
        if (e.toString().contains('API Key inválida') ||
            e.toString().contains('HTTP 401') ||
            e.toString().contains('HTTP 403')) {
          rethrow;
        }
      }
    }

    if (lastError != null) {
      throw lastError;
    }
    return const [];
  }

  String _stripCodeFences(String text) {
    var trimmed = text.trim();
    if (trimmed.startsWith('```')) {
      final firstNewline = trimmed.indexOf('\n');
      if (firstNewline != -1) {
        trimmed = trimmed.substring(firstNewline + 1);
      }
      if (trimmed.endsWith('```')) {
        trimmed = trimmed.substring(0, trimmed.length - 3);
      }
    }
    return trimmed.trim();
  }

  String? _extractTextFromInteraction(Map<String, dynamic> interaction) {
    final steps = interaction['steps'] as List<dynamic>?;
    if (steps != null) {
      for (final step in steps.reversed) {
        if (step is Map<String, dynamic> && step['type'] == 'model_output') {
          final content = step['content'] as List<dynamic>? ?? const [];
          final buffer = StringBuffer();
          for (final part in content) {
            if (part is Map<String, dynamic> && part['type'] == 'text') {
              buffer.write(part['text'] ?? '');
            }
          }
          if (buffer.isNotEmpty) return buffer.toString();
        }
      }
    }
    final outputs = interaction['outputs'] as List<dynamic>?;
    if (outputs != null) {
      for (final out in outputs.reversed) {
        if (out is Map<String, dynamic> && out['type'] == 'text') {
          return out['text'] as String?;
        }
      }
    }
    return null;
  }

  String _extractHttpError(int statusCode, String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final err = decoded['error'];
        if (err is Map<String, dynamic> && err['message'] is String) {
          final msg = (err['message'] as String).trim();
          final shortMsg = msg.length > 90 ? '${msg.substring(0, 90)}...' : msg;
          return 'HTTP $statusCode ($shortMsg)';
        }
      }
    } catch (_) {
      // Ignore non-JSON error bodies
    }
    return 'HTTP $statusCode';
  }

  String _friendlyError(Object error) {
    final s = error.toString().replaceFirst('Exception: ', '');
    if (s.contains('401') || s.contains('403')) {
      return 'API Key inválida o sin permisos ($s)';
    }
    if (s.contains('429')) {
      return 'límite de cuota temporal alcanzado (HTTP 429)';
    }
    if (s.contains('Timeout')) {
      return 'tiempo de espera agotado (revisa tu internet)';
    }
    if (s.contains('HTTP ')) {
      return s;
    }
    return 'error de red ($s)';
  }

  String? _detectBankSource(String lower) {
    return ColombianBankCatalog.findByNameOrAlias(lower)?.name;
  }

  _ParsedMoney _extractAmountAndCurrency(String raw) {
    final upper = raw.toUpperCase();
    var currency = CurrencyCode.cop;
    if (upper.contains('USD') || upper.contains(r'US$')) {
      currency = CurrencyCode.usd;
    } else if (upper.contains('EUR') || raw.contains('€')) {
      currency = CurrencyCode.eur;
    } else if (upper.contains('MXN') || upper.contains(r'MX$')) {
      currency = CurrencyCode.mxn;
    }

    final regex = RegExp(
      r'(?:COP|USD|EUR|MXN|US\$|MX\$|\$|€)\s*([0-9][0-9.,\s]{0,18}[0-9]|[0-9])',
      caseSensitive: false,
    );
    final match = regex.firstMatch(raw);
    if (match != null) {
      final numberStr = match.group(1)!.replaceAll(' ', '');
      final value = _parseLocalizedNumber(numberStr, currency);
      if (value != null && value > 0) {
        return _ParsedMoney(amount: value, currency: currency, found: true);
      }
    }

    // Fallback: standalone formatted thousands or 5-9 digit amount (skipping *1234 card tails)
    final sanitized = raw.replaceAll(RegExp(r'\*\d{3,6}'), '');
    final plainNum = RegExp(r'\b([0-9]{1,3}(?:\.[0-9]{3})+|[0-9]{5,9})\b')
        .firstMatch(sanitized);
    if (plainNum != null) {
      final value = _parseLocalizedNumber(plainNum.group(1)!, currency);
      if (value != null && value > 0) {
        return _ParsedMoney(amount: value, currency: currency, found: true);
      }
    }

    return _ParsedMoney(amount: 0, currency: currency, found: false);
  }

  double? _parseLocalizedNumber(String input, CurrencyCode currency) {
    final s = input.trim();
    if (s.isEmpty) return null;

    // Pattern like 285.000,00 (Colombian / European: dot=thousands, comma=decimal)
    if (s.contains('.') && s.contains(',')) {
      if (s.lastIndexOf(',') > s.lastIndexOf('.')) {
        return double.tryParse(s.replaceAll('.', '').replaceAll(',', '.'));
      } else {
        return double.tryParse(s.replaceAll(',', ''));
      }
    }

    // Pattern like 164.800 or 1.250.000 (dots followed by 3 digits)
    if (RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(s)) {
      return double.tryParse(s.replaceAll('.', ''));
    }

    // Pattern like 15,99 (decimal comma)
    if (RegExp(r'^\d+,\d{1,2}$').hasMatch(s)) {
      return double.tryParse(s.replaceAll(',', '.'));
    }

    // Pattern like 150,000 (comma thousands)
    if (RegExp(r'^\d{1,3}(,\d{3})+$').hasMatch(s)) {
      return double.tryParse(s.replaceAll(',', ''));
    }

    return double.tryParse(s.replaceAll(',', ''));
  }

  String? _detectMerchant(String raw, String lower) {
    final patterns = [
      RegExp(
        r'(?:comercio|destino|concepto|para|de):\s*([A-Za-zÁÉÍÓÚÑáéíóúñ0-9 &./\-]{2,38})',
        caseSensitive: false,
      ),
      RegExp(r'\b(?:en|para)\s+([A-ZÁÉÍÓÚÑ][A-Za-zÁÉÍÓÚÑáéíóúñ0-9 &./\-]{2,32})'),
    ];
    for (final p in patterns) {
      final m = p.firstMatch(raw);
      if (m != null) {
        final found = m.group(1)!.trim();
        if (found.length >= 2) {
          return _cleanMerchant(found);
        }
      }
    }

    const knownMerchants = {
      'carulla': 'Carulla',
      'éxito': 'Almacenes Éxito',
      'exito': 'Almacenes Éxito',
      'tiendas d1': 'Tiendas D1',
      'ara': 'Tiendas Ara',
      'jumbo': 'Jumbo',
      'olímpica': 'Olímpica',
      'olimpica': 'Olímpica',
      'rappi': 'Rappi',
      'uber': 'Uber',
      'didi': 'DiDi',
      'crepes': 'Crepes & Waffles',
      'juan valdez': 'Juan Valdez',
      'starbucks': 'Starbucks',
      'netflix': 'Netflix',
      'spotify': 'Spotify',
      'apple.com': 'Apple / iCloud',
      'amazon': 'Amazon',
      'farmatodo': 'Farmatodo',
      'cruz verde': 'Cruz Verde',
      'cine colombia': 'Cine Colombia',
      'smart fit': 'Smart Fit',
      'enel': 'Enel',
      'epm': 'EPM',
      'etb': 'ETB',
      'tigo': 'Tigo',
      'claro': 'Claro',
      'movistar': 'Movistar',
    };
    for (final entry in knownMerchants.entries) {
      if (lower.contains(entry.key)) return entry.value;
    }
    return null;
  }

  String _cleanMerchant(String input) {
    final cut = input
        .split(
          RegExp(
            r'\s+(?:con|por|desde|costo|aprobaci|comprobante|mensaje|referencia|cuenta)\b',
            caseSensitive: false,
          ),
        )
        .first;
    return cut.replaceAll(RegExp(r'[.,]+$'), '').trim();
  }

  String _inferCategoryId({
    required String lower,
    required String? merchant,
    required TransactionType type,
  }) {
    final haystack = '$lower ${(merchant ?? '').toLowerCase()}';
    if (type == TransactionType.income) {
      if (haystack.contains('nómina') ||
          haystack.contains('nomina') ||
          haystack.contains('salario')) {
        return 'salario';
      }
      if (haystack.contains('diseño') ||
          haystack.contains('proyecto') ||
          haystack.contains('freelance') ||
          haystack.contains('honorarios')) {
        return 'freelance';
      }
      if (haystack.contains('rendimiento') || haystack.contains('interés')) {
        return 'inversiones';
      }
      if (haystack.contains('reembolso') || haystack.contains('devolución')) {
        return 'reembolso';
      }
      return 'transferencia_recibida';
    }

    if (haystack.contains('carulla') ||
        haystack.contains('éxito') ||
        haystack.contains('exito') ||
        haystack.contains('supermercado') ||
        haystack.contains('olímpica') ||
        haystack.contains('olimpica') ||
        haystack.contains('d1') ||
        haystack.contains('jumbo') ||
        haystack.contains('mercado')) {
      return 'supermercado';
    }
    if (haystack.contains('rappi') ||
        haystack.contains('burger') ||
        haystack.contains('restaurante') ||
        haystack.contains('crepes') ||
        haystack.contains('café') ||
        haystack.contains('cafe') ||
        haystack.contains('juan valdez') ||
        haystack.contains('almuerzo') ||
        haystack.contains('cena')) {
      return 'alimentacion';
    }
    if (haystack.contains('uber') ||
        haystack.contains('didi') ||
        haystack.contains('gasolina') ||
        haystack.contains('peaje') ||
        haystack.contains('transmilenio') ||
        haystack.contains('metro')) {
      return 'transporte';
    }
    if (haystack.contains('netflix') ||
        haystack.contains('spotify') ||
        haystack.contains('apple.com') ||
        haystack.contains('icloud') ||
        haystack.contains('youtube') ||
        haystack.contains('suscrip')) {
      return 'suscripciones';
    }
    if (haystack.contains('arriendo') || haystack.contains('inmobiliaria')) {
      return 'vivienda';
    }
    if (haystack.contains('enel') ||
        haystack.contains('epm') ||
        haystack.contains('etb') ||
        haystack.contains('tigo') ||
        haystack.contains('claro') ||
        haystack.contains('movistar') ||
        haystack.contains('servicios') ||
        haystack.contains('agua') ||
        haystack.contains('energía')) {
      return 'servicios';
    }
    if (haystack.contains('farmatodo') ||
        haystack.contains('droguería') ||
        haystack.contains('salud') ||
        haystack.contains('smart fit') ||
        haystack.contains('gimnasio')) {
      return 'salud';
    }
    if (haystack.contains('cine') || haystack.contains('concierto')) {
      return 'entretenimiento';
    }
    return 'otros_gastos';
  }

  /// Returns the matching account ID if the user already has an account for [bankSource],
  /// or null if this bank is new (so the UI can offer 1-tap creation!).
  String? _matchAccountId(String? bankSource, List<FinanceAccount> accounts) {
    if (accounts.isEmpty || bankSource == null || bankSource.trim().isEmpty) {
      return null;
    }
    final lower = bankSource.toLowerCase();
    for (final acc in accounts) {
      final inst = acc.institution.toLowerCase();
      final name = acc.name.toLowerCase();
      if (inst == lower ||
          inst.contains(lower) ||
          lower.contains(inst) ||
          name.contains(lower)) {
        return acc.id;
      }
    }
    return null;
  }

  String _buildFriendlyTitle({
    required String? merchant,
    required String? bankSource,
    required TransactionType type,
    required String categoryId,
  }) {
    if (merchant != null && merchant.isNotEmpty) {
      return type == TransactionType.income ? 'Ingreso de $merchant' : merchant;
    }
    if (bankSource != null) {
      return type == TransactionType.income
          ? 'Ingreso en $bankSource'
          : 'Pago con $bankSource';
    }
    return FinanceCategories.byId(categoryId).name;
  }
}

class _ParsedMoney {
  const _ParsedMoney({
    required this.amount,
    required this.currency,
    required this.found,
  });

  final double amount;
  final CurrencyCode currency;
  final bool found;
}

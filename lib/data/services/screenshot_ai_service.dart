import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:luma_finanzas/domain/models/finance_models.dart';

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

class ScreenshotAiService {
  static const String _interactionsEndpoint =
      'https://generativelanguage.googleapis.com/v1/interactions';
  static const String _model = 'gemini-helium';

  static const List<SampleScreenshotPreset> samplePresets = [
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
      id: 'sample_daviplata_transfer',
      bankName: 'Daviplata',
      badgeText: 'Gasto detectado',
      headerColorValue: 0xFFB91C1C,
      accentColorValue: 0xFFEF4444,
      headline: 'Pasaste plata con éxito',
      amountDisplay: r'$ 48.000',
      details: {
        'Para': 'Domicilios Rappi / Burger',
        'Costo': r'$ 0',
        'Número aprobación': '492817',
      },
      simulatedOcrText:
          'Daviplata Pasaste plata con éxito \$ 48.000 Para: Domicilios Rappi Burger Costo \$0 Aprobación 492817',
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
    final trimmedKey = (apiKey ?? '').trim();
    if (trimmedKey.isNotEmpty) {
      try {
        final geminiCandidates = await _callGeminiVision(
          imageBytes: imageBytes,
          mimeType: mimeType,
          apiKey: trimmedKey,
          accounts: accounts,
          additionalContextText: additionalContextText,
        );
        if (geminiCandidates.isNotEmpty) {
          return ScreenshotScanResponse(
            candidates: geminiCandidates,
            usedGemini: true,
            infoMessage:
                'Analizado con Gemini Vision IA (${geminiCandidates.length} movimiento${geminiCandidates.length == 1 ? '' : 's'} detectado${geminiCandidates.length == 1 ? '' : 's'}).',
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
              'Gemini Vision no respondió (${_friendlyError(e)}). Usamos el analizador local para que puedas confirmar rápido.',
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
          'Captura cargada en modo local. Agrega tu Gemini API Key en Ajustes para lectura visual automática de cualquier captura, o pega el texto del comprobante.',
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

    // 1. Detect bank/app source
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
      'abono',
      'consignación',
      'consignacion',
      'nómina',
      'nomina',
      'salario',
      'ingreso',
      'pago recibido',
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
      'compra en',
      'retiro',
      'débito',
      'debito',
      'pago exitoso',
      'pago realizado',
      'transferencia realizada',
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
          ? 'Captura adjunta lista para confirmar monto y tipo (activa Gemini IA en Ajustes para lectura automática).'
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
Eres un experto analizador financiero de capturas de pantalla para Colombia y Latinoamérica (Nequi, Bancolombia, Daviplata, Nu, RappiPay, Davivienda, Banco de Bogotá, BBVA, PSE, Mercado Pago, recibos físicos, facturas y apps bancarias).

Analiza cuidadosamente la imagen adjunta${additionalContextText != null && additionalContextText.trim().isNotEmpty ? ' y este contexto adicional: "$additionalContextText"' : ''}.
Extrae TODOS los movimientos financieros visibles (normalmente 1, o varios si es un historial de movimientos).

Reglas críticas para distinguir INGRESO vs GASTO:
- "income" (Ingreso): "Recibiste plata", "Te envió", "Abono", "Consignación", "Nómina", "Pago recibido", "Rendimientos", "Devolución", montos con signo "+" o en color verde de entrada.
- "expense" (Gasto): "Pagaste", "Enviaste", "Pasaste plata", "Compra aprobada", "Retiro", "Débito", "Factura", "Total a pagar", recibos de tiendas/restaurantes, montos con signo "-".

Reglas de montos en Colombia/Latam:
- "\$ 45.000" o "\$45.000,00" significa 45000 COP (punto = miles, coma = decimales).
- "USD 15.99" o "US\$ 15.99" significa 15.99 USD.

Responde ÚNICAMENTE con el JSON siguiendo el esquema especificado. Usa español claro en "title" y "reason".
''';

    final body = {
      'model': _model,
      'store': false,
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
        .timeout(const Duration(seconds: 25));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('HTTP ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final jsonText = _extractTextFromInteraction(decoded);
    if (jsonText == null || jsonText.trim().isEmpty) {
      return const [];
    }

    final parsed = jsonDecode(jsonText) as Map<String, dynamic>;
    final list = parsed['transactions'] as List<dynamic>? ?? const [];
    final results = <ScannedTransactionCandidate>[];

    for (final item in list) {
      if (item is! Map<String, dynamic>) continue;
      final typeStr = (item['type'] as String? ?? 'expense').toLowerCase();
      final type = typeStr == 'income'
          ? TransactionType.income
          : TransactionType.expense;
      final bankSource = item['bankSource'] as String?;
      final dateStr = item['dateIso'] as String?;
      final parsedDate = dateStr != null ? DateTime.tryParse(dateStr) : null;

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
          engineLabel: 'Gemini Vision IA ($_model)',
          merchant: item['merchant'] as String?,
          bankSource: bankSource,
          note: item['note'] as String?,
          suggestedAccountId: _matchAccountId(bankSource, accounts),
        ),
      );
    }

    return results;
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

  String _friendlyError(Object error) {
    final s = error.toString();
    if (s.contains('401') || s.contains('403')) return 'API Key inválida';
    if (s.contains('429')) return 'límite de cuota';
    if (s.contains('Timeout')) return 'tiempo agotado';
    return 'sin conexión';
  }

  String? _detectBankSource(String lower) {
    if (lower.contains('nequi')) return 'Nequi';
    if (lower.contains('bancolombia')) return 'Bancolombia';
    if (lower.contains('daviplata')) return 'Daviplata';
    if (lower.contains('nu colombia') ||
        lower.contains('nubank') ||
        RegExp(r'\bnu\b').hasMatch(lower)) {
      return 'Nu Colombia';
    }
    if (lower.contains('rappipay')) return 'RappiPay';
    if (lower.contains('davivienda')) return 'Davivienda';
    if (lower.contains('bbva')) return 'BBVA';
    if (lower.contains('bogotá') || lower.contains('bogota')) {
      return 'Banco de Bogotá';
    }
    if (lower.contains('pse')) return 'PSE';
    if (lower.contains('mercado pago') || lower.contains('mercadopago')) {
      return 'Mercado Pago';
    }
    return null;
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

    // Fallback: any standalone large number (e.g. 45.000 or 120000)
    final plainNum = RegExp(r'\b([0-9]{1,3}(?:\.[0-9]{3})+|[0-9]{4,9})\b')
        .firstMatch(raw);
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
      RegExp(r'(?:comercio|en|para|de):\s*([A-Za-zÁÉÍÓÚÑáéíóúñ0-9 &./\-]{2,36})',
          caseSensitive: false),
      RegExp(r'\ben\s+([A-ZÁÉÍÓÚÑ][A-ZÁÉÍÓÚÑ0-9 &./\-]{2,30})'),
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
      'claro': 'Claro',
      'movistar': 'Movistar',
    };
    for (final entry in knownMerchants.entries) {
      if (lower.contains(entry.key)) return entry.value;
    }
    return null;
  }

  String _cleanMerchant(String input) {
    final cut = input.split(RegExp(r'\s+(?:con|por|costo|aprobaci|comprobante|mensaje|referencia)\b', caseSensitive: false)).first;
    return cut.trim();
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
        haystack.contains('claro') ||
        haystack.contains('movistar') ||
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

  String? _matchAccountId(String? bankSource, List<FinanceAccount> accounts) {
    if (accounts.isEmpty) return null;
    if (bankSource == null) return accounts.first.id;
    final lower = bankSource.toLowerCase();
    for (final acc in accounts) {
      if (acc.institution.toLowerCase().contains(lower) ||
          acc.name.toLowerCase().contains(lower) ||
          lower.contains(acc.institution.toLowerCase())) {
        return acc.id;
      }
    }
    return accounts.first.id;
  }

  String _buildFriendlyTitle({
    required String? merchant,
    required String? bankSource,
    required TransactionType type,
    required String categoryId,
  }) {
    if (merchant != null && merchant.isNotEmpty) {
      return type == TransactionType.income
          ? 'Ingreso de $merchant'
          : merchant;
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

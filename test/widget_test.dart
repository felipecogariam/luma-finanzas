import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:luma_finanzas/data/repositories/finance_repository.dart';
import 'package:luma_finanzas/data/services/financial_insights_service.dart';
import 'package:luma_finanzas/data/services/local_storage_service.dart';
import 'package:luma_finanzas/data/services/screenshot_ai_service.dart';
import 'package:luma_finanzas/domain/models/finance_models.dart';
import 'package:luma_finanzas/main.dart';
import 'package:luma_finanzas/ui/features/app_shell/view_models/finance_view_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ScreenshotAiService multi-bank classification', () {
    final service = ScreenshotAiService();
    final accounts = LocalStorageService().buildStarterSnapshot().accounts;

    test('identifies Banco de Bogotá transfer accurately', () {
      final result = service.analyzeText(
        text:
            'Banco de Bogotá: Transferencia exitosa por \$ 320.000 desde Cuenta Ahorros *6104 para Servicios Hogar EPM. Comprobante 00948271.',
        accounts: accounts,
      );

      expect(result.candidates, hasLength(1));
      final candidate = result.candidates.first;
      expect(candidate.type, TransactionType.expense);
      expect(candidate.amount, 320000);
      expect(candidate.currency, CurrencyCode.cop);
      expect(candidate.bankSource, 'Banco de Bogotá');
      // Not yet in default accounts -> suggestedAccountId is null so UI offers 1-tap creation
      expect(candidate.suggestedAccountId, isNull);
    });

    test('identifies Davivienda, BBVA, Lulo Bank, and B. Bogotá aliases', () {
      final dav = service.analyzeText(
        text: 'Davivienda: Abono en cuenta *3390 por \$ 1.450.000 Concepto: Honorarios',
        accounts: accounts,
      );
      expect(dav.candidates.first.bankSource, 'Davivienda');
      expect(dav.candidates.first.type, TransactionType.income);
      expect(dav.candidates.first.amount, 1450000);

      final bbva = service.analyzeText(
        text: 'BBVA Colombia: Compra aprobada por \$ 89.500 en FARMATODO',
        accounts: accounts,
      );
      expect(bbva.candidates.first.bankSource, 'BBVA');
      expect(bbva.candidates.first.type, TransactionType.expense);
      expect(bbva.candidates.first.categoryId, 'salud');

      final bdbAlias = service.analyzeText(
        text: 'B. Bogotá: Recibiste una transferencia por \$ 500.000',
        accounts: accounts,
      );
      expect(bdbAlias.candidates.first.bankSource, 'Banco de Bogotá');
      expect(bdbAlias.candidates.first.type, TransactionType.income);
      expect(bdbAlias.candidates.first.amount, 500000);

      final lulo = service.analyzeText(
        text: 'Lulo Bank: Pago realizado por \$ 42.000 en UBER',
        accounts: accounts,
      );
      expect(lulo.candidates.first.bankSource, 'Lulo Bank');
      expect(lulo.candidates.first.categoryId, 'transporte');
    });

    test('detects PNG magic bytes even when filename has no extension', () {
      final pngHeader = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
      expect(ScreenshotAiService.detectMimeType(pngHeader, 'blob_upload'), 'image/png');
    });

    test('identifies Nequi income receipt accurately', () {
      final result = service.analyzeText(
        text:
            'Nequi ¡Recibiste plata! \$ 285.000,00 De: Camila Restrepo Mensaje: Pago diseño logo',
        accounts: accounts,
      );

      expect(result.candidates, hasLength(1));
      final candidate = result.candidates.first;
      expect(candidate.type, TransactionType.income);
      expect(candidate.amount, 285000);
      expect(candidate.currency, CurrencyCode.cop);
      expect(candidate.bankSource, 'Nequi');
      expect(candidate.suggestedAccountId, 'acc_nequi');
    });

    test('identifies Bancolombia Carulla expense receipt accurately', () {
      final result = service.analyzeText(
        text:
            'Bancolombia: Compra aprobada por \$164.800 en SUPERMERCADO CARULLA con tu Tarjeta Débito.',
        accounts: accounts,
      );

      expect(result.candidates, hasLength(1));
      final candidate = result.candidates.first;
      expect(candidate.type, TransactionType.expense);
      expect(candidate.amount, 164800);
      expect(candidate.currency, CurrencyCode.cop);
      expect(candidate.categoryId, 'supermercado');
      expect(candidate.bankSource, 'Bancolombia');
    });

    test('identifies USD subscription screenshot accurately', () {
      final result = service.analyzeText(
        text:
            'Nu Colombia: Compra aprobada por USD 15.99 en APPLE.COM/BILL ICLOUD',
        accounts: accounts,
      );

      expect(result.candidates, hasLength(1));
      final candidate = result.candidates.first;
      expect(candidate.type, TransactionType.expense);
      expect(candidate.amount, closeTo(15.99, 0.001));
      expect(candidate.currency, CurrencyCode.usd);
      expect(candidate.categoryId, 'suscripciones');
    });
  });

  group('LumaFinanzasApp widget flow', () {
    testWidgets('detects Banco de Bogotá sample and allows 1-tap account creation',
        (tester) async {
      final vm = FinanceViewModel(
        repository: FinanceRepository(storage: LocalStorageService()),
        screenshotAiService: ScreenshotAiService(),
        insightsService: FinancialInsightsService(),
      );
      await vm.initialize();

      await tester.pumpWidget(LumaFinanzasApp(viewModel: vm));
      await tester.pumpAndSettle();

      // Open Screenshot AI Scanner sheet via FAB
      await tester.tap(find.text('Captura IA').first);
      await tester.pumpAndSettle();

      // Tap Banco de Bogotá sample preset
      await tester.tap(find.text('Transferencia exitosa'));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      final sheetList = find.byType(Scrollable).last;
      await tester.scrollUntilVisible(
        find.text('Confirmar y Guardar Gasto'),
        300,
        scrollable: sheetList,
      );
      await tester.pumpAndSettle();

      expect(find.text('Banco detectado: Banco de Bogotá'), findsOneWidget);
      expect(find.text('Crear cuenta Banco de Bogotá'), findsOneWidget);

      await tester.tap(find.text('Crear cuenta Banco de Bogotá'));
      await tester.pumpAndSettle();

      expect(
        vm.accounts.any((a) => a.institution == 'Banco de Bogotá'),
        isTrue,
      );

      final initialTxCount = vm.transactions.length;
      await tester.tap(find.text('Confirmar y Guardar Gasto'));
      await tester.pumpAndSettle();

      expect(vm.transactions.length, initialTxCount + 1);
      expect(vm.transactions.first.bankSource, 'Banco de Bogotá');
    });

    test('startFreshWithUserSetup wipes demo data, sets Banco de Bogotá primary, and keeps API key',
        () async {
      final vm = FinanceViewModel(
        repository: FinanceRepository(storage: LocalStorageService()),
        screenshotAiService: ScreenshotAiService(),
        insightsService: FinancialInsightsService(),
      );
      await vm.initialize();
      await vm.setGeminiApiKey('TEST_KEY_123');
      expect(vm.isDemoData, isTrue);

      await vm.startFreshWithUserSetup(
        userName: 'Felipe',
        currency: CurrencyCode.cop,
        accounts: const [
          FinanceAccount(
            id: 'acc_bdb',
            name: 'Banco de Bogotá',
            institution: 'Banco de Bogotá',
            type: AccountType.bank,
            balanceCop: 1500000,
            colorValue: 0xFF0043A9,
          ),
        ],
      );

      expect(vm.isDemoData, isFalse);
      expect(vm.transactions, isEmpty);
      expect(vm.accounts, hasLength(1));
      expect(vm.accounts.first.institution, 'Banco de Bogotá');
      expect(vm.netWorthCop, 1500000);
      expect(vm.geminiApiKey, 'TEST_KEY_123');

      final backupJson = vm.exportJson();
      await vm.resetDemoData();
      expect(vm.isDemoData, isTrue);

      final restored = await vm.importJsonBackup(backupJson);
      expect(restored, isTrue);
      expect(vm.isDemoData, isFalse);
      expect(vm.accounts.first.institution, 'Banco de Bogotá');
      expect(vm.geminiApiKey, 'TEST_KEY_123');
    });

    test('quincena payments track paid vs pending per cycle and deduct balance on pay',
        () async {
      final vm = FinanceViewModel(
        repository: FinanceRepository(storage: LocalStorageService()),
        screenshotAiService: ScreenshotAiService(),
        insightsService: FinancialInsightsService(),
      );
      await vm.initialize();

      await vm.startFreshWithUserSetup(
        userName: 'Felipe',
        currency: CurrencyCode.cop,
        accounts: const [
          FinanceAccount(
            id: 'acc_bdb',
            name: 'Banco de Bogotá',
            institution: 'Banco de Bogotá',
            type: AccountType.bank,
            balanceCop: 2000000,
            colorValue: 0xFF0043A9,
          ),
        ],
      );

      final rent = const QuincenaPayment(
        id: 'qp_1',
        title: 'Arriendo',
        amountCop: 800000,
        quincena: QuincenaPeriod.first,
        dueDay: 5,
        categoryId: 'vivienda',
        accountId: 'acc_bdb',
      );
      final internet = const QuincenaPayment(
        id: 'qp_2',
        title: 'Internet',
        amountCop: 120000,
        quincena: QuincenaPeriod.second,
        dueDay: 20,
        categoryId: 'servicios',
        accountId: 'acc_bdb',
      );
      final market = const QuincenaPayment(
        id: 'qp_3',
        title: 'Mercado Quincenal',
        amountCop: 300000,
        quincena: QuincenaPeriod.both,
        dueDay: 15,
        categoryId: 'supermercado',
        accountId: 'acc_bdb',
      );

      await vm.addQuincenaPayment(rent);
      await vm.addQuincenaPayment(internet);
      await vm.addQuincenaPayment(market);

      expect(vm.paymentsForQuincena(1).map((p) => p.id), containsAll(['qp_1', 'qp_3']));
      expect(vm.paymentsForQuincena(1).map((p) => p.id), isNot(contains('qp_2')));
      expect(vm.paymentsForQuincena(2).map((p) => p.id), containsAll(['qp_2', 'qp_3']));

      final cycleQ1 = QuincenaPayment.cycleKey(2026, 12, 1);
      final cycleQ2 = QuincenaPayment.cycleKey(2026, 12, 2);

      await vm.setQuincenaPaymentPaid(
        payment: rent,
        cycleKey: cycleQ1,
        paid: true,
        recordExpenseTransaction: true,
      );

      final updatedRent = vm.quincenaPayments.firstWhere((p) => p.id == 'qp_1');
      expect(updatedRent.isPaidForCycle(cycleQ1), isTrue);
      expect(updatedRent.isPaidForCycle(cycleQ2), isFalse);
      expect(vm.netWorthCop, 1200000);
      expect(vm.transactions, hasLength(1));

      // Unmark paid
      await vm.setQuincenaPaymentPaid(
        payment: updatedRent,
        cycleKey: cycleQ1,
        paid: false,
      );
      expect(
        vm.quincenaPayments.firstWhere((p) => p.id == 'qp_1').isPaidForCycle(cycleQ1),
        isFalse,
      );
    });
  });
}

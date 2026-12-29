import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:luma_finanzas/data/repositories/finance_repository.dart';
import 'package:luma_finanzas/data/services/financial_insights_service.dart';
import 'package:luma_finanzas/data/services/local_storage_service.dart';
import 'package:luma_finanzas/data/services/screenshot_ai_service.dart';
import 'package:luma_finanzas/domain/models/finance_models.dart';
import 'package:luma_finanzas/main.dart';
import 'package:luma_finanzas/ui/features/app_shell/view_models/finance_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ScreenshotAiService local classification', () {
    final service = ScreenshotAiService();
    final accounts = LocalStorageService().buildStarterSnapshot().accounts;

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
    testWidgets('renders dashboard and navigates to AI Screenshot Scanner',
        (tester) async {
      final vm = FinanceViewModel(
        repository: FinanceRepository(storage: LocalStorageService()),
        screenshotAiService: ScreenshotAiService(),
        insightsService: FinancialInsightsService(),
      );
      await vm.initialize();

      await tester.pumpWidget(LumaFinanzasApp(viewModel: vm));
      await tester.pumpAndSettle();

      // Dashboard renders net worth card and greeting
      expect(find.text('Patrimonio neto total'), findsOneWidget);
      expect(find.textContaining('¡Hola, Felipe!'), findsOneWidget);

      // Open Screenshot AI Scanner sheet via FAB
      await tester.tap(find.text('Captura IA').first);
      await tester.pumpAndSettle();

      expect(find.text('Escáner Inteligente de Capturas'), findsOneWidget);
      expect(find.text('Subir Captura'), findsOneWidget);

      // Tap realistic Nequi income sample preset and verify detection
      final initialCount = vm.transactions.length;
      await tester.tap(find.text('¡Recibiste plata!'));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();

      final sheetList = find.byType(Scrollable).last;
      await tester.scrollUntilVisible(
        find.text('Confirmar y Guardar Ingreso'),
        300,
        scrollable: sheetList,
      );
      await tester.pumpAndSettle();

      expect(find.text('↑ INGRESO DETECTADO'), findsOneWidget);
      expect(find.text('Confirmar y Guardar Ingreso'), findsOneWidget);

      await tester.tap(find.text('Confirmar y Guardar Ingreso'));
      await tester.pumpAndSettle();

      expect(vm.transactions.length, initialCount + 1);
      expect(vm.transactions.first.type, TransactionType.income);
      expect(vm.transactions.first.fromScreenshot, isTrue);
    });
  });
}

import 'package:intl/date_symbol_data_local.dart';
import 'package:luma_finanzas/data/repositories/finance_repository.dart';
import 'package:luma_finanzas/data/services/financial_insights_service.dart';
import 'package:luma_finanzas/data/services/local_storage_service.dart';
import 'package:luma_finanzas/data/services/screenshot_ai_service.dart';
import 'package:luma_finanzas/ui/core/app_theme.dart';
import 'package:luma_finanzas/ui/features/app_shell/view_models/finance_view_model.dart';
import 'package:luma_finanzas/ui/features/app_shell/views/app_shell_view.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es_CO');

  final storage = LocalStorageService();
  final repository = FinanceRepository(storage: storage);
  final viewModel = FinanceViewModel(
    repository: repository,
    screenshotAiService: ScreenshotAiService(),
    insightsService: FinancialInsightsService(),
  );
  await viewModel.initialize();

  runApp(LumaFinanzasApp(viewModel: viewModel));
}

class LumaFinanzasApp extends StatelessWidget {
  const LumaFinanzasApp({super.key, required this.viewModel});

  final FinanceViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return MaterialApp(
          title: 'Luma Finanzas',
          debugShowCheckedModeBanner: false,
          theme: LumaTheme.light(),
          darkTheme: LumaTheme.dark(),
          themeMode: viewModel.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: AppShellView(viewModel: viewModel),
        );
      },
    );
  }
}

import 'package:luma_finanzas/ui/core/app_theme.dart';
import 'package:luma_finanzas/ui/features/analytics/views/analytics_view.dart';
import 'package:luma_finanzas/ui/features/app_shell/view_models/finance_view_model.dart';
import 'package:luma_finanzas/ui/features/dashboard/views/dashboard_view.dart';
import 'package:luma_finanzas/ui/features/planning/views/planning_view.dart';
import 'package:luma_finanzas/ui/features/scanner/views/screenshot_scanner_sheet.dart';
import 'package:luma_finanzas/ui/features/settings/views/settings_view.dart';
import 'package:luma_finanzas/ui/features/transactions/views/transaction_form_sheet.dart';
import 'package:luma_finanzas/ui/features/transactions/views/transactions_view.dart';
import 'package:material_ui/material_ui.dart';

class AppShellView extends StatefulWidget {
  const AppShellView({super.key, required this.viewModel});

  final FinanceViewModel viewModel;

  @override
  State<AppShellView> createState() => _AppShellViewState();
}

class _AppShellViewState extends State<AppShellView> {
  int _selectedIndex = 0;

  static const double _wideBreakpoint = 760.0;

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;

    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) {
        if (vm.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final pages = [
          DashboardView(
            viewModel: vm,
            onNavigateTab: (index) => setState(() => _selectedIndex = index),
          ),
          TransactionsView(viewModel: vm),
          PlanningView(viewModel: vm),
          AnalyticsView(viewModel: vm),
          SettingsView(viewModel: vm),
        ];

        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= _wideBreakpoint;
            final currentBody = Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: pages[_selectedIndex],
              ),
            );

            if (isWide) {
              return Scaffold(
                body: SafeArea(
                  child: Row(
                    children: [
                      NavigationRail(
                        selectedIndex: _selectedIndex,
                        extended: constraints.maxWidth >= 1060,
                        onDestinationSelected: (i) =>
                            setState(() => _selectedIndex = i),
                        leading: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      LumaColors.primary,
                                      LumaColors.violetAi,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.account_balance_wallet_rounded,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 14),
                              FloatingActionButton.extended(
                                heroTag: 'scan_rail_fab',
                                backgroundColor: LumaColors.violetAi,
                                foregroundColor: Colors.white,
                                onPressed: () => showScreenshotScannerSheet(
                                  context,
                                  viewModel: vm,
                                ),
                                icon: const Icon(
                                  Icons.document_scanner_rounded,
                                ),
                                label: constraints.maxWidth >= 1060
                                    ? const Text('Captura IA')
                                    : const Text('IA'),
                              ),
                            ],
                          ),
                        ),
                        destinations: const [
                          NavigationRailDestination(
                            icon: Icon(Icons.home_outlined),
                            selectedIcon: Icon(Icons.home_rounded),
                            label: Text('Inicio'),
                          ),
                          NavigationRailDestination(
                            icon: Icon(Icons.receipt_long_outlined),
                            selectedIcon: Icon(Icons.receipt_long_rounded),
                            label: Text('Movimientos'),
                          ),
                          NavigationRailDestination(
                            icon: Icon(Icons.flag_outlined),
                            selectedIcon: Icon(Icons.flag_rounded),
                            label: Text('Plan'),
                          ),
                          NavigationRailDestination(
                            icon: Icon(Icons.insights_outlined),
                            selectedIcon: Icon(Icons.insights_rounded),
                            label: Text('Análisis'),
                          ),
                          NavigationRailDestination(
                            icon: Icon(Icons.tune_outlined),
                            selectedIcon: Icon(Icons.tune_rounded),
                            label: Text('Ajustes'),
                          ),
                        ],
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(child: currentBody),
                    ],
                  ),
                ),
                floatingActionButton: FloatingActionButton(
                  heroTag: 'manual_add_fab_wide',
                  backgroundColor: LumaColors.primary,
                  foregroundColor: Colors.white,
                  tooltip: 'Nuevo movimiento',
                  onPressed: () =>
                      showTransactionFormSheet(context, viewModel: vm),
                  child: const Icon(Icons.add_rounded),
                ),
              );
            }

            // Mobile Layout
            return Scaffold(
              body: SafeArea(child: currentBody),
              floatingActionButton: FloatingActionButton.extended(
                heroTag: 'scan_mobile_fab',
                backgroundColor: LumaColors.violetAi,
                foregroundColor: Colors.white,
                elevation: 4,
                onPressed: () => showScreenshotScannerSheet(
                  context,
                  viewModel: vm,
                ),
                icon: const Icon(Icons.document_scanner_rounded),
                label: const Text(
                  'Captura IA',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              bottomNavigationBar: NavigationBar(
                selectedIndex: _selectedIndex,
                onDestinationSelected: (i) =>
                    setState(() => _selectedIndex = i),
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: 'Inicio',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.receipt_long_outlined),
                    selectedIcon: Icon(Icons.receipt_long_rounded),
                    label: 'Movs',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.flag_outlined),
                    selectedIcon: Icon(Icons.flag_rounded),
                    label: 'Plan',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.insights_outlined),
                    selectedIcon: Icon(Icons.insights_rounded),
                    label: 'Análisis',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.tune_outlined),
                    selectedIcon: Icon(Icons.tune_rounded),
                    label: 'Ajustes',
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

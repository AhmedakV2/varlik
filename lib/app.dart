import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'data/market_controller.dart';
import 'theme/app_theme.dart';
import 'ui/market_screen.dart';
import 'ui/portfolio_screens.dart';
import 'ui/settings_screen.dart';
import 'ui/transaction_sheet.dart';

class VarlikApp extends StatefulWidget {
  const VarlikApp({
    super.key,
    required this.initialTheme,
    required this.saveTheme,
    required this.market,
  });

  final ThemeMode initialTheme;
  final Future<void> Function(ThemeMode) saveTheme;
  final MarketController market;

  @override
  State<VarlikApp> createState() => _VarlikAppState();
}

class _VarlikAppState extends State<VarlikApp> {
  late ThemeMode _mode = widget.initialTheme;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Varlık',
    debugShowCheckedModeBanner: false,
    locale: const Locale('tr', 'TR'),
    supportedLocales: const [Locale('tr', 'TR')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: _mode,
    home: _Shell(
      market: widget.market,
      themeMode: _mode,
      onThemeChanged: (mode) async {
        await widget.saveTheme(mode);
        if (mounted) setState(() => _mode = mode);
      },
    ),
  );
}

class _Shell extends StatefulWidget {
  const _Shell({
    required this.market,
    required this.themeMode,
    required this.onThemeChanged,
  });

  final MarketController market;
  final ThemeMode themeMode;
  final Future<void> Function(ThemeMode) onThemeChanged;

  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  int _selected = 0;
  Timer? _timer;
  late final AppLifecycleListener _lifecycle;

  static const _titles = ['Varlık', 'Piyasa', '', 'Portföy', 'Analiz'];

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _start, onPause: _stop);
    _start();
  }

  void _start() {
    _stop();
    unawaited(widget.market.refresh());
    _timer = Timer.periodic(const Duration(minutes: 2), (_) {
      unawaited(widget.market.refresh());
    });
  }

  void _stop() => _timer?.cancel();

  @override
  void dispose() {
    _stop();
    _lifecycle.dispose();
    widget.market.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final marketVisible = _selected <= 1;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            if (_selected == 0) ...[
              DecoratedBox(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(7),
                  child: Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 19,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Text(_titles[_selected]),
          ],
        ),
        actions: [
          if (marketVisible)
            ListenableBuilder(
              listenable: widget.market,
              builder: (context, _) => IconButton(
                tooltip: 'Piyasa verilerini yenile',
                onPressed: widget.market.loading ? null : widget.market.refresh,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ),
          IconButton(
            tooltip: 'Ayarlar',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (context) => SettingsScreen(
                  mode: widget.themeMode,
                  onChanged: widget.onThemeChanged,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _selected,
          children: [
            HomeScreen(market: widget.market),
            MarketScreen(market: widget.market),
            const SizedBox.shrink(),
            const PortfolioScreen(),
            const AnalysisScreen(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selected,
        onDestinationSelected: (index) {
          FocusManager.instance.primaryFocus?.unfocus();
          if (index == 2) {
            showModalBottomSheet<void>(
              context: context,
              useSafeArea: true,
              isScrollControlled: true,
              showDragHandle: true,
              builder: (context) => const TransactionSheet(),
            );
          } else {
            setState(() => _selected = index);
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Ana Sayfa',
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart_rounded),
            label: 'Piyasa',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_rounded),
            label: 'İşlem Ekle',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline_rounded),
            selectedIcon: Icon(Icons.pie_chart_rounded),
            label: 'Portföy',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_rounded),
            label: 'Analiz',
          ),
        ],
      ),
    );
  }
}

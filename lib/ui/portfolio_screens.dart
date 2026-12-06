import 'package:material_ui/material_ui.dart';

import '../data/market_controller.dart';
import '../models/market.dart';
import '../theme/app_theme.dart';
import 'widgets/layout.dart';
import 'widgets/quotes.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.market});

  final MarketController market;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: market,
      builder: (context, _) => PageBody(
        storageKey: 'home',
        children: [
          const _PortfolioSummary(),
          const SizedBox(height: 24),
          Text('Performans', style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          const _PerformancePlaceholder(),
          const SizedBox(height: 24),
          Text('Piyasa özeti', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          MarketStatus(market: market),
          const SizedBox(height: 12),
          QuoteList(
            assets: marketAssets
                .where(
                  (asset) =>
                      const {'USD', 'EUR', 'GBP', 'XAU-G'}.contains(asset.id),
                )
                .toList(),
            market: market,
          ),
        ],
      ),
    );
  }
}

class _PortfolioSummary extends StatelessWidget {
  const _PortfolioSummary();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radius),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.navy, Color(0xFF302663)],
          ),
        ),
        child: CustomPaint(
          painter: const _OrbitPainter(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Toplam portföy değeri',
                        style: text.labelLarge?.copyWith(
                          color: const Color(0xFFE6E2FF),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '—',
                        semanticsLabel: 'Tutar henüz hesaplanmadı',
                        style: text.displaySmall?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Henüz kayıtlı varlık yok',
                        style: text.bodySmall?.copyWith(
                          color: const Color(0xFFE6E2FF),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 30,
                  color: Color(0xFFDBD3FF),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  const _OrbitPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x32CEC4FF)
      ..style = PaintingStyle.stroke;
    final center = Offset(size.width, size.height * .45);
    for (final radius in [44.0, 70.0, 96.0]) {
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_OrbitPainter oldDelegate) => false;
}

class _PerformancePlaceholder extends StatelessWidget {
  const _PerformancePlaceholder();

  @override
  Widget build(BuildContext context) => const EmptyPanel(
    icon: Icons.stacked_line_chart_rounded,
    title: 'Grafik için veri bekleniyor',
    message: 'Portföy geçmişi oluştuğunda değer değişimi burada görünecek.',
  );
}

class PortfolioScreen extends StatelessWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context) => PageBody(
    children: [
      Text('Varlıklarım', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 12),
      const EmptyPanel(
        icon: Icons.account_balance_wallet_outlined,
        title: 'Portföyün henüz boş',
        message: 'Kaydedilen alış ve satış işlemlerinden oluşan varlıkların burada listelenecek.',
      ),
    ],
  );
}

class AnalysisScreen extends StatelessWidget {
  const AnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return PageBody(
      children: [
        Text('Portföy dağılımı', style: text.titleLarge),
        const SizedBox(height: 12),
        const EmptyPanel(
          icon: Icons.pie_chart_outline_rounded,
          title: 'Dağılım için varlık bekleniyor',
          message: 'Döviz ve değerli madenlerin portföydeki payları burada görünecek.',
        ),
        const SizedBox(height: 24),
        Text('Performans göstergeleri', style: text.titleLarge),
        const SizedBox(height: 12),
        const EmptyPanel(
          icon: Icons.insights_rounded,
          title: 'Henüz hesaplanmış getiri yok',
          message: 'Portföy geçmişi oluştuğunda getiri göstergeleri burada görünecek.',
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../data/market_controller.dart';
import '../../models/market.dart';
import '../../theme/app_theme.dart';

final _day = DateFormat('d MMM yyyy', 'tr_TR');
final _clock = DateFormat('d MMM yyyy HH:mm', 'tr_TR');
final _amount = NumberFormat.decimalPatternDigits(
  locale: 'tr_TR',
  decimalDigits: 2,
);
final _smallAmount = NumberFormat.decimalPatternDigits(
  locale: 'tr_TR',
  decimalDigits: 4,
);

class MarketStatus extends StatelessWidget {
  const MarketStatus({super.key, required this.market});

  final MarketController market;

  @override
  Widget build(BuildContext context) {
    final lastSuccess = market.lastSuccess;
    final colors = Theme.of(context).colorScheme;
    final label = switch ((market.loading, lastSuccess, market.incomplete)) {
      (true, _, _) => 'Piyasa verileri güncelleniyor',
      (_, null, true) => 'Piyasa verilerine ulaşılamadı.',
      (_, final DateTime time, true) when market.unavailable =>
        'Önceki fiyatlar gösteriliyor · Son veri alımı ${_clock.format(time)}',
      (_, final DateTime time, true) =>
        'Bazı fiyatlar yenilenemedi · Son veri alımı ${_clock.format(time)}',
      (_, final DateTime time, false) =>
        'Son veri alımı ${_clock.format(time)}',
      _ => 'Piyasa verileri bekleniyor',
    };
    return Semantics(
      liveRegion: true,
      child: Row(
        children: [
          SizedBox.square(
            dimension: 15,
            child: market.loading
                ? const CircularProgressIndicator(strokeWidth: 2)
                : Icon(
                    market.incomplete ? Icons.info_outline : Icons.schedule,
                    size: 15,
                    color: colors.primary,
                  ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}

class QuoteList extends StatelessWidget {
  const QuoteList({super.key, required this.assets, required this.market});

  final List<MarketAsset> assets;
  final MarketController market;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          for (final (index, asset) in assets.indexed) ...[
            if (index > 0) const Divider(indent: 14, endIndent: 14),
            Semantics(
              container: true,
              child: _QuoteRow(
                asset: asset,
                quote: market.quoteFor(asset),
                cached: market.isCached(asset),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuoteRow extends StatelessWidget {
  const _QuoteRow({
    required this.asset,
    required this.quote,
    required this.cached,
  });

  final MarketAsset asset;
  final MarketQuote? quote;
  final bool cached;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final value = quote;
    final sourceDate = value == null
        ? null
        : asset.category == AssetCategory.currency
        ? _day.format(value.observedAt)
        : _clock.format(value.observedAt.toLocal());
    final amount = value == null
        ? '—'
        : '${value.currency == 'TRY' ? '₺' : '\$'}${(value.value < 1 ? _smallAmount : _amount).format(value.value)}';
    final amountLabel = value == null
        ? 'Fiyat yok'
        : '${value.currency == 'TRY' ? 'Türk lirası' : 'ABD doları'} ${(value.value < 1 ? _smallAmount : _amount).format(value.value)}';
    final metadata = [
      if (value != null) value.source,
      ?sourceDate,
      if (value?.conversionDate case final date?) 'Kur ${_day.format(date)}',
    ].join(' · ');
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final icon = switch (asset.category) {
      AssetCategory.currency => Icons.currency_exchange_rounded,
      AssetCategory.metal => Icons.diamond_outlined,
      AssetCategory.physical => Icons.toll_rounded,
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (MediaQuery.sizeOf(context).width >= 360) ...[
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, size: 18, color: colors.onPrimaryContainer),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      asset.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${asset.unit} · ${asset.kind.label}${cached ? ' · Önceki veri' : ''}',
                      style: muted,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                flex: 4,
                child: Align(
                  alignment: Alignment.topRight,
                  child: Text(
                    amount,
                    semanticsLabel: amountLabel,
                    textAlign: TextAlign.right,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontFeatures: AppTheme.figures,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (metadata.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(metadata, style: muted),
          ],
        ],
      ),
    );
  }
}

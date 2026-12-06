import 'package:material_ui/material_ui.dart';

import '../data/market_controller.dart';
import '../models/market.dart';
import 'widgets/layout.dart';
import 'widgets/quotes.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key, required this.market});

  final MarketController market;

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  AssetCategory? _category;
  String _query = '';

  String _searchKey(String value) => value
      .toLowerCase()
      .replaceAll(RegExp('[ıiİI]'), 'i')
      .replaceAll('\u0307', '')
      .replaceAll('ç', 'c')
      .replaceAll('ğ', 'g')
      .replaceAll('ö', 'o')
      .replaceAll('ş', 's')
      .replaceAll('ü', 'u');

  @override
  Widget build(BuildContext context) {
    final assets = marketAssets
        .where(
          (asset) =>
              (_category == null || asset.category == _category) &&
              _searchKey('${asset.name} ${asset.id} ${asset.unit}')
                  .contains(_query),
        )
        .toList();
    return ListenableBuilder(
      listenable: widget.market,
      builder: (context, _) => PageBody(
        storageKey: 'market',
        children: [
          TextField(
            onChanged: (text) =>
                setState(() => _query = _searchKey(text.trim())),
            textInputAction: TextInputAction.search,
            decoration: const InputDecoration(
              hintText: 'Varlık veya simge ara',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final category in [null, ...AssetCategory.values])
                ChoiceChip(
                  label: Text(category?.label ?? 'Tümü'),
                  selected: _category == category,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _category = category),
                ),
            ],
          ),
          const SizedBox(height: 12),
          MarketStatus(market: widget.market),
          const SizedBox(height: 12),
          if (assets.isEmpty)
            const EmptyPanel(
              icon: Icons.search_off_rounded,
              title: 'Varlık bulunamadı',
              message: 'Arama terimini veya seçili kategoriyi değiştir.',
            )
          else
            QuoteList(assets: assets, market: widget.market),
          if (assets.any((asset) => asset.kind == PriceKind.theoretical)) ...[
            const SizedBox(height: 12),
            Text(
              'Teorik altın değerleri, Darphane’nin ağırlık ve saflık standardına dayanır. Kuyumcu primi ve alış-satış farkı hariçtir.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

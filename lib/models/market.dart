enum AssetCategory {
  currency('Döviz'),
  metal('Maden'),
  physical('Fiziksel altın');

  const AssetCategory(this.label);
  final String label;
}

enum PriceKind {
  spot('Spot'),
  reference('Referans'),
  theoretical('Teorik');

  const PriceKind(this.label);
  final String label;
}

class MarketAsset {
  const MarketAsset(
    this.id,
    this.name,
    this.category,
    this.unit, {
    this.metal,
    this.ounceFactor = 1,
  });

  final String id;
  final String name;
  final AssetCategory category;
  final String unit;
  final String? metal;
  final double ounceFactor;

  PriceKind get kind => switch (category) {
    AssetCategory.currency => PriceKind.reference,
    AssetCategory.metal => PriceKind.spot,
    AssetCategory.physical => PriceKind.theoretical,
  };
}

const gramsPerTroyOunce = 31.1034768;
const _coinPurity = 0.9166;

const marketAssets = [
  MarketAsset('USD', 'ABD Doları', AssetCategory.currency, 'USD'),
  MarketAsset('EUR', 'Euro', AssetCategory.currency, 'EUR'),
  MarketAsset('GBP', 'İngiliz Sterlini', AssetCategory.currency, 'GBP'),
  MarketAsset('CHF', 'İsviçre Frangı', AssetCategory.currency, 'CHF'),
  MarketAsset('JPY', 'Japon Yeni', AssetCategory.currency, 'JPY'),
  MarketAsset('CAD', 'Kanada Doları', AssetCategory.currency, 'CAD'),
  MarketAsset('AUD', 'Avustralya Doları', AssetCategory.currency, 'AUD'),
  MarketAsset('CNY', 'Çin Yuanı', AssetCategory.currency, 'CNY'),
  MarketAsset(
    'XAU-G',
    'Gram Altın',
    AssetCategory.metal,
    'gram',
    metal: 'XAU',
    ounceFactor: 1 / gramsPerTroyOunce,
  ),
  MarketAsset('XAU', 'Ons Altın', AssetCategory.metal, 'ons', metal: 'XAU'),
  MarketAsset(
    'XAG-G',
    'Gram Gümüş',
    AssetCategory.metal,
    'gram',
    metal: 'XAG',
    ounceFactor: 1 / gramsPerTroyOunce,
  ),
  MarketAsset('XAG', 'Ons Gümüş', AssetCategory.metal, 'ons', metal: 'XAG'),
  MarketAsset(
    'XPT-G',
    'Gram Platin',
    AssetCategory.metal,
    'gram',
    metal: 'XPT',
    ounceFactor: 1 / gramsPerTroyOunce,
  ),
  MarketAsset('XPT', 'Ons Platin', AssetCategory.metal, 'ons', metal: 'XPT'),
  MarketAsset(
    'XPD-G',
    'Gram Paladyum',
    AssetCategory.metal,
    'gram',
    metal: 'XPD',
    ounceFactor: 1 / gramsPerTroyOunce,
  ),
  MarketAsset('XPD', 'Ons Paladyum', AssetCategory.metal, 'ons', metal: 'XPD'),
  // Darphane'nin nominal ağırlıkları ve 916,6 milyem standardı.
  MarketAsset(
    'ZIYNET-14',
    'Çeyrek Altın',
    AssetCategory.physical,
    'adet',
    metal: 'XAU',
    ounceFactor: 1.754 * _coinPurity / gramsPerTroyOunce,
  ),
  MarketAsset(
    'ZIYNET-12',
    'Yarım Altın',
    AssetCategory.physical,
    'adet',
    metal: 'XAU',
    ounceFactor: 3.508 * _coinPurity / gramsPerTroyOunce,
  ),
  MarketAsset(
    'ZIYNET-1',
    'Tam Ziynet Altın',
    AssetCategory.physical,
    'adet',
    metal: 'XAU',
    ounceFactor: 7.016 * _coinPurity / gramsPerTroyOunce,
  ),
  MarketAsset(
    'ATA',
    'Ata Altın',
    AssetCategory.physical,
    'adet',
    metal: 'XAU',
    ounceFactor: 7.216 * _coinPurity / gramsPerTroyOunce,
  ),
];

class MarketQuote {
  const MarketQuote({
    required this.value,
    required this.currency,
    required this.source,
    required this.observedAt,
    this.conversionDate,
  });

  final double value;
  final String currency;
  final String source;
  final DateTime observedAt;
  final DateTime? conversionDate;
}

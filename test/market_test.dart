import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:varlik/data/market_api.dart';
import 'package:varlik/data/market_cache.dart';
import 'package:varlik/data/market_controller.dart';
import 'package:varlik/models/market.dart';

void main() {
  test(
    'Spot, döviz ve fiziksel altın verileri kendi kaynaklarını korur',
    () async {
      var offline = false;
      final preferences = _MemoryPreferences();
      final cache = MarketCache(preferences);
      final controller = MarketController(
        MarketApi(
          request: (uri) async {
            if (offline) throw const SocketException('offline');
            if (uri.host == 'api.frankfurter.dev') {
              return [
                {
                  'base': 'TRY',
                  'quote': 'USD',
                  'rate': 0.025,
                  'date': '2026-01-02',
                },
              ];
            }
            if (uri.path == '/price/XAU') {
              return {
                'symbol': 'XAU',
                'currency': 'USD',
                'price': 3000,
                'updatedAt': '2026-01-02T12:00:00Z',
              };
            }
            return null;
          },
        ),
        cache: cache,
      );
      addTearDown(controller.dispose);

      MarketAsset asset(String id) =>
          marketAssets.firstWhere((asset) => asset.id == id);
      await controller.refresh();
      final ounce = controller.quoteFor(asset('XAU'))!;
      final quarter = controller.quoteFor(asset('ZIYNET-14'))!;
      expect(ounce.value, 120000);
      expect(ounce.currency, 'TRY');
      expect(ounce.observedAt, DateTime.utc(2026, 1, 2, 12));
      expect(ounce.conversionDate, DateTime(2026, 1, 2));
      expect(
        quarter.value,
        closeTo(120000 * 1.754 * .9166 / gramsPerTroyOunce, .001),
      );
      expect(quarter.source, contains('Darphane'));
      expect(controller.quoteFor(asset('XAG')), isNull);
      expect(controller.incomplete, isTrue);

      offline = true;
      await controller.refresh();
      expect(controller.isCached(asset('XAU')), isTrue);
      expect(controller.quoteFor(asset('XAU')), same(ounce));

      final restoredCache = MarketCache(preferences);
      final reopened = MarketController(
        MarketApi(request: (_) async => throw const SocketException('offline')),
        cache: restoredCache,
        initial: await restoredCache.read(),
      );
      addTearDown(reopened.dispose);
      await reopened.refresh();
      final restoredOunce = reopened.quoteFor(asset('XAU'))!;
      expect(reopened.unavailable, isTrue);
      expect(reopened.isCached(asset('XAU')), isTrue);
      expect(reopened.lastSuccess, controller.lastSuccess);
      expect(restoredOunce.value, ounce.value);
      expect(restoredOunce.observedAt, ounce.observedAt);
      expect(restoredOunce.conversionDate, ounce.conversionDate);
      expect(restoredOunce.source, ounce.source);
    },
  );
}

class _MemoryPreferences extends Fake implements SharedPreferencesAsync {
  final _values = <String, String>{};

  @override
  Future<String?> getString(String key) async => _values[key];

  @override
  Future<void> setString(String key, String value) async {
    _values[key] = value;
  }
}

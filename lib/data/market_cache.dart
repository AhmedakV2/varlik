import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/market.dart';

class MarketSnapshot {
  const MarketSnapshot(this.quotes, this.fetchedAt);

  final Map<String, MarketQuote> quotes;
  final DateTime fetchedAt;
}

class MarketCache {
  MarketCache(this._preferences);

  final SharedPreferencesAsync _preferences;
  static const _key = 'market_snapshot_v1';

  Future<MarketSnapshot?> read() async {
    try {
      final text = await _preferences.getString(_key);
      if (text == null) return null;
      final data = jsonDecode(text);
      if (data is! Map || data['quotes'] is! Map) return null;
      final fetchedAt = _date(data['fetchedAt']);
      if (fetchedAt == null) return null;
      final rows = data['quotes'] as Map;
      final quotes = <String, MarketQuote>{
        for (final asset in marketAssets) asset.id: ?_quote(rows[asset.id]),
      };
      return quotes.isEmpty
          ? null
          : MarketSnapshot(quotes, fetchedAt.toLocal());
    } on Exception catch (error) {
      debugPrint('Piyasa önbelleği okunamadı: $error');
      return null;
    }
  }

  Future<void> write(MarketSnapshot snapshot) async {
    try {
      await _preferences.setString(
        _key,
        jsonEncode({
          'fetchedAt': snapshot.fetchedAt.toUtc().toIso8601String(),
          'quotes': {
            for (final MapEntry(key: id, value: quote)
                in snapshot.quotes.entries)
              id: {
                'value': quote.value,
                'currency': quote.currency,
                'source': quote.source,
                'observedAt': quote.observedAt.toIso8601String(),
                'conversionDate': quote.conversionDate?.toIso8601String(),
              },
          },
        }),
      );
    } on Exception catch (error) {
      debugPrint('Piyasa önbelleği kaydedilemedi: $error');
    }
  }

  static MarketQuote? _quote(Object? row) {
    if (row is! Map) return null;
    final value = row['value'];
    final currency = row['currency'];
    final source = row['source'];
    final observedAt = _date(row['observedAt']);
    if (value is! num ||
        !value.isFinite ||
        value <= 0 ||
        (currency != 'TRY' && currency != 'USD') ||
        source is! String ||
        source.isEmpty ||
        observedAt == null) {
      return null;
    }
    return MarketQuote(
      value: value.toDouble(),
      currency: currency as String,
      source: source,
      observedAt: observedAt,
      conversionDate: _date(row['conversionDate']),
    );
  }

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;
}

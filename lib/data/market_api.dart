import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../models/market.dart';

typedef JsonRequest = Future<Object?> Function(Uri uri);

class MarketApi {
  MarketApi({JsonRequest? request})
    : _client = request == null ? HttpClient() : null,
      _request = request;

  final HttpClient? _client;
  final JsonRequest? _request;

  Future<Object?> _getJson(Uri uri) async {
    final request = await _client!.getUrl(uri);
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    final response = await request.close();
    if (response.statusCode != HttpStatus.ok) {
      await response.drain<void>();
      throw HttpException('HTTP ${response.statusCode}', uri: uri);
    }
    return jsonDecode(await response.transform(utf8.decoder).join());
  }

  Future<Object?> _fetch(Uri uri) async {
    try {
      return await (_request ?? _getJson)(uri)
          .timeout(const Duration(seconds: 10));
    } on Exception {
      return null;
    }
  }

  Future<Map<String, MarketQuote>> load() async {
    final ratesFuture = _fetch(
      Uri.https('api.frankfurter.dev', '/v2/providers/ecb/rates', {
        'base': 'TRY',
        'quotes': 'USD,EUR,GBP,CHF,JPY,CAD,AUD,CNY',
      }),
    );
    final symbols = marketAssets.map((asset) => asset.metal).nonNulls.toSet();
    final metalsFuture = Future.wait(
      symbols.map(
        (symbol) async => MapEntry(
          symbol,
          await _fetch(Uri.https('api.gold-api.com', '/price/$symbol')),
        ),
      ),
    );

    final rates = await ratesFuture;
    final metals = Map.fromEntries(await metalsFuture);
    final quotes = <String, MarketQuote>{};
    if (rates is List) {
      for (final row in rates) {
        if (row is! Map || row['base'] != 'TRY' || row['quote'] is! String) {
          continue;
        }
        final rate = _positive(row['rate']);
        final date = _date(row['date']);
        if (rate == null || date == null || !(1 / rate).isFinite) continue;
        quotes[row['quote'] as String] = MarketQuote(
          value: 1 / rate,
          currency: 'TRY',
          source: 'Frankfurter · AMB',
          observedAt: date,
        );
      }
    }

    final usd = quotes['USD'];
    for (final asset in marketAssets) {
      final row = metals[asset.metal];
      if (row is! Map ||
          row['symbol'] != asset.metal ||
          (row['currency'] != null && row['currency'] != 'USD')) {
        continue;
      }
      final spot = _positive(row['price']);
      final time = _date(row['updatedAt']);
      if (spot == null || time == null) continue;
      final value = spot * asset.ounceFactor * (usd?.value ?? 1);
      if (_positive(value) == null) continue;
      final physical = asset.category == AssetCategory.physical;
      quotes[asset.id] = MarketQuote(
        value: value,
        currency: usd == null ? 'USD' : 'TRY',
        source: [
          'Gold API',
          if (usd != null) 'Frankfurter · AMB',
          if (physical) 'Darphane',
        ].join(' + '),
        observedAt: time,
        conversionDate: usd?.observedAt,
      );
    }
    return quotes;
  }

  static double? _positive(Object? value) =>
      value is num && value.isFinite && value > 0 ? value.toDouble() : null;

  static DateTime? _date(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  void dispose() => _client?.close(force: true);
}

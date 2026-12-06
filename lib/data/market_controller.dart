import 'package:flutter/foundation.dart';

import '../models/market.dart';
import 'market_api.dart';
import 'market_cache.dart';

class MarketController extends ChangeNotifier {
  MarketController(this.api, {this._cache, MarketSnapshot? initial})
    : _quotes = {...?initial?.quotes},
      lastSuccess = initial?.fetchedAt;

  final MarketApi api;
  final MarketCache? _cache;
  final Map<String, MarketQuote> _quotes;
  Set<String> _fresh = {};
  Future<void>? _refresh;
  bool _disposed = false;
  DateTime? lastAttempt;
  DateTime? lastSuccess;

  bool get loading => _refresh != null;
  bool get incomplete =>
      lastAttempt != null && _fresh.length < marketAssets.length;
  bool get unavailable => incomplete && _fresh.isEmpty;

  MarketQuote? quoteFor(MarketAsset asset) => _quotes[asset.id];
  bool isCached(MarketAsset asset) =>
      _quotes.containsKey(asset.id) && !_fresh.contains(asset.id);

  Future<void> refresh() {
    if (_refresh case final pending?) return pending;
    final pending = _load();
    _refresh = pending;
    notifyListeners();
    return pending;
  }

  Future<void> _load() async {
    final quotes = await api.load();
    if (_disposed) return;
    final fetchedAt = DateTime.now();
    lastAttempt = fetchedAt;
    _fresh = quotes.keys.toSet();
    _quotes.addAll(quotes);
    if (quotes.isNotEmpty) {
      lastSuccess = fetchedAt;
      await _cache?.write(MarketSnapshot(_quotes, fetchedAt));
    }
    if (_disposed) return;
    _refresh = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    api.dispose();
    super.dispose();
  }
}

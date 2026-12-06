import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/market_api.dart';
import 'data/market_cache.dart';
import 'data/market_controller.dart';
import 'theme/theme_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = SharedPreferencesAsync();
  final preferences = ThemePreferences(storage);
  final cache = MarketCache(storage);
  final snapshot = cache.read();
  var initialTheme = ThemeMode.system;
  try {
    initialTheme = await preferences.load();
  } on Exception catch (error) {
    debugPrint('Tema tercihi okunamadı: $error');
  }
  runApp(
    VarlikApp(
      initialTheme: initialTheme,
      saveTheme: preferences.save,
      market: MarketController(
        MarketApi(),
        cache: cache,
        initial: await snapshot,
      ),
    ),
  );
}

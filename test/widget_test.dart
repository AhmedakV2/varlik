import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:varlik/app.dart';
import 'package:varlik/data/market_api.dart';
import 'package:varlik/data/market_controller.dart';

void main() {
  testWidgets('Küçük ekranda piyasa, işlem formu ve tema kullanılabilir', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 680);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    ThemeMode? saved;
    await tester.pumpWidget(
      VarlikApp(
        initialTheme: ThemeMode.light,
        saveTheme: (mode) async {
          saved = mode;
        },
        market: MarketController(MarketApi(request: (_) async => null)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Toplam portföy değeri'), findsOneWidget);
    await tester.tap(find.text('Piyasa'));
    await tester.pumpAndSettle();
    expect(find.text('Piyasa verilerine ulaşılamadı.'), findsOneWidget);
    await tester.tap(find.text('Fiziksel altın'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Ceyrek');
    await tester.pumpAndSettle();
    expect(find.text('Çeyrek Altın'), findsOneWidget);
    expect(find.text('Yarım Altın'), findsNothing);

    await tester.tap(find.byIcon(Icons.add_circle_rounded));
    await tester.pumpAndSettle();
    expect(find.text('İşlem ekle'), findsOneWidget);
    await tester.tap(find.text('Satış'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('İşlemi önizle'));
    await tester.pumpAndSettle();
    expect(find.text('Bir varlık seç.'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Ayarlar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Karanlık'));
    await tester.pumpAndSettle();
    expect(saved, ThemeMode.dark);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
    expect(tester.takeException(), isNull);
  });
}

// Açılış duman testi: uygulama kök widget'ı hata vermeden derleniyor mu?

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:karargah/main.dart';

void main() {
  testWidgets('App builds smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: KultacStrategyApp()));
    await tester.pump();
    expect(find.byType(KultacStrategyApp), findsOneWidget);
  });
}

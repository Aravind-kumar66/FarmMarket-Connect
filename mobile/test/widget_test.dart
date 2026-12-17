import 'package:flutter_test/flutter_test.dart';
import 'package:farmmarket_connect/main.dart';

void main() {
  testWidgets('FarmMarket Connect starts successfully', (tester) async {
    await tester.pumpWidget(const FarmMarketApp());

    await tester.pump(const Duration(seconds: 2));

    expect(find.byType(FarmMarketApp), findsOneWidget);
  });
}
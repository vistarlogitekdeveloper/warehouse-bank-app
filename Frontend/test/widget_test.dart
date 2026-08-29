import 'package:flutter_test/flutter_test.dart';
import 'package:warehouse_bank_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const WarehouseBankApp());
    expect(find.byType(WarehouseBankApp), findsOneWidget);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:agrolink/main.dart';

void main() {
  testWidgets('App boots', (tester) async {
    await tester.pumpWidget(const AgroLinkApp());
    expect(find.byType(AgroLinkApp), findsOneWidget);
  });
}

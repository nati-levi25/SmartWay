import 'package:flutter_test/flutter_test.dart';
import 'package:smartway/app.dart';

void main() {
  testWidgets('SmartWayApp renders without crashing', (final WidgetTester tester) async {
    await tester.pumpWidget(const SmartWayApp());
    expect(find.text('SmartWay'), findsOneWidget);
  });
}

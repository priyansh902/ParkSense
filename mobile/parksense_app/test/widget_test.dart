import 'package:flutter_test/flutter_test.dart';

import 'package:parksense_app/main.dart';

void main() {
  testWidgets('ParkSense app launches and displays title', (WidgetTester tester) async {
    await tester.pumpWidget(const ParkSenseApp());

    expect(find.text('ParkSense'), findsWidgets);
    expect(find.text('Smart Parking Assistance System'), findsOneWidget);
  });
}

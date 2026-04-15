import 'package:flutter_test/flutter_test.dart';
import 'package:tugaslms/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const AplikasiNotifikasi());
    expect(find.text('Local Notification'), findsOneWidget);
  });
}

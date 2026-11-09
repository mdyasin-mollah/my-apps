import 'package:flutter_test/flutter_test.dart';
import 'package:nova_ui/main.dart';

void main() {
  testWidgets('Nova UI renders the dashboard shell', (tester) async {
    await tester.pumpWidget(const NovaApp());
    await tester.pumpAndSettle();

    expect(find.text('Your space'), findsOneWidget);
    expect(find.text('Quick actions'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
  });
}

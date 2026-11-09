import 'package:flutter_test/flutter_test.dart';
import 'package:nova_ui/main.dart';

void main() {
  testWidgets('Nova UI starts successfully', (tester) async {
    await tester.pumpWidget(const NovaApp());
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(NovaApp), findsOneWidget);
    expect(find.text('NOVA'), findsOneWidget);
    expect(find.text('Your space'), findsOneWidget);
    expect(find.text('Quick actions'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
  });
}

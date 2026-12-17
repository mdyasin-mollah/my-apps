import 'package:flutter_test/flutter_test.dart';
import 'package:nova_ui/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Nova welcome screen renders', (tester) async {
    final store = NovaStore();
    await store.load();
    await tester.pumpWidget(NovaApp(store: store));
    expect(find.text('Make room for what matters.'), findsOneWidget);
    expect(find.text('Create my workspace'), findsOneWidget);
  });

  testWidgets('Nova shell navigates to tasks', (tester) async {
    final store = NovaStore();
    store.onboarding = true;
    await tester.pumpWidget(NovaApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text('Make today count.'), findsOneWidget);
    await tester.tap(find.text('Tasks').last);
    await tester.pumpAndSettle();
    expect(find.text('Nothing on this list'), findsOneWidget);
  });
}

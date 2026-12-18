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

  test('tasks can be added, completed and restored from local storage', () async {
    final store = NovaStore();
    await store.load();
    final task = NovaTask('test-1', 'Ship the first release');
    await store.add(task);
    await store.toggle(task);

    final restored = NovaStore();
    await restored.load();

    expect(restored.tasks, hasLength(1));
    expect(restored.tasks.single.title, 'Ship the first release');
    expect(restored.tasks.single.done, isTrue);
    expect(restored.events.map((event) => event.title),
        containsAll(['Task created', 'Task completed']));

    await restored.focus(25, 'Deep work');
    final afterFocus = NovaStore();
    await afterFocus.load();
    expect(afterFocus.sessions, 1);
    expect(afterFocus.week[DateTime.now().weekday - 1], 25);
  });
}

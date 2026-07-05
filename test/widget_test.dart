// Smoke test for the Notera app shell.
//
// Firestore isn't initialized in the test environment, so this test only
// verifies that the app builds and renders the Notes List screen's app bar.
// Feature-level logic should be tested by mocking `noteServiceProvider`.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:notera/app/app.dart';

void main() {
  testWidgets('App builds and shows the Notes List app bar',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: NoteraApp()),
    );
    await tester.pump();

    expect(find.text('My Notes'), findsOneWidget);
  });
}

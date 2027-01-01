import 'dart:async';

import 'package:cards/models/game/backend_model.dart';
import 'package:cards/screens/welcome/welcome_screen.dart';
import 'package:cards/widgets/helpers/startup_gate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    isRunningOffLine = false;
    backendReady = false;
  });

  tearDown(() {
    isRunningOffLine = false;
    backendReady = false;
  });

  testWidgets('holds the screen back until startup completes', (
    WidgetTester tester,
  ) async {
    final Completer<void> startup = Completer<void>();
    int builds = 0;
    await tester.pumpWidget(
      localizedApp(
        StartupGate(
          start: () => startup.future,
          builder: (BuildContext _) {
            builds++;
            return const Text('content');
          },
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(builds, 0);

    startup.complete();
    await tester.pump();
    await tester.pump();
    expect(find.text('content'), findsOneWidget);
  });

  testWidgets('opens at once when startup already settled', (
    WidgetTester tester,
  ) async {
    backendReady = true;
    await tester.pumpWidget(
      localizedApp(
        StartupGate(
          start: () => throw StateError('must not start again'),
          builder: (BuildContext _) => const Text('content'),
        ),
      ),
    );
    expect(find.text('content'), findsOneWidget);
  });

  testWidgets('welcome shows its frame first and offline when startup fails', (
    WidgetTester tester,
  ) async {
    // Firebase never answers in tests, so its startup times out.
    await tester.pumpWidget(localizedApp(const WelcomeScreen()));
    expect(find.text('Who are you?'), findsNothing);
    expect(find.byType(WelcomeScreen), findsOneWidget);

    // Longer than the wait for a Firebase that never answers.
    await tester.pump(const Duration(seconds: 14));
    await tester.pump();
    await tester.pump();
    expect(isRunningOffLine, isTrue);
    expect(backendReady, isFalse);
    expect(find.text('Who are you?'), findsOneWidget);
  });
}

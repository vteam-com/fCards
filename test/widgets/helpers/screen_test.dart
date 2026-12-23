import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/game/backend_model.dart';
import 'package:cards/widgets/helpers/screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Screen.avatarFallbackText', () {
    test('returns trimmed display name when available', () {
      expect(
        Screen.avatarFallbackText(
          displayName: '  Jane Doe  ',
          email: 'player@example.com',
        ),
        'Jane Doe',
      );
    });

    test('falls back to trimmed email when display name is missing', () {
      expect(
        Screen.avatarFallbackText(
          displayName: null,
          email: '  player@example.com  ',
        ),
        'player@example.com',
      );
    });

    test('falls back to placeholder when display name and email are blank', () {
      expect(Screen.avatarFallbackText(displayName: '   ', email: '   '), '🤔');
    });
  });

  testWidgets('signOutToHome clears navigation back to root', (
    WidgetTester tester,
  ) async {
    final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
    late BuildContext gameContext;
    int signOutCalls = 0;
    int ensureSignedInCalls = 0;

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigatorKey,
        initialRoute: '/game',
        routes: <String, WidgetBuilder>{
          '/': (BuildContext _) => const Scaffold(body: Text('home')),
          '/game': (BuildContext context) {
            gameContext = context;
            return const Scaffold(body: Text('game'));
          },
        },
      ),
    );

    expect(find.text('game'), findsOneWidget);
    expect(navigatorKey.currentState?.canPop(), isTrue);

    await Screen.signOutToHome(
      context: gameContext,
      signOut: () async {
        signOutCalls += 1;
      },
      ensureSignedIn: () async {
        ensureSignedInCalls += 1;
      },
    );
    await tester.pumpAndSettle();

    expect(signOutCalls, 1);
    expect(ensureSignedInCalls, 1);
    expect(find.text('home'), findsOneWidget);
    expect(find.text('game'), findsNothing);
    expect(navigatorKey.currentState?.canPop(), isFalse);
  });

  group('Screen app bar', () {
    setUp(() => isRunningOffLine = true);
    tearDown(() => isRunningOffLine = false);

    /// Shows a screen 820 wide, with optional system side insets, and returns
    /// the rects of the title and the right-side text.
    Future<(Rect, Rect)> pumpScreen(
      WidgetTester tester, {
      double sideInset = 0,
    }) async {
      tester.view.physicalSize = const Size(820, 600);
      tester.view.devicePixelRatio = 1.0;
      tester.view.padding = FakeViewPadding(
        left: sideInset,
        top: 24,
        right: sideInset,
      );
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const MaterialApp(
          home: Screen(
            title: 'TITLE',
            rightText: 'TABLE',
            isWaiting: false,
            child: SizedBox.shrink(),
          ),
        ),
      );
      return (
        tester.getRect(find.text('TITLE')),
        tester.getRect(find.text('TABLE')),
      );
    }

    testWidgets('keeps title and actions clear of rounded display corners', (
      WidgetTester tester,
    ) async {
      final (Rect title, Rect action) = await pumpScreen(tester);

      expect(title.left, greaterThan(ConstLayout.paddingXL));
      expect(action.right, lessThan(820 - ConstLayout.paddingXL));
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets(
      'uses the system inset alone when it already clears the corners',
      (WidgetTester tester) async {
        final (Rect withInset, _) = await pumpScreen(tester, sideInset: 55);
        final (Rect withoutInset, _) = await pumpScreen(tester);

        expect(withInset.left - withoutInset.left, 55 - ConstLayout.paddingXL);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );

    testWidgets('adds no corner margin in a desktop window', (
      WidgetTester tester,
    ) async {
      final (Rect desktopTitle, _) = await pumpScreen(tester);

      expect(desktopTitle.left, lessThan(ConstLayout.paddingXL));
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  });
}

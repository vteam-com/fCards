import 'package:cards/models/game/leaderboard_service.dart';
import 'package:cards/widgets/helpers/account_details.dart';
import 'package:cards/widgets/helpers/sign_in_benefits.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_helpers.dart';

/// A signed-in or guest user with only the fields the details read.
final class _FakeUser implements User {
  _FakeUser({required this.isAnonymous});

  @override
  final bool isAnonymous;

  @override
  String? get displayName => isAnonymous ? null : 'JP DUPLESSIS';

  @override
  String? get email => isAnonymous ? null : 'jp@example.com';

  @override
  String? get photoURL => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Shows the details of a user on a phone in landscape, scrolling like the
/// account screen, then taps the sign in or out button.
Future<void> _pumpAndTapSignInOut(
  WidgetTester tester, {
  required bool isAnonymous,
  required VoidCallback onSignIn,
  required VoidCallback onSignOut,
}) async {
  setScreen(tester, const Size(844, 390));

  await tester.pumpWidget(
    localizedApp(
      Scaffold(
        body: SingleChildScrollView(
          child: AccountDetails(
            user: _FakeUser(isAnonymous: isAnonymous),
            guestInitials: 'JP',
            currentLocaleTag: 'en',
            onLocaleChanged: (String _) {},
            onSignInTap: onSignIn,
            onSignOutTap: onSignOut,
            onEditInitialsTap: () {},
            signInProvider: 'google.com',
            standings: Future<List<LeaderboardStanding>>.value(
              <LeaderboardStanding>[],
            ),
            onLeaderboardTap: () {},
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.ensureVisible(find.byKey(const Key('account.signInOut')));
  await tester.pump();
  await tester.tap(find.byKey(const Key('account.signInOut')));
}

void main() {
  testWidgets('a signed-in player sees their account and can sign out', (
    WidgetTester tester,
  ) async {
    int signOuts = 0;
    await _pumpAndTapSignInOut(
      tester,
      isAnonymous: false,
      onSignIn: () {},
      onSignOut: () => signOuts++,
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(SignInBenefits), findsNothing);
    expect(signOuts, 1);
    expect(find.text('JP DUPLESSIS'), findsOneWidget);
    expect(find.text('jp@example.com'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
    // The leaderboard opens another screen, so it shows a chevron.
    expect(find.byKey(const Key('account.leaderboard')), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    // Tools without an action stay hidden.
    expect(find.byIcon(Icons.fact_check), findsNothing);
    expect(find.byIcon(Icons.style), findsNothing);
  });

  testWidgets('a guest is offered to sign in', (WidgetTester tester) async {
    int signIns = 0;
    await _pumpAndTapSignInOut(
      tester,
      isAnonymous: true,
      onSignIn: () => signIns++,
      onSignOut: () {},
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(SignInBenefits), findsOneWidget);
    expect(find.text('Guest'), findsOneWidget);
    expect(signIns, 1);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('jp@example.com'), findsNothing);
  });
}

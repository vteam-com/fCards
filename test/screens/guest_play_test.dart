import 'package:cards/models/app/identity_service.dart';
import 'package:cards/models/game/backend_model.dart';
import 'package:cards/screens/welcome/welcome_screen.dart';
import 'package:cards/widgets/helpers/sign_in_benefits.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_helpers.dart';

const Key _guestButton = Key('welcome.playAsGuest');
const Key _nameField = Key('guest.name');
const Key _playOnline = Key('welcome.playOnline');

/// Opens the welcome screen on an upright phone.
Future<void> _openWelcome(WidgetTester tester, {Locale? locale}) async {
  setScreen(tester, const Size(390, 844));
  await tester.pumpWidget(localizedApp(const WelcomeScreen(), locale: locale));
  await settle(tester);
}

/// Opens the guest's name dialog from the welcome screen.
Future<void> _openNameDialog(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(_guestButton));
  await tester.tap(find.byKey(_guestButton));
  await settle(tester);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    isRunningOffLine = true;
  });
  tearDown(() => isRunningOffLine = false);

  testWidgets('a new player sees why to sign in and can play as a guest', (
    WidgetTester tester,
  ) async {
    await _openWelcome(tester);
    expect(find.byType(SignInBenefits), findsOneWidget);

    await _openNameDialog(tester);
    await tester.enterText(find.byKey(_nameField), ' Sam Lee ');
    await tester.tap(find.text('Play'));
    await settle(tester);

    expect(find.byKey(_playOnline), findsOneWidget);
    expect(find.text('Playing as Sam Lee'), findsOneWidget);
    expect(await IdentityService.resolveIdentityName(), 'Sam Lee');
    expect(await IdentityService.getStoredInitials(), 'SL');
  });

  testWidgets('a guest without a name stays on the picker', (
    WidgetTester tester,
  ) async {
    await _openWelcome(tester);
    await _openNameDialog(tester);
    await tester.enterText(find.byKey(_nameField), '   ');
    await tester.tap(find.text('Play'));
    await settle(tester);
    await tester.tap(find.text('Cancel'));
    await settle(tester);

    expect(find.byKey(_guestButton), findsOneWidget);
    expect(await IdentityService.getGuestName(), isNull);
  });

  testWidgets('a returning guest goes straight to the play mode', (
    WidgetTester tester,
  ) async {
    await IdentityService.saveGuestName('SAM');
    await _openWelcome(tester);

    expect(find.byKey(_playOnline), findsOneWidget);
    expect(find.byKey(_guestButton), findsNothing);
  });

  testWidgets('a guest can change their name while offline', (
    WidgetTester tester,
  ) async {
    await IdentityService.saveGuestName('SAM');
    await _openWelcome(tester);
    await tester.ensureVisible(find.byKey(const Key('welcome.guest')));
    await tester.tap(find.byKey(const Key('welcome.guest')));
    await settle(tester);
    await tester.enterText(find.byKey(_nameField), 'ALEX');
    await tester.tap(find.text('Save'));
    await settle(tester);

    expect(find.text('Playing as ALEX'), findsOneWidget);
  });

  for (final String language in <String>['en', 'es', 'fr', 'pt']) {
    testWidgets('the picker fits a phone in $language', (
      WidgetTester tester,
    ) async {
      await _openWelcome(tester, locale: Locale(language));
      expect(tester.takeException(), isNull);
      await _openNameDialog(tester);
      expect(tester.takeException(), isNull);
    });
  }

  test('a guest name is trimmed, limited, and can be forgotten', () async {
    await IdentityService.saveGuestName('  Maximiliano Alexander ');
    expect(await IdentityService.getGuestName(), 'Maximiliano A');

    await IdentityService.clearGuestName();
    expect(await IdentityService.getGuestName(), isNull);
  });

  test('initials come from two words or the start of one', () {
    expect(IdentityService.initialsFromName('sam  lee'), 'SL');
    expect(IdentityService.initialsFromName('sam'), 'SA');
    expect(IdentityService.initialsFromName(' '), '');
  });
}

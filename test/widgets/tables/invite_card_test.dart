import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/widgets/helpers/app_bottom_sheet.dart';
import 'package:cards/widgets/tables/invite_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the QR invitation fits a sheet on a phone in landscape', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1.0;
    tester.view.padding = const FakeViewPadding(bottom: 21);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (BuildContext context) => Scaffold(
            body: TextButton(
              onPressed: () => showAppBottomSheet<void>(
                context: context,
                builder: (BuildContext _) => const SingleChildScrollView(
                  child: InviteCard(
                    inviteUrl: 'https://cards.vteam.com/?scoreSession=abc',
                    tableName: 'CALM TULIP',
                    hint: 'Friends can also join.',
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('invite.qrCode')), findsOneWidget);
    expect(find.text('Table: "CALM TULIP"'), findsOneWidget);
  });
}

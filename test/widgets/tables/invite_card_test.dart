import 'package:cards/widgets/helpers/app_bottom_sheet.dart';
import 'package:cards/widgets/tables/invite_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_helpers.dart';

void main() {
  testWidgets('the QR invitation fits a sheet on a phone in landscape', (
    WidgetTester tester,
  ) async {
    setScreen(tester, const Size(844, 390));
    tester.view.padding = const FakeViewPadding(bottom: 21);
    await tester.pumpWidget(
      localizedApp(
        Builder(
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

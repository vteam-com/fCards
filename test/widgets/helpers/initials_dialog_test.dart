import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/helpers/app_bottom_sheet.dart';
import 'package:cards/widgets/helpers/initials_dialog.dart';
import 'package:cards/widgets/helpers/input_keyboard.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_helpers.dart';

void main() {
  group('InitialsDialog', () {
    /// Opens the editor on [playerName] and returns what it closes with.
    Future<List<String?>> openEditDialog(
      WidgetTester tester, {
      required String playerName,
    }) async {
      final List<String?> results = <String?>[];
      await tester.pumpWidget(
        localizedApp(
          Builder(
            builder: (BuildContext context) => Scaffold(
              body: TextButton(
                onPressed: () async => results.add(
                  await showAppBottomSheet<String>(
                    context: context,
                    builder: (_) => InitialsDialog(initialValue: playerName),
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
      return results;
    }

    bool isSlotActive(WidgetTester tester, Key slotKey) {
      final AnimatedContainer slot = tester.widget<AnimatedContainer>(
        find.byKey(slotKey),
      );
      final BoxDecoration decoration = slot.decoration! as BoxDecoration;
      final Border border = decoration.border! as Border;
      return border.top.width == ConstLayout.strokeS;
    }

    String readSlotValue(WidgetTester tester, Key slotKey) {
      final Finder textFinder = find.descendant(
        of: find.byKey(slotKey),
        matching: find.byType(Text),
      );
      final Text text = tester.widget<Text>(textFinder.first);
      return text.data ?? '';
    }

    testWidgets('shows localized Player title', (WidgetTester tester) async {
      await openEditDialog(tester, playerName: 'JP');

      expect(find.text('Player'), findsOneWidget);
    });

    testWidgets('slot 1 is active by default on dialog open', (
      WidgetTester tester,
    ) async {
      await openEditDialog(tester, playerName: '');

      expect(isSlotActive(tester, InitialsDialog.slotOneKey), isTrue);
      expect(isSlotActive(tester, InitialsDialog.slotTwoKey), isFalse);
    });

    testWidgets('tapping slot 2 activates slot 2', (WidgetTester tester) async {
      await openEditDialog(tester, playerName: 'A');
      await tester.tap(find.byKey(InitialsDialog.slotTwoKey));
      await tester.pump();
      await tester.tap(find.text('Z'));
      await tester.pumpAndSettle();

      expect(readSlotValue(tester, InitialsDialog.slotOneKey), 'A');
      expect(readSlotValue(tester, InitialsDialog.slotTwoKey), 'Z');
    });

    testWidgets('auto-advances to slot 2 after first character', (
      WidgetTester tester,
    ) async {
      await openEditDialog(tester, playerName: '');
      await tester.tap(find.text('A'));
      await tester.pumpAndSettle();

      expect(readSlotValue(tester, InitialsDialog.slotOneKey), 'A');
      expect(isSlotActive(tester, InitialsDialog.slotTwoKey), isTrue);
    });

    testWidgets('virtual keyboard is visible in dialog', (
      WidgetTester tester,
    ) async {
      await openEditDialog(tester, playerName: '');

      expect(find.byType(InputKeyboard), findsOneWidget);
    });

    testWidgets(
      'phones and tablets type with the keypad, not the system keyboard',
      (WidgetTester tester) async {
        await openEditDialog(tester, playerName: 'JP');

        final bool isMobile =
            defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS;
        expect(
          tester.widget<TextField>(find.byType(TextField)).readOnly,
          isMobile,
        );
      },
      variant: const TargetPlatformVariant(<TargetPlatform>{
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }),
    );

    testWidgets('second typed character is placed in slot 2', (
      WidgetTester tester,
    ) async {
      await openEditDialog(tester, playerName: '');
      await tester.tap(find.text('A'));
      await tester.pump();
      await tester.tap(find.text('B'));
      await tester.pumpAndSettle();

      expect(readSlotValue(tester, InitialsDialog.slotOneKey), 'A');
      expect(readSlotValue(tester, InitialsDialog.slotTwoKey), 'B');
    });

    testWidgets('typing overwrites active slot and does not push right', (
      WidgetTester tester,
    ) async {
      await openEditDialog(tester, playerName: 'AB');
      await tester.tap(find.byKey(InitialsDialog.slotOneKey));
      await tester.pumpAndSettle();
      await tester.tap(find.text('C'));
      await tester.pumpAndSettle();

      expect(readSlotValue(tester, InitialsDialog.slotOneKey), 'C');
      expect(readSlotValue(tester, InitialsDialog.slotTwoKey), 'B');
    });

    testWidgets('physical keyboard follows same overwrite rules', (
      WidgetTester tester,
    ) async {
      final List<String?> results = await openEditDialog(
        tester,
        playerName: '',
      );

      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyA);
      await tester.pump();

      expect(readSlotValue(tester, InitialsDialog.slotOneKey), 'A');
      expect(isSlotActive(tester, InitialsDialog.slotTwoKey), isTrue);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyB);
      await tester.pumpAndSettle();

      expect(readSlotValue(tester, InitialsDialog.slotOneKey), 'A');
      expect(readSlotValue(tester, InitialsDialog.slotTwoKey), 'B');

      await tester.tap(find.byKey(InitialsDialog.slotOneKey));
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyC);
      await tester.pumpAndSettle();

      expect(readSlotValue(tester, InitialsDialog.slotOneKey), 'C');
      expect(readSlotValue(tester, InitialsDialog.slotTwoKey), 'B');

      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(results, <String>['CB']);
    });

    testWidgets('left and right arrows change active slot', (
      WidgetTester tester,
    ) async {
      final List<String?> results = await openEditDialog(
        tester,
        playerName: 'AB',
      );

      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(isSlotActive(tester, InitialsDialog.slotTwoKey), isTrue);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyC);
      await tester.pumpAndSettle();
      expect(readSlotValue(tester, InitialsDialog.slotOneKey), 'A');
      expect(readSlotValue(tester, InitialsDialog.slotTwoKey), 'C');

      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(isSlotActive(tester, InitialsDialog.slotOneKey), isTrue);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyD);
      await tester.pumpAndSettle();
      expect(readSlotValue(tester, InitialsDialog.slotOneKey), 'D');
      expect(readSlotValue(tester, InitialsDialog.slotTwoKey), 'C');

      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(results, <String>['DC']);
    });

    testWidgets('ENTER submits and closes the player sheet', (
      WidgetTester tester,
    ) async {
      final List<String?> results = await openEditDialog(
        tester,
        playerName: '',
      );
      await tester.tap(find.text('J'));
      await tester.pump();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsNothing);
      expect(results, <String>['J']);
    });
  });
}

import 'package:cards/widgets/helpers/app_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const Key _contentKey = Key('sheet.content');
const double _screenWidth = 600;
const double _screenHeight = 800;
const double _homeIndicatorInset = 34;

/// Opens an app bottom sheet on a phone-sized screen with a home indicator
/// and returns the rects of the sheet and of its content.
Future<(Rect, Rect)> _openSheet(WidgetTester tester) async {
  tester.view.physicalSize = const Size(_screenWidth, _screenHeight);
  tester.view.devicePixelRatio = 1.0;
  tester.view.padding = const FakeViewPadding(
    top: 47,
    bottom: _homeIndicatorInset,
  );
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (BuildContext context) => Scaffold(
          body: TextButton(
            onPressed: () => showAppBottomSheet<void>(
              context: context,
              builder: (_) => const SizedBox(key: _contentKey, height: 233),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();

  // The outermost container is the sheet surface with its border.
  final Finder sheet = find
      .ancestor(of: find.byKey(_contentKey), matching: find.byType(Container))
      .last;
  return (tester.getRect(sheet), tester.getRect(find.byKey(_contentKey)));
}

void main() {
  testWidgets('sits on the bottom edge with content above the home indicator', (
    WidgetTester tester,
  ) async {
    final (Rect sheet, Rect content) = await _openSheet(tester);

    expect(sheet.bottom, _screenHeight);
    expect(
      content.bottom,
      lessThanOrEqualTo(_screenHeight - _homeIndicatorInset),
    );
  });
}

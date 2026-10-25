import 'dart:ui';

import 'package:cards/widgets/helpers/responsive_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const Key _primaryKey = Key('primary');
const Key _secondaryKey = Key('secondary');

/// Sizes the test window in logical pixels, with optional display features.
void _setScreen(
  WidgetTester tester,
  Size size, {
  List<DisplayFeature> features = const <DisplayFeature>[],
}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  tester.view.displayFeatures = features;
  addTearDown(tester.view.reset);
}

DisplayFeature _hinge(Rect bounds) => DisplayFeature(
  bounds: bounds,
  type: DisplayFeatureType.hinge,
  state: DisplayFeatureState.postureHalfOpened,
);

Future<void> _pumpPanes(WidgetTester tester, {bool withSecondary = true}) {
  return tester.pumpWidget(
    MaterialApp(
      home: FoldAwarePanes(
        primary: const SizedBox.expand(key: _primaryKey),
        secondary: withSecondary
            ? const SizedBox.expand(key: _secondaryKey)
            : null,
        flat: const Text('flat'),
      ),
    ),
  );
}

void main() {
  group('ResponsiveLayout', () {
    test('classifies a phone held upright', () {
      const ResponsiveLayout layout = ResponsiveLayout(size: Size(390, 844));
      expect(layout.windowClass, WindowClass.compact);
      expect(layout.isLandscape, isFalse);
      expect(layout.isShort, isFalse);
      expect(layout.prefersSideBySide, isFalse);
      expect(layout.posture, DevicePosture.flat);
    });

    test('classifies a phone in landscape', () {
      const ResponsiveLayout layout = ResponsiveLayout(size: Size(844, 390));
      expect(layout.windowClass, WindowClass.medium);
      expect(layout.isLandscape, isTrue);
      expect(layout.isShort, isTrue);
      expect(layout.prefersSideBySide, isTrue);
    });

    test('classifies an unfolded foldable held upright', () {
      const ResponsiveLayout layout = ResponsiveLayout(size: Size(820, 1000));
      expect(layout.windowClass, WindowClass.medium);
      expect(layout.isShort, isFalse);
      expect(layout.prefersSideBySide, isFalse);
    });

    test('classifies a desktop browser', () {
      const ResponsiveLayout layout = ResponsiveLayout(size: Size(1440, 900));
      expect(layout.windowClass, WindowClass.expanded);
      expect(layout.prefersSideBySide, isTrue);
    });

    test('reads book and tabletop postures from the fold', () {
      expect(
        const ResponsiveLayout(
          size: Size(820, 1000),
          fold: Rect.fromLTWH(405, 0, 10, 1000),
        ).posture,
        DevicePosture.book,
      );
      expect(
        const ResponsiveLayout(
          size: Size(1000, 820),
          fold: Rect.fromLTWH(0, 405, 1000, 10),
        ).posture,
        DevicePosture.tabletop,
      );
    });
  });

  group('ResponsiveLayout.separatingFold', () {
    test('returns a hinge', () {
      const Rect bounds = Rect.fromLTWH(405, 0, 10, 1000);
      expect(
        ResponsiveLayout.separatingFold(<DisplayFeature>[_hinge(bounds)]),
        bounds,
      );
    });

    test('ignores a seamless fold laid flat', () {
      const DisplayFeature fold = DisplayFeature(
        bounds: Rect.fromLTWH(410, 0, 0, 1000),
        type: DisplayFeatureType.fold,
        state: DisplayFeatureState.postureFlat,
      );
      expect(ResponsiveLayout.separatingFold(<DisplayFeature>[fold]), isNull);
    });

    test('returns a seamless fold that is half open', () {
      const Rect bounds = Rect.fromLTWH(410, 0, 0, 1000);
      const DisplayFeature fold = DisplayFeature(
        bounds: bounds,
        type: DisplayFeatureType.fold,
        state: DisplayFeatureState.postureHalfOpened,
      );
      expect(ResponsiveLayout.separatingFold(<DisplayFeature>[fold]), bounds);
    });

    test('ignores a camera cutout', () {
      const DisplayFeature cutout = DisplayFeature(
        bounds: Rect.fromLTWH(180, 0, 30, 30),
        type: DisplayFeatureType.cutout,
        state: DisplayFeatureState.unknown,
      );
      expect(ResponsiveLayout.separatingFold(<DisplayFeature>[cutout]), isNull);
    });
  });

  group('FoldAwarePanes', () {
    testWidgets('shows the flat layout when nothing splits the screen', (
      WidgetTester tester,
    ) async {
      _setScreen(tester, const Size(820, 1000));
      await _pumpPanes(tester);

      expect(find.text('flat'), findsOneWidget);
      expect(find.byKey(_primaryKey), findsNothing);
    });

    testWidgets('puts the panes left and right of a book fold', (
      WidgetTester tester,
    ) async {
      _setScreen(
        tester,
        const Size(820, 1000),
        features: <DisplayFeature>[
          _hinge(const Rect.fromLTWH(405, 0, 10, 1000)),
        ],
      );
      await _pumpPanes(tester);
      await tester.pump();

      expect(
        tester.getRect(find.byKey(_primaryKey)),
        const Rect.fromLTRB(0, 0, 405, 1000),
      );
      expect(
        tester.getRect(find.byKey(_secondaryKey)),
        const Rect.fromLTRB(415, 0, 820, 1000),
      );
    });

    testWidgets('puts the panes above and below a tabletop fold', (
      WidgetTester tester,
    ) async {
      _setScreen(
        tester,
        const Size(1000, 820),
        features: <DisplayFeature>[
          _hinge(const Rect.fromLTWH(0, 405, 1000, 10)),
        ],
      );
      await _pumpPanes(tester);
      await tester.pump();

      expect(
        tester.getRect(find.byKey(_primaryKey)),
        const Rect.fromLTRB(0, 0, 1000, 405),
      );
      expect(
        tester.getRect(find.byKey(_secondaryKey)),
        const Rect.fromLTRB(0, 415, 1000, 820),
      );
    });

    testWidgets('maps the fold into the local space of a nested widget', (
      WidgetTester tester,
    ) async {
      _setScreen(
        tester,
        const Size(1000, 820),
        features: <DisplayFeature>[
          _hinge(const Rect.fromLTWH(0, 405, 1000, 10)),
        ],
      );
      await tester.pumpWidget(
        const MaterialApp(
          home: Padding(
            padding: EdgeInsets.only(top: 100),
            child: FoldAwarePanes(
              primary: SizedBox.expand(key: _primaryKey),
              secondary: SizedBox.expand(key: _secondaryKey),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.getRect(find.byKey(_primaryKey)).bottom, 405);
      expect(tester.getRect(find.byKey(_secondaryKey)).top, 415);
    });

    testWidgets('puts lone content in the larger pane and hides the fold', (
      WidgetTester tester,
    ) async {
      _setScreen(
        tester,
        const Size(820, 1000),
        features: <DisplayFeature>[
          _hinge(const Rect.fromLTWH(305, 0, 10, 1000)),
        ],
      );
      late List<DisplayFeature> paneFeatures;
      await tester.pumpWidget(
        MaterialApp(
          home: FoldAwarePanes(
            primary: Builder(
              builder: (BuildContext context) {
                paneFeatures = MediaQuery.displayFeaturesOf(context);
                return const SizedBox.expand(key: _primaryKey);
              },
            ),
          ),
        ),
      );
      await tester.pump();

      expect(
        tester.getRect(find.byKey(_primaryKey)),
        const Rect.fromLTRB(315, 0, 820, 1000),
      );
      expect(paneFeatures, isEmpty);
    });
  });
}

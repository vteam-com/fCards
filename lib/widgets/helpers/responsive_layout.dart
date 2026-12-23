import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:cards/models/app/constants_layout.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Width class of the window the app runs in.
enum WindowClass {
  /// Phone held upright or a folded foldable (narrower than 610).
  compact,

  /// Phone in landscape, unfolded foldable or small tablet (610 to 986).
  medium,

  /// Tablet in landscape, laptop or desktop browser (987 and wider).
  expanded,
}

/// How a foldable is held, read from the fold that splits its screen.
enum DevicePosture {
  /// No fold splits the screen: a regular phone, a laptop, or a foldable
  /// opened fully flat.
  flat,

  /// The fold runs top to bottom, splitting the screen into left and right
  /// panes like an open book.
  book,

  /// The fold runs side to side, splitting the screen into a top pane and a
  /// bottom pane resting on the table, like a laptop.
  tabletop,
}

/// The screen traits that drive the responsive layout.
@immutable
class ResponsiveLayout {
  /// Creates the layout traits for a window of [size] with an optional [fold].
  const ResponsiveLayout({required this.size, this.fold});

  /// Reads the layout traits of the window that holds [context].
  factory ResponsiveLayout.of(BuildContext context) {
    return ResponsiveLayout(
      size: MediaQuery.sizeOf(context),
      fold: separatingFold(MediaQuery.displayFeaturesOf(context)),
    );
  }

  /// Bounds of the fold that splits the screen, in global coordinates, or
  /// null when nothing splits it.
  final Rect? fold;

  /// Size of the window.
  final Size size;

  /// True when the window is wider than it is tall.
  bool get isLandscape => size.width > size.height;

  /// True when the window is too short for a full player zone, as on a phone
  /// in landscape.
  bool get isShort => size.height < ConstLayout.breakpointPhone;

  /// How the device is held.
  DevicePosture get posture {
    final Rect? bounds = fold;
    if (bounds == null) {
      return DevicePosture.flat;
    }
    return bounds.height >= bounds.width
        ? DevicePosture.book
        : DevicePosture.tabletop;
  }

  /// True when a flat window has room to show a tool pane beside the main
  /// content instead of below it.
  bool get prefersSideBySide =>
      isLandscape && size.width >= ConstLayout.breakpointPhone;

  /// Width class of the window.
  WindowClass get windowClass {
    if (size.width < ConstLayout.breakpointPhone) {
      return WindowClass.compact;
    }
    if (size.width < ConstLayout.breakpointTablet) {
      return WindowClass.medium;
    }
    return WindowClass.expanded;
  }

  /// Smallest side margin that keeps content clear of the rounded corners of
  /// a phone or tablet display; zero in a browser or desktop window.
  static double get cornerClearance {
    final bool isMobile =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.android);
    return isMobile ? ConstLayout.paddingXL : 0;
  }

  /// Returns the bounds of the first hinge or fold in [features] that splits
  /// the screen, or null when none does.
  ///
  /// A physical hinge always splits the screen. A seamless fold splits it
  /// only while the device is half open; laid flat it reads as one screen.
  static Rect? separatingFold(List<DisplayFeature> features) {
    for (final DisplayFeature feature in features) {
      final bool isFold =
          feature.type == DisplayFeatureType.hinge ||
          feature.type == DisplayFeatureType.fold;
      if (isFold &&
          (feature.bounds.shortestSide > 0 ||
              feature.state == DisplayFeatureState.postureHalfOpened)) {
        return feature.bounds;
      }
    }
    return null;
  }
}

/// Lays out content so that nothing sits on the fold of a foldable.
///
/// When a fold splits this widget's area, [primary] goes in the first pane
/// (left or top) and [secondary] in the other. Without [secondary], [primary]
/// goes alone in the larger pane and the table top shows in the other.
/// When no fold splits the area, [flat] is shown, or [primary] if [flat] is
/// null.
class FoldAwarePanes extends StatefulWidget {
  /// Creates panes that keep [primary] and [secondary] off the fold.
  const FoldAwarePanes({
    super.key,
    required this.primary,
    this.secondary,
    this.flat,
  });

  /// Content shown when no fold splits the area.
  final Widget? flat;

  /// Content of the first pane.
  final Widget primary;

  /// Content of the second pane.
  final Widget? secondary;

  @override
  State<FoldAwarePanes> createState() => _FoldAwarePanesState();
}

class _FoldAwarePanesState extends State<FoldAwarePanes> {
  /// Global position of this widget, used to map the fold into local space.
  Offset _origin = Offset.zero;

  @override
  Widget build(BuildContext context) {
    final ResponsiveLayout layout = ResponsiveLayout.of(context);
    final Rect? fold = layout.fold;
    if (fold == null) {
      return widget.flat ?? widget.primary;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncOrigin());

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (!constraints.hasBoundedWidth || !constraints.hasBoundedHeight) {
          return widget.flat ?? widget.primary;
        }
        final bool isBook = layout.posture == DevicePosture.book;
        final Size area = constraints.biggest;
        final Rect localFold = fold.shift(-_origin);
        final double start = isBook ? localFold.left : localFold.top;
        final double end = isBook ? localFold.right : localFold.bottom;
        final double extent = isBook ? area.width : area.height;
        if (start <= 0 || end >= extent) {
          return widget.flat ?? widget.primary;
        }
        return _buildSplit(context, isBook, start, end, extent);
      },
    );
  }

  /// Builds the two panes on either side of the fold, which runs from
  /// [start] to [end] along an area [extent] long.
  Widget _buildSplit(
    BuildContext context,
    bool isBook,
    double start,
    double end,
    double extent,
  ) {
    // Panes never cross the fold, so their content must not try to avoid it.
    final MediaQueryData paneData = MediaQuery.of(
      context,
    ).copyWith(displayFeatures: const <DisplayFeature>[]);
    Widget pane(Widget child) => MediaQuery(data: paneData, child: child);

    final Widget? secondary = widget.secondary;
    if (secondary == null) {
      final bool useFirstPane = start >= extent - end;
      final double before = useFirstPane ? 0 : end;
      final double after = useFirstPane ? extent - start : 0;
      return Padding(
        padding: isBook
            ? EdgeInsets.only(left: before, right: after)
            : EdgeInsets.only(top: before, bottom: after),
        child: pane(widget.primary),
      );
    }

    return Flex(
      direction: isBook ? Axis.horizontal : Axis.vertical,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: isBook ? start : null,
          height: isBook ? null : start,
          child: pane(widget.primary),
        ),
        SizedBox(
          width: isBook ? end - start : null,
          height: isBook ? null : end - start,
        ),
        Expanded(child: pane(secondary)),
      ],
    );
  }

  /// Records where this widget sits on screen, rebuilding when it moved.
  void _syncOrigin() {
    if (!mounted) {
      return;
    }
    final RenderBox? box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) {
      return;
    }
    final Offset origin = box.localToGlobal(Offset.zero);
    if (origin != _origin) {
      setState(() => _origin = origin);
    }
  }
}

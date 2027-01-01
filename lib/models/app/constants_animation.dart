/// Animation and visual effect constants.
///
/// This class defines the standardized values for opacities and motion.
class ConstAnimation {
  const ConstAnimation();

  /// Alpha of muted text (217 of 255, 85%): still a step below normal text,
  /// and above 4.5:1 contrast on the felt.
  static const int mutedTextAlpha = 217;

  /// Opacity of a disabled button's content (Material's disabled opacity).
  static const double disabledOpacity = 0.38;

  // Interaction animations
  /// Duration in milliseconds for the wiggle animation.
  static const int wiggleAnimationDuration = 750;

  /// Minimum rotation angle for wiggle effect.
  static const double wiggleAngleMin = -0.05;

  /// Maximum rotation angle for wiggle effect.
  static const double wiggleAngleMax = 0.05;
}

/// Animation and visual effect constants.
///
/// This class defines the standardized values for shadows, blurs, and opacities
/// used to achieve the glassmorphic "Casino Table Top" aesthetic.
class ConstAnimation {
  const ConstAnimation();

  /// Standard blur sigma for backdrop filters.
  static const double blurSigma = 1.0;

  /// Opacity for the white border around glass elements.
  static const double borderOpacity = 0.5;

  /// Alpha of the button gradient: lightly transparent so the table top
  /// shows through (144 of 255).
  static const int buttonGradientAlpha = 144;

  /// Alpha of an outlined button's fill: nearly clear, so only its rim reads
  /// (21 of 255).
  static const int buttonOutlineFillAlpha = 21;

  /// Alpha of an outlined button's rim (144 of 255).
  static const int buttonOutlineRimAlpha = 144;

  /// Alpha of the dark tint over the table top (89 of 255, about 35%). It
  /// keeps every text color at WCAG AA contrast (4.5:1) even on the lightest
  /// part of the table and under the ambient glow.
  static const int tableTopScrimAlpha = 89;

  /// Alpha of muted text (217 of 255, 85%): still a step below normal text,
  /// and above 4.5:1 contrast on the tinted table top.
  static const int mutedTextAlpha = 217;

  /// Opacity of a disabled button's content (Material's disabled opacity).
  static const double disabledOpacity = 0.38;

  /// Opacity for the semi-transparent black background.
  static const double blackBackgroundOpacity = 0.12;

  /// Opacity for light overlay effects.
  static const double whiteOverlayOpacity = 0.5;

  /// Opacity for white highlight gradients.
  static const double whiteHighlightOpacity = 0.99;

  // Shadow effects
  /// Standard blur radius for drop shadows.
  static const double shadowBlurRadius = 10.0;

  /// Standard Y-offset for drop shadows.
  static const double shadowOffset = 4.0;

  /// Standard spread radius for drop shadows.
  static const double shadowSpreadRadius = 0.0;

  /// Blur radius for highlight shadows.
  static const double highlightShadowBlurRadius = 6.0;

  /// Y-offset for highlight shadows.
  static const double highlightShadowOffset = 2.0;

  /// Spread radius for highlight shadows.
  static const double highlightShadowSpreadRadius = 0.0;

  // Interaction animations
  /// Duration in milliseconds for the wiggle animation.
  static const int wiggleAnimationDuration = 750;

  /// Minimum rotation angle for wiggle effect.
  static const double wiggleAngleMin = -0.05;

  /// Maximum rotation angle for wiggle effect.
  static const double wiggleAngleMax = 0.05;

  // Table top ambient background animation
  /// Duration in milliseconds for the ambient felt movement.
  static const int tableTopAmbientDuration = 10946;

  /// Opacity for the moving highlight layer.
  static const double tableTopHighlightOpacity = 0.5;

  /// Opacity for the moving shadow layer.
  static const double tableTopShadowOpacity = 0.20;

  /// Radius for the radial highlight layer.
  static const double tableTopHighlightRadius = 1.2;

  /// Alpha channel for ambient halo circles in the table top overlay.
  static const int tableTopAmbientCircleAlpha = 34;

  /// Radius for ambient halo circles in the table top overlay.
  static const double tableTopAmbientCircleRadius = 0.8;

  /// Size divisor for the primary ambient halo circle.
  static const double tableTopPrimaryCircleDivisor = 2.0;

  /// Size and phase divisor for the secondary ambient halo circle.
  static const double tableTopSecondaryCircleDivisor = 4.0;
}

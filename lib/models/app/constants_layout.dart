/// Game layout and sizing constants.
class ConstLayout {
  const ConstLayout();

  // Base Fibonacci numbers: 1, 2, 3, 5, 8, 13, 21, 34, 55, 89, 144, 233, 377, 610, 987, 1597, 2584, 4181, 6765, 10946
  // Text sizes (S/M/L approach)
  static const double textS = 2.0 * 8.0; // Small
  static const double textM = 3.0 * 8.0; // Medium
  static const double textL = 5.0 * 8.0; // Large

  // Semantic text shape sizes (see TextShape).
  // [NOTE] Deliberate exceptions to the Fibonacci rule, chosen for type
  // hierarchy and so that no UI text is smaller than 16 points.
  static const double textHero = 34.0;
  static const double textTitle = 26.0;
  static const double textLabel = 20.0;
  static const double textSubtitle = 18.0;
  static const double textBody = 16.0;

  /// Height of a line of UI text, in font sizes.
  static const double textLineHeight = 1.2;

  // Size (XS/S/M/L/XL approach)
  static const double sizeXS = 2.0; // Extra Small
  static const double sizeS = 5.0; // Small
  static const double sizeM = 13.0; // Medium
  static const double sizeL = 21.0; // Large
  static const double sizeXL = 34.0; // Extra Large
  static const double sizeXXL = 55.0; // Extra Extra Large

  // Border radius (S/M/L approach)
  static const double radiusXS = 2.0; // Extra Small
  static const double radiusS = 5.0; // Small
  static const double radiusM = 13.0; // Medium
  static const double radiusL = 21.0; // Large
  static const double radiusXL = 34.0; // Extra Large

  // Icon sizes (S/M/L approach)
  static const double iconXS = 13.0; // Extra Small
  static const double iconS = 21.0; // Small
  static const double iconM = 34.0; // Medium
  static const double iconL = 55.0; // Large
  static const double iconXL = 89.0; // Extra Large

  // Line widths: the only three in the app.
  /// Quiet lines around information and small details (1.0).
  static const double strokeS = 1.0;

  /// Every regular line: buttons, dialogs, dividers and grids (2.0).
  static const double strokeM = 2.0;

  /// What counts right now: the player on turn, the focused field, the last
  /// card changed (3.0).
  static const double strokeL = 3.0;

  // Elevation (S/M/L approach)
  static const double elevationXS = 1.0; // Extra Small
  static const double elevationS = 2.0; // Small
  static const double elevationM = 5.0; // Medium
  static const double elevationL = 8.0; // Large
  static const double elevationXL = 13.0; // Extra Large

  // Padding (XS/S/M/L/XL approach)
  static const double paddingXS = 3.0; // Extra Small
  static const double paddingS = 5.0; // Small
  static const double paddingM = 8.0; // Medium
  static const double paddingL = 13.0; // Large
  static const double paddingXL = 21.0; // Extra Large
  static const double paddingXXL = 34.0; // Extra Extra Large

  /// The width for the game over dialog (610.0)
  static const double gameOverDialogWidth = 610.0;

  /// Height of a player zone at full scale (610.0)
  static const double playerZoneHeight = 610.0;

  /// Height of CTA (call to action) section in player zone (144.0)
  static const double playerZoneCTAHeight = 144.0;

  /// Zone height under which the CTA section uses its short height (377.0)
  static const double playerZoneShortHeight = 377.0;

  /// Height of the CTA section in a zone with little height (89.0)
  static const double playerZoneShortCTAHeight = 89.0;

  /// Most of a phone screen's height the mini table takes.
  static const double miniTableHeightFraction = 0.38;

  /// Height of the card grid section in a player zone (377.0)
  static const double playerCardGridHeight = 377.0;

  /// Width of the score keypad pane shown beside the score sheet (233.0)
  static const double keypadPaneWidth = 233.0;

  /// Animation duration for scroll to active player
  static const int scrollAnimationDuration = 500;

  /// Animation duration for discarded swap card flight/flip feedback (987ms).
  static const int swapCardFlightAnimationDuration = 1000;

  /// Maximum width for the start game screen content (377.0)
  static const double startGameScreenMaxWidth = 377.0;

  /// Height for the game style widget (610.0)
  static const double gameStyleWidgetHeight = 610.0;

  /// Main Menu Max Width (377.0)
  static const double mainMenuMaxWidth = 377.0;

  /// Main Menu Button Height (89.0)
  static const double mainMenuButtonHeight = 89.0;

  /// Most lines a button label wraps to before it shrinks to fit.
  static const int buttonLabelMaxLines = 2;

  /// Most lines a menu button's sub-label wraps to before it is cut short.
  static const int menuSubLabelMaxLines = 2;

  /// Main menu spacer height (21.0).
  static const double mainMenuSpacerHeight = 21.0;

  /// Maximum height for room table list container (500.0).
  static const double roomTableListMaxHeight = 500.0;

  /// Golf column width (89.0).
  static const double golfColumnWidth = 89.0;

  /// Animation duration 300ms.
  static const int animationDuration300 = 300;

  /// Height 40 (Snap to 34 or 55? 34 is sizeXL. Let's use 34 or 55. 40 is close to 34).
  static const double height40 = 34.0;

  /// Dialog button width.
  // [NOTE] Not a Fibonacci number: 110 is what the longest one-word label of
  // any language needs, where 89 would break it and 144 not leave room for two.
  static const double dialogButtonWidth = 110.0;

  /// Dialog button width for longer labels such as "Play Again" (144)
  static const double dialogButtonWideWidth = 144.0;

  /// Dialog button height (55)
  static const double dialogButtonHeight = 55.0;

  /// Waiting widget size (377.0).
  static const double waitingWidgetSize = 377.0;

  /// Breakpoint Phone (610).
  static const double breakpointPhone = 610.0;

  /// Breakpoint Tablet (987).
  static const double breakpointTablet = 987.0;

  /// Scroll alignment center (0.5).
  static const double scrollAlignmentCenter = 0.5;

  /// Card stack offset large (0.5).
  static const double cardStackOffsetLarge = 0.5;

  /// Card stack threshold (50).
  static const int cardStackThreshold = 50;

  /// Card stack offset small (0.2).
  static const double cardStackOffsetSmall = 0.2;

  /// Height of the box of a pile, in card heights (1.20).
  static const double cardHeightScale = 1.20;

  /// Most the scanned photo can be zoomed in (1.50).
  static const double scanMaxZoom = 1.50;

  /// Card width scale (1.30).
  static const double cardWidthScale = 1.30;

  /// Skyjo card width (233.0).
  static const double skyjoCardWidth = 233.0;

  /// Skyjo card height (377.0).
  static const double skyjoCardHeight = 377.0;

  /// Skyjo radial radius (0.75).
  static const double skyjoRadialRadius = 0.75;

  /// Skyjo offset (13.0).
  static const double skyjoOffset = 13.0;

  /// Card center offset X (34).
  static const double cardCenterOffsetX = 34.0;

  /// Card center offset Y (55).
  static const double cardCenterOffsetY = 55.0;

  /// Radius of the curve that arched table lettering and lines follow.
  static const double tableArcRadius = 377.0;

  /// Height of the painted line that parts the piles from a hand (21.0).
  static const double tableLineHeight = 21.0;

  /// Diameter of the painted circle around a rank on the leaderboard.
  static const double rankCircleSize = 34.0;

  /// Width of the column of round numbers beside the score sheet.
  static const double roundNumberWidth = 34.0;

  /// Height of one row of scores, the smallest comfortable touch target.
  static const double scoreRowHeight = 44.0;

  /// Size at which the felt image tiles: half its pixels, for sharp screens.
  static const double feltTileScale = 2.0;

  /// Size at which the wood image tiles: half its pixels, for sharp screens.
  static const double woodTileScale = 2.0;

  static const int alphaL = 144;
  static const int alphaM = 89;
  static const int alphaH = 55;
  static const int alphaFull = 255;

  static const int dateCharacterLeftSpacePadding = 2;
  static const int negativeNumberMaxLength = 2;

  static const double joinGamePlayerListMaxWidth = 377.0;

  // Button dimensions
  // [NOTE] These values (44, 200) are legacy exceptions to the Fibonacci rule
  // maintained for platform-standard touch targets and layout consistency.
  static const double buttonHeight = 44.0;
  static const double buttonWidth = 200.0;

  // Scale factors
  static const double scaleSmall = 0.89;
  static const double scaleTiny = 0.55;

  // Markdown text scale
  static const double markdownTextScale = 1.2;

  // Animation angles
  static const double wiggleAngle = 0.05;

  // Numeric utilities
  /// Multiplier to convert a [0, 1] fraction to a whole-number percentage.
  static const int percentMultiplier = 100;
}

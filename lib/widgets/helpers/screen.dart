import 'dart:math' as math;
import 'dart:ui';

import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/auth_service.dart';
import 'package:cards/models/app/constants_animation.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/app/identity_service.dart';
import 'package:cards/models/app/locale_controller.dart';
import 'package:cards/models/app/reviewer_access.dart';
import 'package:cards/models/game/backend_model.dart';
import 'package:cards/models/game/leaderboard_service.dart';
import 'package:cards/models/version.dart';
import 'package:cards/utils/logger.dart';
import 'package:cards/widgets/buttons/my_button_rectangle.dart';
import 'package:cards/widgets/helpers/app_bottom_sheet.dart';
import 'package:cards/widgets/helpers/avatar_profile_dialog.dart';
import 'package:cards/widgets/helpers/google_mark_icon.dart';
import 'package:cards/widgets/helpers/initials_dialog.dart';
import 'package:cards/widgets/helpers/player_avatar.dart';
import 'package:cards/widgets/helpers/responsive_layout.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

enum _AccountSignInProvider { google, apple }

/// A scaffold widget that provides a common screen layout with app bar and background
class Screen extends StatefulWidget {
  /// Creates a Screen widget
  ///
  /// [title] - Text shown in app bar
  /// [child] - Main content widget
  /// [isWaiting] - Shows loading indicator when true
  /// [spanFold] - Lets [child] lay itself out across a foldable's fold
  const Screen({
    super.key,
    required this.title,
    required this.child,
    this.onRefresh,
    this.toolbarActions = const [],
    this.getLinkToShare,
    this.rightText = '',
    this.showVersion = false,
    this.spanFold = false,
    this.onBack,
    this.extendBodyToBottomEdge = true,
    required this.isWaiting,
  });

  /// Main content widget displayed in the body
  final Widget child;

  /// When true (the default) the body reaches the bottom edge of the screen,
  /// so scrolling content runs under the home indicator instead of being cut
  /// off above it. The child keeps its content clear of the indicator with
  /// [withBottomInset], as scroll padding or under bottom controls. Set it to
  /// false for a body of fixed controls that should simply stop above it.
  final bool extendBodyToBottomEdge;

  /// Optional callback that returns a string URL/link for sharing
  final String Function()? getLinkToShare;

  /// When true, displays a loading indicator instead of the main content
  final bool isWaiting;

  /// Replaces the app bar's back button action, for screens with steps that
  /// go back one step before leaving; null keeps the default back button.
  final VoidCallback? onBack;

  /// Optional callback function triggered when refresh button is pressed
  final Function? onRefresh;

  /// Optional text shown on right side of app bar (e.g. user name)
  final String rightText;

  /// Whether to show the app version in the app bar
  final bool showVersion;

  /// When false, [child] is kept in one pane of a foldable so that it never
  /// sits on the fold. Set it for screens that place their own panes with
  /// [FoldAwarePanes].
  final bool spanFold;

  /// Title text shown in the app bar
  final String title;

  /// Optional actions displayed before the refresh button in the app bar.
  final List<Widget> toolbarActions;

  /// Resolves up to two initials for avatar fallback rendering.
  static String avatarFallbackInitials({
    required String? displayName,
    required String? email,
  }) {
    final String? trimmedDisplayName = displayName?.trim();
    if (trimmedDisplayName != null && trimmedDisplayName.isNotEmpty) {
      final List<String> displayNameParts = trimmedDisplayName
          .split(RegExp(r'\s+'))
          .where((String part) => part.isNotEmpty)
          .toList();
      if (displayNameParts.length >= ConstLayout.sizeXS.toInt()) {
        return ('${displayNameParts.first.characters.first}'
                '${displayNameParts[1].characters.first}')
            .toUpperCase();
      }

      return trimmedDisplayName.characters
          .take(ConstLayout.sizeXS.toInt())
          .toString()
          .toUpperCase();
    }

    final String? trimmedEmail = email?.trim();
    if (trimmedEmail != null && trimmedEmail.isNotEmpty) {
      final String localPart = trimmedEmail.split('@').first;
      final List<String> emailParts = localPart
          .split(RegExp(r'[._-]+'))
          .where((String part) => part.isNotEmpty)
          .toList();
      if (emailParts.length >= ConstLayout.sizeXS.toInt()) {
        return ('${emailParts.first.characters.first}'
                '${emailParts[1].characters.first}')
            .toUpperCase();
      }

      return localPart.characters
          .take(ConstLayout.sizeXS.toInt())
          .toString()
          .toUpperCase();
    }

    return avatarFallbackText(displayName: displayName, email: email);
  }

  /// Resolves avatar text for users without a profile photo.
  static String avatarFallbackText({
    required String? displayName,
    required String? email,
  }) {
    final String? trimmedDisplayName = displayName?.trim();
    if (trimmedDisplayName != null && trimmedDisplayName.isNotEmpty) {
      return trimmedDisplayName;
    }

    final String? trimmedEmail = email?.trim();
    if (trimmedEmail != null && trimmedEmail.isNotEmpty) {
      return trimmedEmail;
    }

    return '🤔';
  }

  @override
  State<Screen> createState() => _ScreenState();

  /// Signs out, restores the guest session, and returns to the welcome screen.
  static Future<void> signOutToHome({
    required BuildContext context,
    required Future<void> Function() signOut,
    required Future<void> Function() ensureSignedIn,
  }) async {
    await signOut();
    await ensureSignedIn();
    if (!context.mounted) {
      return;
    }
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil('/', (Route<dynamic> _) => false);
  }

  /// Returns [padding] plus the bottom inset of the screen (the home
  /// indicator), for content that reaches the bottom edge.
  static EdgeInsets withBottomInset(BuildContext context, EdgeInsets padding) =>
      padding.copyWith(
        bottom: padding.bottom + MediaQuery.paddingOf(context).bottom,
      );
}

class _ScreenState extends State<Screen> with SingleTickerProviderStateMixin {
  late final AnimationController _ambientAnimationController;
  String? _guestInitials;
  @override
  void initState() {
    super.initState();
    _ambientAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: ConstAnimation.tableTopAmbientDuration,
      ),
    )..repeat();
    _loadGuestInitials();
  }

  @override
  void dispose() {
    _ambientAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _keepClearOfCorners(
        AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
          toolbarHeight: ConstLayout.dialogButtonHeight,
          leading: widget.onBack == null
              ? null
              : BackButton(onPressed: widget.onBack),
          // A centered title would sit on the fold of a foldable held like a book.
          centerTitle:
              ResponsiveLayout.of(context).posture == DevicePosture.book
              ? false
              : null,
          flexibleSpace: DecoratedBox(
            decoration: BoxDecoration(gradient: AppTheme.menuSurfaceGradient()),
            child: const SizedBox.expand(),
          ),
          title: FittedBox(
            fit: BoxFit.scaleDown,
            child: TextTitle(widget.title, color: TextColor.accent),
          ),
          actions: [
            ...widget.toolbarActions,
            if (widget.showVersion)
              TextButton(
                child: const TextBody(packageVersion, color: TextColor.muted),
                onPressed: () async {
                  if (context.mounted) {
                    final AppLocalizations localizations = AppLocalizations.of(
                      context,
                    );
                    Navigator.push(
                      context,
                      PageRouteBuilder(
                        pageBuilder:
                            (
                              BuildContext _,
                              Animation<double> _,
                              Animation<double> _,
                            ) => LicensePage(
                              applicationName: localizations.appTitle,
                              applicationIcon: Image.asset(
                                'assets/app_icon.png',
                                width: ConstLayout.iconXL,
                                height: ConstLayout.iconXL,
                              ),
                              applicationVersion: packageVersion,
                            ),
                      ),
                    );
                  }
                },
              ),

            ///
            /// REFRESH
            ///
            if (widget.onRefresh != null)
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => widget.onRefresh!(),
              ),

            /// USER AVATAR
            if (Firebase.apps.isNotEmpty)
              StreamBuilder<User?>(
                stream: AuthService.authStateChanges(),
                builder: (BuildContext _, AsyncSnapshot<User?> snapshot) {
                  final User? user = snapshot.data;
                  if (user == null) {
                    return const SizedBox.shrink();
                  }

                  return Padding(
                    padding: const EdgeInsets.all(ConstLayout.sizeS),
                    child: _buildAvatar(user),
                  );
                },
              ),

            /// RIGHT SIDE TEXT (User Name)
            if (widget.rightText.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(ConstLayout.paddingS),
                child: TextBody(widget.rightText, color: TextColor.accent),
              ),

            //
            // Share link
            //
            if (widget.getLinkToShare != null)
              IconButton(
                icon: const Icon(Icons.ios_share),
                onPressed: () {
                  SharePlus.instance.share(
                    ShareParams(text: widget.getLinkToShare!()),
                  );
                },
              ),
            SizedBox(width: ConstLayout.sizeM),
          ],
        ),
      ),
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/table_top.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Positioned.fill(child: _buildTableTopAmbientOverlay()),
          // Darkens the table top so text stays readable on its lightest
          // parts and under the moving glow.
          Positioned.fill(
            child: IgnorePointer(
              child: ColoredBox(
                color: Colors.black.withAlpha(
                  ConstAnimation.tableTopScrimAlpha,
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: !widget.extendBodyToBottomEdge,
            child: Column(
              children: [
                if (!isRunningOffLine) _buildBackendBanner(),
                Expanded(child: _buildContent()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds one animated radial glow element for the tabletop ambiance.
  Widget _buildAmbientCircle({
    required Alignment alignment,
    required double diameter,
  }) {
    return Align(
      alignment: alignment,
      child: SizedBox(
        width: diameter,
        height: diameter,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                Colors.white.withAlpha(
                  ConstAnimation.tableTopAmbientCircleAlpha,
                ),
                Colors.white.withAlpha(
                  ConstAnimation.tableTopAmbientCircleAlpha,
                ),
                Colors.transparent,
                Colors.transparent,
              ],
              center: Alignment.center,
              radius: ConstAnimation.tableTopAmbientCircleRadius,
            ),
          ),
        ),
      ),
    );
  }

  /// Builds an avatar for authenticated users with guest and fallback handling.
  Widget _buildAvatar(User user) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final String? guestInitials =
        (_guestInitials != null && _guestInitials!.isNotEmpty)
        ? _guestInitials
        : null;
    final String? initials = user.isAnonymous
        ? guestInitials
        : guestInitials ??
              Screen.avatarFallbackInitials(
                displayName: user.displayName,
                email: user.email,
              );
    final bool hasInitials = initials != null;

    return GestureDetector(
      onTap: () => _showAccountMenu(user),
      child: PlayerAvatar(
        radius: ConstLayout.radiusL,
        photoUrl: user.isAnonymous ? null : user.photoURL,
        initials: initials,
        fallbackIcon: Icons.person_outline,
        backgroundColor: hasInitials
            ? colorScheme.primary
            : colorScheme.surface,
        foregroundColor: hasInitials
            ? colorScheme.onPrimary
            : colorScheme.onSurface,
      ),
    );
  }

  /// Builds the bar shown above the content while the backend does not
  /// answer, with a button that sends requests again.
  Widget _buildBackendBanner() {
    return ListenableBuilder(
      listenable: BackendHealth.instance,
      builder: (BuildContext context, Widget? _) {
        if (!BackendHealth.instance.isUnreachable) {
          return const SizedBox.shrink();
        }
        final AppLocalizations localizations = AppLocalizations.of(context);
        final ColorScheme colorScheme = Theme.of(context).colorScheme;
        return Padding(
          padding: const EdgeInsets.only(
            left: ConstLayout.paddingM,
            top: ConstLayout.paddingM,
            right: ConstLayout.paddingM,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(ConstLayout.radiusM),
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: ConstAnimation.blurSigma,
                sigmaY: ConstAnimation.blurSigma,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colorScheme.surface.withAlpha(ConstLayout.alphaL),
                  borderRadius: BorderRadius.circular(ConstLayout.radiusM),
                  border: Border.all(
                    color: Colors.white.withValues(
                      alpha: ConstAnimation.borderOpacity,
                    ),
                    width: ConstLayout.strokeXS,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(ConstLayout.paddingM),
                  child: Row(
                    spacing: ConstLayout.sizeS,
                    children: [
                      Icon(
                        Icons.cloud_off,
                        size: ConstLayout.iconS,
                        color: colorScheme.error,
                      ),
                      Expanded(
                        child: TextBody(
                          localizations.backendUnreachable,
                          key: const Key('screen.backendBanner'),
                        ),
                      ),
                      MyButtonRectangle.secondary(
                        key: const Key('screen.backendRetry'),
                        width: ConstLayout.iconXL,
                        height: ConstLayout.sizeXL,
                        onTap: _retryBackend,
                        child: TextLabel(localizations.retry),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Builds the body content, kept off the fold unless [Screen.spanFold].
  Widget _buildContent() {
    final Widget content = widget.isWaiting ? _displayWaiting() : widget.child;
    return widget.spanFold ? content : FoldAwarePanes(primary: content);
  }

  /// Builds the moving ambient light overlay shown over the tabletop texture.
  Widget _buildTableTopAmbientOverlay() {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _ambientAnimationController,
        builder: (BuildContext _, Widget? _) {
          final double progress = _ambientAnimationController.value;
          final double shortestSide = MediaQuery.sizeOf(context).shortestSide;
          final double circleSizeHuge =
              shortestSide * (ConstLayout.sizeL / ConstLayout.sizeM);

          return Stack(
            children: [
              _buildAmbientCircle(
                alignment: _orbitAlignment(
                  progress: progress,
                  phaseX: ConstLayout.sizeS / ConstLayout.sizeM,
                  phaseY: ConstLayout.sizeXS / ConstLayout.sizeS,
                  amplitudeX: ConstLayout.scaleSmall,
                  amplitudeY: ConstLayout.scaleTiny,
                ),
                diameter:
                    circleSizeHuge /
                    ConstAnimation.tableTopPrimaryCircleDivisor,
              ),
              _buildAmbientCircle(
                alignment: _orbitAlignment(
                  progress: progress,
                  phaseX:
                      (ConstLayout.sizeS / ConstLayout.sizeM) /
                      ConstAnimation.tableTopSecondaryCircleDivisor,
                  phaseY:
                      (ConstLayout.sizeXS / ConstLayout.sizeS) /
                      ConstAnimation.tableTopSecondaryCircleDivisor,
                  amplitudeX: ConstLayout.scaleSmall,
                  amplitudeY: ConstLayout.scaleTiny,
                ),
                diameter:
                    circleSizeHuge /
                    ConstAnimation.tableTopSecondaryCircleDivisor,
              ),
            ],
          );
        },
      ),
    );
  }

  /// Opens the initials dialog and persists the new value.
  ///
  /// Pre-populates with stored initials when available, otherwise derives them
  /// from [user]'s display name or email as a starting suggestion.
  Future<void> _changeInitials({User? user}) async {
    final existing = await IdentityService.getStoredInitials();
    if (!mounted) return;
    final String prefill = (existing != null && existing.isNotEmpty)
        ? existing
        : Screen.avatarFallbackInitials(
            displayName: user?.displayName,
            email: user?.email,
          );
    final String? result = await showAppBottomSheet<String>(
      context: context,
      builder: (_) => InitialsDialog(initialValue: prefill),
    );
    if (result == null || result.isEmpty) return;
    await IdentityService.saveInitials(result);
    _loadGuestInitials();
  }

  /// Lets the user pick a sign-in provider when multiple account flows exist.
  Future<_AccountSignInProvider?> _chooseAccountSignInProvider(
    AppLocalizations localizations,
  ) async {
    if (!AuthService.supportsAppleSignIn) {
      return _AccountSignInProvider.google;
    }

    return showDialog<_AccountSignInProvider>(
      context: context,
      builder: (BuildContext dialogContext) {
        return SimpleDialog(
          title: Text(localizations.signIn),
          children: [
            SimpleDialogOption(
              onPressed: () => Navigator.of(
                dialogContext,
              ).pop(_AccountSignInProvider.google),
              child: Row(
                spacing: ConstLayout.sizeM,
                children: [
                  const GoogleMarkIcon(),
                  Expanded(child: Text(localizations.identitySignInWithGoogle)),
                ],
              ),
            ),
            SimpleDialogOption(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(_AccountSignInProvider.apple),
              child: Row(
                spacing: ConstLayout.sizeM,
                children: [
                  Icon(Icons.apple, size: ConstLayout.iconS),
                  Expanded(child: Text(localizations.identitySignInWithApple)),
                ],
              ),
            ),
            SimpleDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(localizations.cancel),
            ),
          ],
        );
      },
    );
  }

  /// Streams whether the Corrections admin tool should be offered.
  ///
  /// The tool is web-only and limited to signed-in reviewers.
  Stream<bool> _correctionsAccessStream() {
    if (isRunningOffLine || !kIsWeb) {
      return Stream<bool>.value(false);
    }
    return reviewerAccessStream();
  }

  /// Builds the waiting-state loading indicator used by [Screen].
  Widget _displayWaiting() {
    return SizedBox(
      width: ConstLayout.waitingWidgetSize,
      height: ConstLayout.waitingWidgetSize,
      child: Center(
        child: CupertinoActivityIndicator(
          radius: ConstLayout.sizeXL,
          color: Colors.white,
        ),
      ),
    );
  }

  /// Insets the app bar's title and actions so the rounded corners of a phone
  /// or tablet display never crowd them; its background still spans the
  /// full width.
  ///
  /// The system safe area only covers corners where it reports an inset, so
  /// a display whose top inset is just the status bar (an iPad, an unfolded
  /// iPhone Duo) needs this extra margin.
  PreferredSizeWidget _keepClearOfCorners(AppBar appBar) {
    final MediaQueryData mediaQuery = MediaQuery.of(context);
    final double clearance = ResponsiveLayout.cornerClearance;
    return PreferredSize(
      preferredSize: appBar.preferredSize,
      child: MediaQuery(
        data: mediaQuery.copyWith(
          padding: mediaQuery.padding.copyWith(
            left: math.max(mediaQuery.padding.left, clearance),
            right: math.max(mediaQuery.padding.right, clearance),
          ),
        ),
        child: appBar,
      ),
    );
  }

  /// Loads and caches the guest player initials from shared preferences.
  Future<void> _loadGuestInitials() async {
    final initials = await IdentityService.getStoredInitials();
    if (mounted) setState(() => _guestInitials = initials);
  }

  /// Computes orbital alignment coordinates for ambient overlay animations.
  Alignment _orbitAlignment({
    required double progress,
    required double phaseX,
    required double phaseY,
    required double amplitudeX,
    required double amplitudeY,
  }) {
    final double fullTurn = math.pi * ConstLayout.strokeS;
    final double x = math.sin((progress + phaseX) * fullTurn) * amplitudeX;
    final double y = math.cos((progress + phaseY) * fullTurn) * amplitudeY;
    return Alignment(x, y);
  }

  /// Lets requests through again and reloads the screen when it can.
  void _retryBackend() {
    BackendHealth.instance.reset();
    widget.onRefresh?.call();
  }

  /// Opens the account profile dialog showing user info and settings.
  Future<void> _showAccountMenu(User user) async {
    final String currentLocaleTag = LocaleController.localeTagFor(
      Localizations.localeOf(context),
    );
    final Future<List<LeaderboardStanding>> standings =
        LeaderboardService.standings(user.uid);
    await showAppBottomSheet<void>(
      context: context,
      builder: (BuildContext bottomSheetContext) => StreamBuilder<bool>(
        stream: _correctionsAccessStream(),
        builder: (BuildContext _, AsyncSnapshot<bool> reviewerSnapshot) =>
            AvatarProfileDialog(
              user: user,
              guestInitials: _guestInitials,
              currentLocaleTag: currentLocaleTag,
              onInitialsChanged: (String initials) async {
                await IdentityService.saveInitials(initials);
                await _loadGuestInitials();
              },
              onLocaleChanged: LocaleController.setLocaleTag,
              onSignInTap: () {
                Navigator.of(bottomSheetContext).pop();
                _signIn();
              },
              onSignOutTap: () {
                Navigator.of(bottomSheetContext).pop();
                _signOut();
              },
              onEditInitialsTap: () {
                Navigator.of(bottomSheetContext).pop();
                _changeInitials(user: user);
              },
              standings: standings,
              onLeaderboardTap: () {
                Navigator.of(bottomSheetContext).pop();
                Navigator.pushNamed(context, '/leaderboard');
              },
              onHigTap: kDebugMode
                  ? () {
                      Navigator.of(bottomSheetContext).pop();
                      Navigator.pushNamed(context, '/hig');
                    }
                  : null,
              onCorrectionsTap: reviewerSnapshot.data == true
                  ? () {
                      Navigator.of(bottomSheetContext).pop();
                      Navigator.pushNamed(context, '/corrections');
                    }
                  : null,
            ),
      ),
    );
  }

  /// Shows auth errors without leaving the current screen.
  void _showAuthError(String message) {
    logger.e('Auth error: $message');
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  /// Signs in from the avatar account menu.
  Future<void> _signIn() async {
    final AppLocalizations localizations = AppLocalizations.of(context);

    final _AccountSignInProvider? provider = await _chooseAccountSignInProvider(
      localizations,
    );
    if (!mounted || provider == null) {
      return;
    }

    try {
      switch (provider) {
        case _AccountSignInProvider.google:
          await AuthService.signInWithGoogle();
          break;
        case _AccountSignInProvider.apple:
          await AuthService.signInWithApple();
          break;
      }
    } on FirebaseAuthException catch (error) {
      if (error.code == 'sign_in_canceled') {
        return;
      }

      _showAuthError(
        error.message ??
            (provider == _AccountSignInProvider.apple
                ? localizations.appleSignInFailed
                : localizations.googleSignInFailed),
      );
    } catch (_) {
      _showAuthError(
        provider == _AccountSignInProvider.apple
            ? localizations.appleSignInFailed
            : localizations.googleSignInFailed,
      );
    }
  }

  /// Signs out and restores the anonymous guest session.
  Future<void> _signOut() async {
    final AppLocalizations localizations = AppLocalizations.of(context);
    try {
      await Screen.signOutToHome(
        context: context,
        signOut: AuthService.signOut,
        ensureSignedIn: AuthService.ensureSignedIn,
      );
    } on FirebaseAuthException catch (error) {
      _showAuthError(error.message ?? localizations.signOutFailed);
    } catch (_) {
      _showAuthError(localizations.signOutFailed);
    }
  }
}

import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/auth_service.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/app/identity_service.dart';
import 'package:cards/models/app/locale_controller.dart';
import 'package:cards/models/app/reviewer_access.dart';
import 'package:cards/models/game/backend_model.dart';
import 'package:cards/models/game/leaderboard_service.dart';
import 'package:cards/utils/logger.dart';
import 'package:cards/widgets/helpers/account_details.dart';
import 'package:cards/widgets/helpers/app_bottom_sheet.dart';
import 'package:cards/widgets/helpers/google_mark_icon.dart';
import 'package:cards/widgets/helpers/guest_name_dialog.dart';
import 'package:cards/widgets/helpers/initials_dialog.dart';
import 'package:cards/widgets/helpers/screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

enum _AccountSignInProvider { google, apple }

/// The player's account, full screen: their identity, stats, language, and
/// sign in or out. Opened from the avatar in every screen's app bar.
class AccountScreen extends StatefulWidget {
  /// Creates the account screen.
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  String? _guestInitials;
  String? _guestName;
  Future<List<LeaderboardStanding>>? _standings;

  @override
  void initState() {
    super.initState();
    _loadGuestInitials();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final User? user = AuthService.currentUser;
    return Screen(
      title: localizations.account,
      isWaiting: user == null,
      showAvatar: false,
      child: user == null
          ? const SizedBox.shrink()
          : SingleChildScrollView(
              padding: Screen.withBottomInset(
                context,
                const EdgeInsets.all(ConstLayout.paddingL),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: ConstLayout.mainMenuMaxWidth,
                  ),
                  child: StreamBuilder<bool>(
                    stream: _correctionsAccessStream(),
                    builder: (BuildContext _, AsyncSnapshot<bool> reviewer) =>
                        AccountDetails(
                          user: user,
                          guestInitials: _guestInitials,
                          guestName: user.isAnonymous ? _guestName : null,
                          currentLocaleTag: LocaleController.localeTagFor(
                            Localizations.localeOf(context),
                          ),
                          onLocaleChanged: LocaleController.setLocaleTag,
                          onSignInTap: _signIn,
                          onSignOutTap: _signOut,
                          onEditInitialsTap: () => user.isAnonymous
                              ? _changeGuestName()
                              : _changeInitials(user),
                          signInProvider: AuthService.currentOAuthProviderType,
                          standings: user.isAnonymous
                              ? null
                              : _standings ??= LeaderboardService.standings(
                                  user.uid,
                                ),
                          onLeaderboardTap: () =>
                              Navigator.pushNamed(context, '/leaderboard'),
                          onHigTap: kDebugMode
                              ? () => Navigator.pushNamed(context, '/hig')
                              : null,
                          onCorrectionsTap: reviewer.data == true
                              ? () =>
                                    Navigator.pushNamed(context, '/corrections')
                              : null,
                        ),
                  ),
                ),
              ),
            ),
    );
  }

  /// Lets a guest change the name they play under.
  Future<void> _changeGuestName() async {
    await askGuestName(
      context,
      confirmLabel: AppLocalizations.of(context).save,
    );
    await _loadGuestInitials();
  }

  /// Opens the initials sheet and saves the new value.
  ///
  /// Pre-fills the stored initials when available, otherwise derives them
  /// from [user]'s display name or email as a starting suggestion.
  Future<void> _changeInitials(User user) async {
    final String? existing = await IdentityService.getStoredInitials();
    if (!mounted) return;
    final String prefill = (existing != null && existing.isNotEmpty)
        ? existing
        : Screen.avatarFallbackInitials(
            displayName: user.displayName,
            email: user.email,
          );
    final String? result = await showAppBottomSheet<String>(
      context: context,
      builder: (_) => InitialsDialog(initialValue: prefill),
    );
    if (result == null || result.isEmpty) return;
    await IdentityService.saveInitials(result);
    await _loadGuestInitials();
  }

  /// Lets the player pick a sign-in provider when several are available.
  Future<_AccountSignInProvider?> _chooseSignInProvider(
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
              onPressed: () =>
                  Navigator.of(dialogContext)
                      .pop(_AccountSignInProvider.google),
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
                  const Icon(Icons.apple, size: ConstLayout.iconS),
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

  /// Loads the player's initials, and a guest's name, from this device.
  Future<void> _loadGuestInitials() async {
    final String? initials = await IdentityService.getStoredInitials();
    final String? name = await IdentityService.getGuestName();
    if (mounted) {
      setState(() {
        _guestInitials = initials;
        _guestName = name;
      });
    }
  }

  /// Shows an auth error without leaving the screen.
  void _showAuthError(String message) {
    logger.e('Auth error: $message');
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// Signs in with the provider the player picks.
  Future<void> _signIn() async {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final _AccountSignInProvider? provider = await _chooseSignInProvider(
      localizations,
    );
    if (!mounted || provider == null) return;

    final String failed = provider == _AccountSignInProvider.apple
        ? localizations.appleSignInFailed
        : localizations.googleSignInFailed;
    try {
      switch (provider) {
        case _AccountSignInProvider.google:
          await AuthService.signInWithGoogle();
        case _AccountSignInProvider.apple:
          await AuthService.signInWithApple();
      }
      if (mounted) await askMissingAccountName(context);
      // The avatar now follows the account instead of the guest's name.
      await _loadGuestInitials();
      if (mounted) setState(() => _standings = null);
    } on FirebaseAuthException catch (error) {
      if (error.code == 'sign_in_canceled') return;
      _showAuthError(error.message ?? failed);
    } catch (_) {
      _showAuthError(failed);
    }
  }

  /// Signs out, restores the guest session, and returns to the welcome
  /// screen.
  Future<void> _signOut() async {
    final AppLocalizations localizations = AppLocalizations.of(context);
    try {
      await Screen.signOutToHome(
        context: context,
        signOut: () async {
          await AuthService.signOut();
          // Ask who is playing next instead of reviving an earlier guest.
          await IdentityService.clearGuestName();
        },
        ensureSignedIn: AuthService.ensureSignedIn,
      );
    } on FirebaseAuthException catch (error) {
      _showAuthError(error.message ?? localizations.signOutFailed);
    } catch (_) {
      _showAuthError(localizations.signOutFailed);
    }
  }
}

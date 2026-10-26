import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/app/hig.dart';
import 'package:cards/models/app/locale_controller.dart';
import 'package:cards/models/game/leaderboard_entry.dart';
import 'package:cards/models/game/leaderboard_service.dart';
import 'package:cards/widgets/buttons/my_button_rectangle.dart';
import 'package:cards/widgets/helpers/app_panel.dart';
import 'package:cards/widgets/helpers/player_avatar.dart';
import 'package:cards/widgets/tables/table_summary.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

/// Separates the parts of a stats line.
const String _statsSeparator = ' · ';

/// Layout values for [AccountDetails].
class _AccountDetailsConstants {
  static const double avatarRadius = 55.0; // Fibonacci number
  static const double buttonHeight = 55.0;
  static const double languageSegmentMinWidth = 55.0;
  static const int labelMaxLines = 2;
  static const int initialsSourcePartCount = 2;
  static const int percentScale = 100;
}

/// The player's account: who they are, their stats, the app language, and
/// sign in or out. Shown full screen by the account screen, which supplies
/// the actions.
class AccountDetails extends StatefulWidget {
  /// Creates the details of [user].
  const AccountDetails({
    required this.user,
    required this.guestInitials,
    required this.currentLocaleTag,
    required this.onLocaleChanged,
    required this.onSignInTap,
    required this.onSignOutTap,
    required this.onEditInitialsTap,
    required this.signInProvider,
    this.onCorrectionsTap,
    this.onHigTap,
    this.onLeaderboardTap,
    this.standings,
    super.key,
  });

  /// Current locale tag (for example: en, fr, pt-PT).
  final String currentLocaleTag;

  /// Guest initials (for anonymous users).
  final String? guestInitials;

  /// Opens the corrections reviewer screen; the entry is hidden when null.
  final VoidCallback? onCorrectionsTap;

  /// Called when the edit initials button is tapped.
  final VoidCallback onEditInitialsTap;

  /// Opens the text and button style reference; the entry is hidden when
  /// null, which it is outside debug builds.
  final VoidCallback? onHigTap;

  /// Opens the leaderboard screen; the stats section is hidden when null.
  final VoidCallback? onLeaderboardTap;

  /// Called when the language changes.
  final ValueChanged<String> onLocaleChanged;

  /// Called when a guest taps Sign in.
  final VoidCallback onSignInTap;

  /// Called when a signed-in player taps Sign out.
  final VoidCallback onSignOutTap;

  /// How the player signed in, such as google.com.
  final String signInProvider;

  /// The player's standing per game type, shown in the stats section.
  final Future<List<LeaderboardStanding>>? standings;

  /// The signed-in (or guest) user.
  final User user;

  @override
  State<AccountDetails> createState() => _AccountDetailsState();
}

class _AccountDetailsState extends State<AccountDetails> {
  late String _currentLocaleTag;
  @override
  void initState() {
    super.initState();
    _currentLocaleTag = widget.currentLocaleTag;
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final AppLocalizations localizations = AppLocalizations.of(context);
    final bool isSignedIn = !widget.user.isAnonymous;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ConstLayout.sizeL,
      children: [
        _buildHeader(colorScheme, localizations, isSignedIn),
        if (widget.onLeaderboardTap != null)
          AppPanel(child: _buildStatsSection(colorScheme, localizations)),
        AppPanel(child: _buildLanguageSection(colorScheme, localizations)),
        if (widget.onCorrectionsTap != null)
          MyButtonRectangle.menu(
            icon: Icons.fact_check,
            label: localizations.corrections,
            onTap: widget.onCorrectionsTap!,
          ),
        if (widget.onHigTap != null)
          MyButtonRectangle.menu(
            icon: Icons.style,
            label: higTitle,
            onTap: widget.onHigTap!,
          ),
        MyButtonRectangle.secondary(
          key: const Key('account.signInOut'),
          width: double.infinity,
          height: _AccountDetailsConstants.buttonHeight,
          onTap: isSignedIn ? widget.onSignOutTap : widget.onSignInTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: ConstLayout.sizeS,
            children: [
              Icon(
                isSignedIn ? Icons.logout : Icons.login,
                size: ConstLayout.iconS,
              ),
              Flexible(
                child: TextLabel(
                  isSignedIn ? localizations.signOut : localizations.signIn,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// The avatar with its edit-initials badge, the player's name, their email
  /// and how they signed in.
  Widget _buildHeader(
    ColorScheme colorScheme,
    AppLocalizations localizations,
    bool isSignedIn,
  ) {
    final String? email = widget.user.email;
    return Column(
      spacing: ConstLayout.sizeS,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            PlayerAvatar(
              radius: _AccountDetailsConstants.avatarRadius,
              photoUrl: widget.user.photoURL,
              initials: _displayInitials,
              initialsShape: TextShape.hero,
              backgroundColor: colorScheme.primary,
              foregroundColor: colorScheme.onPrimary,
            ),
            Positioned(
              bottom: ConstLayout.sizeXS,
              right: ConstLayout.sizeXS,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colorScheme.secondary,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  key: const Key('account.editInitials'),
                  tooltip: localizations.editInitials,
                  icon: Icon(Icons.edit, color: colorScheme.onSecondary),
                  onPressed: widget.onEditInitialsTap,
                ),
              ),
            ),
          ],
        ),
        TextTitle(
          widget.user.displayName ?? _displayInitials,
          align: TextAlign.center,
        ),
        if (isSignedIn && email != null && email.isNotEmpty)
          TextBody(email, align: TextAlign.center, color: TextColor.muted),
        TextBody(
          '${localizations.typeOfOAuthUsed}$_statsSeparator'
          '${widget.signInProvider}',
          align: TextAlign.center,
          color: TextColor.muted,
        ),
      ],
    );
  }

  /// The language picker.
  Widget _buildLanguageSection(
    ColorScheme colorScheme,
    AppLocalizations localizations,
  ) {
    final Set<String> availableLocaleTags = _selectableLocales()
        .map(LocaleController.localeTagFor)
        .toSet();
    final Map<String, String> localeLabels = <String, String>{
      'en': localizations.languageEnglish,
      'fr': localizations.languageFrench,
      'es': localizations.languageSpanish,
      'pt-PT': localizations.languagePortuguesePortugal,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ConstLayout.sizeM,
      children: [
        _buildSectionHeader(
          colorScheme,
          Icons.translate,
          localizations.language,
        ),
        SegmentedButton<String>(
          showSelectedIcon: false,
          segments: localeLabels.entries
              .where(
                (MapEntry<String, String> entry) =>
                    availableLocaleTags.contains(entry.key),
              )
              .map(
                (MapEntry<String, String> entry) => ButtonSegment<String>(
                  value: entry.key,
                  // Shape comes from the button's textStyle so the segment
                  // keeps its selected and unselected colors.
                  label: Text(
                    entry.value,
                    textAlign: TextAlign.center,
                    maxLines: _AccountDetailsConstants.labelMaxLines,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          selected: <String>{_currentLocaleTag},
          onSelectionChanged: (Set<String> value) {
            _changeLocale(value.first);
          },
          style: ButtonStyle(
            textStyle: WidgetStatePropertyAll<TextStyle>(
              appTextStyle(context, TextShape.label),
            ),
            padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
              EdgeInsets.symmetric(
                horizontal: ConstLayout.paddingM,
                vertical: ConstLayout.paddingL,
              ),
            ),
            minimumSize: const WidgetStatePropertyAll<Size>(
              Size(
                _AccountDetailsConstants.languageSegmentMinWidth,
                _AccountDetailsConstants.buttonHeight,
              ),
            ),
            side: WidgetStateProperty.resolveWith<BorderSide>((
              Set<WidgetState> states,
            ) {
              if (states.contains(WidgetState.selected)) {
                return BorderSide(
                  color: colorScheme.secondary,
                  width: ConstLayout.strokeS,
                );
              }

              return BorderSide(
                color: colorScheme.secondary.withAlpha(ConstLayout.alphaM),
                width: ConstLayout.strokeXS,
              );
            }),
            shape: const WidgetStatePropertyAll<OutlinedBorder>(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.all(
                  Radius.circular(ConstLayout.radiusM),
                ),
              ),
            ),
            foregroundColor: WidgetStateProperty.resolveWith<Color>((
              Set<WidgetState> states,
            ) {
              if (states.contains(WidgetState.selected)) {
                return colorScheme.onPrimaryContainer;
              }

              return colorScheme.secondary;
            }),
            backgroundColor: WidgetStateProperty.resolveWith<Color>((
              Set<WidgetState> states,
            ) {
              if (states.contains(WidgetState.selected)) {
                return AppTheme.buttonPrimaryTop;
              }

              return AppTheme.buttonInfoBottom.withAlpha(ConstLayout.alphaL);
            }),
            overlayColor: WidgetStateProperty.resolveWith<Color>((
              Set<WidgetState> states,
            ) {
              if (states.contains(WidgetState.pressed)) {
                return colorScheme.secondary.withAlpha(ConstLayout.alphaH);
              }

              return Colors.transparent;
            }),
          ),
        ),
      ],
    );
  }

  /// A panel's title: an accent icon and label.
  Widget _buildSectionHeader(
    ColorScheme colorScheme,
    IconData icon,
    String label,
  ) {
    return Row(
      spacing: ConstLayout.sizeS,
      children: [
        Icon(icon, color: colorScheme.secondary, size: ConstLayout.iconXS),
        Flexible(child: TextLabel(label, color: TextColor.accent)),
      ],
    );
  }

  /// One game type's wins, rank, games played, and win rate.
  Widget _buildStandingRow(
    LeaderboardStanding standing,
    AppLocalizations localizations,
  ) {
    final int? rank = standing.rank;
    final LeaderboardEntry entry = standing.entry;
    final String gameType = gameTypeLabel(standing.gameType, localizations);
    return Row(
      spacing: ConstLayout.sizeM,
      children: [
        Column(
          children: [
            TextHero('${entry.wins}', color: TextColor.accent),
            TextBody(localizations.leaderboardWins),
          ],
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: ConstLayout.sizeXS,
            children: [
              TextTitle(
                rank == null
                    ? gameType
                    : '$gameType$_statsSeparator'
                          '${localizations.leaderboardRank(rank)}',
              ),
              TextBody(
                '${localizations.leaderboardGamesPlayed(entry.gamesPlayed)}'
                '$_statsSeparator'
                '${localizations.leaderboardWinRate((entry.winRate * _AccountDetailsConstants.percentScale).round())}',
                color: TextColor.muted,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// The player's stats per game type, with a shortcut to the leaderboard.
  Widget _buildStatsSection(
    ColorScheme colorScheme,
    AppLocalizations localizations,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ConstLayout.sizeM,
      children: [
        _buildSectionHeader(
          colorScheme,
          Icons.emoji_events,
          localizations.leaderboardMyStats,
        ),
        FutureBuilder<List<LeaderboardStanding>>(
          future: widget.standings,
          builder:
              (
                BuildContext _,
                AsyncSnapshot<List<LeaderboardStanding>> snapshot,
              ) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final List<LeaderboardStanding> standings =
                    (snapshot.data ?? <LeaderboardStanding>[])
                        .where(
                          (LeaderboardStanding standing) =>
                              standing.entry.gamesPlayed > 0,
                        )
                        .toList();
                if (standings.isEmpty) {
                  return TextBody(
                    localizations.leaderboardNoStats,
                    color: TextColor.muted,
                  );
                }
                return Column(
                  spacing: ConstLayout.sizeM,
                  children: [
                    for (final LeaderboardStanding standing in standings)
                      _buildStandingRow(standing, localizations),
                  ],
                );
              },
        ),
        MyButtonRectangle.menu(
          key: const Key('account.leaderboard'),
          icon: Icons.leaderboard,
          label: localizations.leaderboard,
          onTap: widget.onLeaderboardTap!,
        ),
      ],
    );
  }

  void _changeLocale(String localeTag) {
    setState(() => _currentLocaleTag = localeTag);
    widget.onLocaleChanged(localeTag);
  }

  /// Resolves avatar initials from guest initials, display name, or email.
  String get _displayInitials {
    if (widget.guestInitials != null && widget.guestInitials!.isNotEmpty) {
      return widget.guestInitials!;
    }

    final String? displayName = widget.user.displayName;
    if (displayName != null && displayName.isNotEmpty) {
      final List<String> parts = displayName.split(RegExp(r'\s+'));
      if (parts.length >= _AccountDetailsConstants.initialsSourcePartCount) {
        return ('${parts[0][0]}${parts[1][0]}').toUpperCase();
      }
      return displayName.substring(0, 1).toUpperCase();
    }

    final String? email = widget.user.email;
    if (email != null && email.isNotEmpty) {
      final String localPart = email.split('@').first;
      final List<String> parts = localPart.split(RegExp(r'[._-]+'));
      if (parts.length >= _AccountDetailsConstants.initialsSourcePartCount) {
        return ('${parts[0][0]}${parts[1][0]}').toUpperCase();
      }
      return localPart.substring(0, 1).toUpperCase();
    }

    return '👤';
  }

  /// Returns the locales that should be visible in the language picker.
  List<Locale> _selectableLocales() {
    final List<Locale> supportedLocales = AppLocalizations.supportedLocales;

    return supportedLocales.where((Locale locale) {
      final String? countryCode = locale.countryCode;
      if (countryCode != null && countryCode.isNotEmpty) {
        return true;
      }

      return !supportedLocales.any((Locale candidate) {
        final String? candidateCountryCode = candidate.countryCode;
        return candidate.languageCode == locale.languageCode &&
            candidateCountryCode != null &&
            candidateCountryCode.isNotEmpty;
      });
    }).toList();
  }
}

/// Provides a localized Material wrapper for the account details preview.
Widget accountDetailsPreviewWrapper(Widget child) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

final Locale _accountPreviewLocale = AppLocalizations.supportedLocales.first;
final AppLocalizations _accountPreviewLocalizations = lookupAppLocalizations(
  _accountPreviewLocale,
);

@Preview(
  name: 'Account Details',
  group: 'Screens',
  wrapper: accountDetailsPreviewWrapper,
  size: Size(400, 1900),
)
/// Renders the account details preview with a signed-in sample user.
Widget accountDetailsPreview() {
  return AccountDetails(
    user: _AccountPreviewUser(),
    guestInitials: null,
    currentLocaleTag: LocaleController.localeTagFor(_accountPreviewLocale),
    onLocaleChanged: (_) {},
    onSignInTap: () {},
    onSignOutTap: () {},
    onEditInitialsTap: () {},
    signInProvider: 'google.com',
  );
}

final class _AccountPreviewUser implements User {
  @override
  String? get displayName => _accountPreviewLocalizations.fullName;

  @override
  String? get email => _accountPreviewLocalizations.email;

  @override
  bool get isAnonymous => false;

  @override
  String? get photoURL => null;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}

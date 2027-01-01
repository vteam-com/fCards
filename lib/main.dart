import 'dart:async';

import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/locale_controller.dart';
import 'package:cards/models/game/backend_model.dart';
import 'package:cards/models/game/card_medium.dart';
import 'package:cards/models/game/game_lobby.dart';
import 'package:cards/models/game/score_sheet_setup.dart';
import 'package:cards/screens/account/account_screen.dart';
import 'package:cards/screens/debug/hig_screen.dart';
import 'package:cards/screens/game/card_scan_screen.dart';
import 'package:cards/screens/game/corrections_review_screen.dart';
import 'package:cards/screens/keepscore/golf_score_screen.dart';
import 'package:cards/screens/leaderboard/leaderboard_screen.dart';
import 'package:cards/screens/tables/join_table_screen.dart';
import 'package:cards/screens/tables/lobby_screen.dart';
import 'package:cards/screens/tables/start_table_screen.dart';
import 'package:cards/screens/welcome/welcome_screen.dart';
import 'package:cards/utils/logger.dart';
import 'package:cards/widgets/helpers/startup_gate.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';

/// The entry point of the application.
///
/// Shows the welcome screen right away while Firebase starts behind it. Every
/// other screen waits for the backend with [StartupGate].
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(_fontLicenses);
  unawaited(startFirebase());
  runApp(const MyApp());
}

/// The root widget of the application.
///
/// Sets up the application's theme and navigates to the [StartScreen].
class MyApp extends StatelessWidget {
  /// Constructs a new instance of `MyApp` widget.
  ///
  /// The `super.key` parameter is passed to the parent class constructor.
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale?>(
      valueListenable: LocaleController.locale,
      builder: (BuildContext _, Locale? locale, Widget? _) {
        return MaterialApp(
          locale: locale,
          onGenerateTitle: (BuildContext context) {
            return AppLocalizations.of(context).cardsTitle;
          },
          theme: AppTheme.theme,
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          initialRoute: '/',
          routes: {
            '/': (BuildContext _) => const WelcomeScreen(),
            '/scan': _afterStartup((BuildContext _) => const CardScanScreen()),
            '/start': _afterStartup(
              (BuildContext _) =>
                  const StartTableScreen(cards: CardMedium.virtual),
            ),
            '/join': _afterStartup((BuildContext _) => const JoinTableScreen()),
            '/lobby': _afterStartup(
              (BuildContext context) => LobbyScreen(
                lobbyId:
                    ModalRoute.of(context)?.settings.arguments as String? ??
                    Uri.base.queryParameters[lobbyLinkParameter] ??
                    '',
              ),
            ),
            '/score/start': _afterStartup(
              (BuildContext _) =>
                  const StartTableScreen(cards: CardMedium.physical),
            ),
            '/score': _afterStartup((BuildContext context) {
              final Object? arguments = ModalRoute.of(context)
                  ?.settings
                  .arguments;
              return GolfScoreScreen(
                sessionId: arguments is String ? arguments : null,
                setup: arguments is ScoreSheetSetup ? arguments : null,
              );
            }),
            '/corrections': _afterStartup(
              (BuildContext _) => const CorrectionsReviewScreen(),
            ),
            '/hig': _afterStartup((BuildContext _) => const HigScreen()),
            '/account': _afterStartup(
              (BuildContext _) => const AccountScreen(),
            ),
            '/leaderboard': _afterStartup(
              (BuildContext context) => LeaderboardScreen(
                initialTableKey:
                    ModalRoute.of(context)?.settings.arguments as String?,
              ),
            ),
          },
          onGenerateRoute: _handleGeneratedRoute,
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }

  /// Holds a screen back until the backend has started or failed.
  static WidgetBuilder _afterStartup(WidgetBuilder builder) =>
      (BuildContext _) => StartupGate(builder: builder);

  /// Swallows Firebase auth callback routes so they do not break navigation.
  static Route<dynamic>? _handleGeneratedRoute(RouteSettings settings) {
    if (!_isFirebaseAuthCallbackRoute(settings.name)) {
      return null;
    }

    logger.i('Ignoring Firebase auth callback route: ${settings.name}');
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (BuildContext _) => const WelcomeScreen(),
    );
  }

  /// Detects the Firebase web auth redirect route emitted after sign-in.
  static bool _isFirebaseAuthCallbackRoute(String? routeName) {
    if (routeName == null) {
      return false;
    }

    final uri = Uri.tryParse(routeName);
    final deepLinkId = uri?.queryParameters['deep_link_id'];
    return uri?.path == '/link' &&
        deepLinkId != null &&
        deepLinkId.contains('firebaseapp.com/__/auth/');
  }
}

/// Name of the font behind the painted lettering.
const String _paintedFontName = 'Rokkitt';

/// The licence of the painted lettering, for the app's licence page.
Stream<LicenseEntry> _fontLicenses() async* {
  yield LicenseEntryWithLineBreaks(const <String>[
    _paintedFontName,
  ], await rootBundle.loadString('assets/fonts/Rokkitt/OFL.txt'));
}

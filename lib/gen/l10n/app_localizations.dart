import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('pt', 'PT'),
    Locale('pt'),
  ];

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @actionFlip.
  ///
  /// In en, this message translates to:
  /// **'Flip'**
  String get actionFlip;

  /// No description provided for @actionKnock.
  ///
  /// In en, this message translates to:
  /// **'Knock'**
  String get actionKnock;

  /// No description provided for @actionStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get actionStay;

  /// No description provided for @addAnotherPlayer.
  ///
  /// In en, this message translates to:
  /// **'Add another player'**
  String get addAnotherPlayer;

  /// No description provided for @appleSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Apple sign-in failed.'**
  String get appleSignInFailed;

  /// DO NOT TRANSLATE. This is the official brand name.
  ///
  /// In en, this message translates to:
  /// **'VTeam Cards'**
  String get appTitle;

  /// Banner shown on every screen while the backend does not answer requests.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the game server. Showing what is available offline.'**
  String get backendUnreachable;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @cardCountTooltip.
  ///
  /// In en, this message translates to:
  /// **'{count}\\ncards'**
  String cardCountTooltip(int count);

  /// No description provided for @cardFlipThree.
  ///
  /// In en, this message translates to:
  /// **'Flip Three'**
  String get cardFlipThree;

  /// No description provided for @cardFreeze.
  ///
  /// In en, this message translates to:
  /// **'Freeze'**
  String get cardFreeze;

  /// No description provided for @cardSecondChance.
  ///
  /// In en, this message translates to:
  /// **'Second Chance'**
  String get cardSecondChance;

  /// DO NOT TRANSLATE.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get cardsTitle;

  /// No description provided for @chooseTableHint.
  ///
  /// In en, this message translates to:
  /// **'Reopen a table to play with the same group, or start a new one.'**
  String get chooseTableHint;

  /// No description provided for @chooseTableTitle.
  ///
  /// In en, this message translates to:
  /// **'Where are you playing?'**
  String get chooseTableTitle;

  /// No description provided for @clearScores.
  ///
  /// In en, this message translates to:
  /// **'Clear scores'**
  String get clearScores;

  /// No description provided for @closeGame.
  ///
  /// In en, this message translates to:
  /// **'Close Game'**
  String get closeGame;

  /// No description provided for @closeGameHint.
  ///
  /// In en, this message translates to:
  /// **'The winner is saved to the leaderboard and a new game starts.'**
  String get closeGameHint;

  /// No description provided for @closeGameNeedsScores.
  ///
  /// In en, this message translates to:
  /// **'Enter scores for at least 2 players before closing the game.'**
  String get closeGameNeedsScores;

  /// No description provided for @closeGamePickWinner.
  ///
  /// In en, this message translates to:
  /// **'Tied for the lowest score. Tap the winner.'**
  String get closeGamePickWinner;

  /// No description provided for @closeGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Close this game?'**
  String get closeGameTitle;

  /// No description provided for @columnsByRows.
  ///
  /// In en, this message translates to:
  /// **'{columns} x {rows}'**
  String columnsByRows(int columns, int rows);

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @confirmDeleteRound.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete round {round}?'**
  String confirmDeleteRound(int round);

  /// No description provided for @confirmNewGame.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to start a new game? All scores will be lost.'**
  String get confirmNewGame;

  /// No description provided for @continueSheet.
  ///
  /// In en, this message translates to:
  /// **'Continue Current Sheet'**
  String get continueSheet;

  /// No description provided for @corrections.
  ///
  /// In en, this message translates to:
  /// **'Corrections'**
  String get corrections;

  /// No description provided for @correctionsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get correctionsAll;

  /// No description provided for @correctionsApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get correctionsApprove;

  /// No description provided for @correctionsApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get correctionsApproved;

  /// No description provided for @correctionsBackendRequired.
  ///
  /// In en, this message translates to:
  /// **'Corrections review requires backend connectivity.'**
  String get correctionsBackendRequired;

  /// No description provided for @correctionsCorrectedValue.
  ///
  /// In en, this message translates to:
  /// **'Corrected value'**
  String get correctionsCorrectedValue;

  /// No description provided for @correctionsDecisionSaved.
  ///
  /// In en, this message translates to:
  /// **'Review decision saved'**
  String get correctionsDecisionSaved;

  /// No description provided for @correctionsDetectedValue.
  ///
  /// In en, this message translates to:
  /// **'Detected value'**
  String get correctionsDetectedValue;

  /// No description provided for @correctionsNoApproved.
  ///
  /// In en, this message translates to:
  /// **'No approved corrections found.'**
  String get correctionsNoApproved;

  /// No description provided for @correctionsNoData.
  ///
  /// In en, this message translates to:
  /// **'No corrections found.'**
  String get correctionsNoData;

  /// No description provided for @correctionsNoPending.
  ///
  /// In en, this message translates to:
  /// **'No pending corrections to review.'**
  String get correctionsNoPending;

  /// No description provided for @correctionsNoRejected.
  ///
  /// In en, this message translates to:
  /// **'No rejected corrections found.'**
  String get correctionsNoRejected;

  /// No description provided for @correctionsPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get correctionsPending;

  /// No description provided for @correctionsReject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get correctionsReject;

  /// No description provided for @correctionsRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get correctionsRejected;

  /// No description provided for @correctionsReviewerOnly.
  ///
  /// In en, this message translates to:
  /// **'Only users in the reviewer group can access this screen.'**
  String get correctionsReviewerOnly;

  /// No description provided for @correctionsReviewStatus.
  ///
  /// In en, this message translates to:
  /// **'Review status'**
  String get correctionsReviewStatus;

  /// No description provided for @correctionsSubmittedAt.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get correctionsSubmittedAt;

  /// No description provided for @correctionsSubmittedBy.
  ///
  /// In en, this message translates to:
  /// **'Submitted by'**
  String get correctionsSubmittedBy;

  /// No description provided for @correctionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Training Corrections'**
  String get correctionsTitle;

  /// No description provided for @correctionsWebOnly.
  ///
  /// In en, this message translates to:
  /// **'Corrections review is currently available on web.'**
  String get correctionsWebOnly;

  /// No description provided for @deleteLastRow.
  ///
  /// In en, this message translates to:
  /// **'Delete Last Row'**
  String get deleteLastRow;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @editInitials.
  ///
  /// In en, this message translates to:
  /// **'Edit initials'**
  String get editInitials;

  /// No description provided for @editName.
  ///
  /// In en, this message translates to:
  /// **'Edit name'**
  String get editName;

  /// No description provided for @editPlayers.
  ///
  /// In en, this message translates to:
  /// **'Edit players'**
  String get editPlayers;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @errorLoadingScores.
  ///
  /// In en, this message translates to:
  /// **'Error loading scores: {error}'**
  String errorLoadingScores(String error);

  /// No description provided for @eventBusted.
  ///
  /// In en, this message translates to:
  /// **'{player} busted'**
  String eventBusted(String player);

  /// No description provided for @eventDrew.
  ///
  /// In en, this message translates to:
  /// **'{player} drew a card'**
  String eventDrew(String player);

  /// No description provided for @eventFlipped.
  ///
  /// In en, this message translates to:
  /// **'{player} flipped {cards}'**
  String eventFlipped(String player, String cards);

  /// No description provided for @eventFlippedSeven.
  ///
  /// In en, this message translates to:
  /// **'{player} flipped 7 numbers!'**
  String eventFlippedSeven(String player);

  /// No description provided for @eventFroze.
  ///
  /// In en, this message translates to:
  /// **'{player} played Freeze on {target}'**
  String eventFroze(String player, String target);

  /// No description provided for @eventGaveSecondChance.
  ///
  /// In en, this message translates to:
  /// **'{player} gave {target} a second chance'**
  String eventGaveSecondChance(String player, String target);

  /// No description provided for @eventHas31.
  ///
  /// In en, this message translates to:
  /// **'{player} has 31!'**
  String eventHas31(String player);

  /// No description provided for @eventKnocked.
  ///
  /// In en, this message translates to:
  /// **'{player} knocked'**
  String eventKnocked(String player);

  /// No description provided for @eventMadeFlipThree.
  ///
  /// In en, this message translates to:
  /// **'{player} played Flip Three on {target}'**
  String eventMadeFlipThree(String player, String target);

  /// No description provided for @eventSaved.
  ///
  /// In en, this message translates to:
  /// **'A second chance saved {player}'**
  String eventSaved(String player);

  /// No description provided for @eventStayed.
  ///
  /// In en, this message translates to:
  /// **'{player} stayed'**
  String eventStayed(String player);

  /// No description provided for @eventTookDiscard.
  ///
  /// In en, this message translates to:
  /// **'{player} took the {cards}'**
  String eventTookDiscard(String player, String cards);

  /// No description provided for @exit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exit;

  /// No description provided for @finalRound.
  ///
  /// In en, this message translates to:
  /// **'Final round'**
  String get finalRound;

  /// No description provided for @finalRoundBeat.
  ///
  /// In en, this message translates to:
  /// **'Final round: beat {player}'**
  String finalRoundBeat(String player);

  /// No description provided for @finalRoundYouHaveToBeat.
  ///
  /// In en, this message translates to:
  /// **'Final Round. {turnText}. You have to beat {attacker}'**
  String finalRoundYouHaveToBeat(String turnText, String attacker);

  /// No description provided for @findTableByName.
  ///
  /// In en, this message translates to:
  /// **'Find a table by name'**
  String get findTableByName;

  /// DO NOT TRANSLATE. This is the official brand name.
  ///
  /// In en, this message translates to:
  /// **'Flip 7'**
  String get flip7;

  /// No description provided for @flip7Hint.
  ///
  /// In en, this message translates to:
  /// **'7 different numbers, no repeats'**
  String get flip7Hint;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @gameClosed.
  ///
  /// In en, this message translates to:
  /// **'Game Closed'**
  String get gameClosed;

  /// No description provided for @gameClosedWinner.
  ///
  /// In en, this message translates to:
  /// **'{name} wins!'**
  String gameClosedWinner(String name);

  /// No description provided for @gameOver.
  ///
  /// In en, this message translates to:
  /// **'Game Over'**
  String get gameOver;

  /// No description provided for @gameOverTitle.
  ///
  /// In en, this message translates to:
  /// **'GAME OVER'**
  String get gameOverTitle;

  /// No description provided for @gameRules.
  ///
  /// In en, this message translates to:
  /// **'Game Rules'**
  String get gameRules;

  /// No description provided for @gamesWon.
  ///
  /// In en, this message translates to:
  /// **'Games Won'**
  String get gamesWon;

  /// No description provided for @golf9Cards.
  ///
  /// In en, this message translates to:
  /// **'9 Cards'**
  String get golf9Cards;

  /// No description provided for @golf9CardsFull.
  ///
  /// In en, this message translates to:
  /// **'Golf 9 Cards'**
  String get golf9CardsFull;

  /// No description provided for @googleSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed.'**
  String get googleSignInFailed;

  /// No description provided for @guest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get guest;

  /// No description provided for @guestNamePrompt.
  ///
  /// In en, this message translates to:
  /// **'Others see this name at the table, and it can stay in the table\'s history. Pick one nobody else there is using.'**
  String get guestNamePrompt;

  /// No description provided for @guestNameTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s your name?'**
  String get guestNameTitle;

  /// No description provided for @guestStatsNote.
  ///
  /// In en, this message translates to:
  /// **'Guests get no stats or leaderboard spot, and nothing moves to an account later. Your name can stay in the history of tables you play at. This device remembers it for next time.'**
  String get guestStatsNote;

  /// No description provided for @guestTablesNote.
  ///
  /// In en, this message translates to:
  /// **'Guests have no list of tables. Sign in to keep yours.'**
  String get guestTablesNote;

  /// No description provided for @guideDiscard.
  ///
  /// In en, this message translates to:
  /// **'Tap the card to throw away.'**
  String get guideDiscard;

  /// No description provided for @guideDraw.
  ///
  /// In en, this message translates to:
  /// **'Draw a card from either pile'**
  String get guideDraw;

  /// No description provided for @guideDrawOrKnock.
  ///
  /// In en, this message translates to:
  /// **'Draw a card from either pile, or knock.'**
  String get guideDrawOrKnock;

  /// No description provided for @guideFlip.
  ///
  /// In en, this message translates to:
  /// **'Flip one of your hidden cards'**
  String get guideFlip;

  /// No description provided for @guideFlipFirst.
  ///
  /// In en, this message translates to:
  /// **'Flip your first card.'**
  String get guideFlipFirst;

  /// No description provided for @guideFlipOrStay.
  ///
  /// In en, this message translates to:
  /// **'Flip another card, or stay and keep your points.'**
  String get guideFlipOrStay;

  /// No description provided for @guideFlipThree.
  ///
  /// In en, this message translates to:
  /// **'Who has to flip three cards?'**
  String get guideFlipThree;

  /// No description provided for @guideFreeze.
  ///
  /// In en, this message translates to:
  /// **'Who has to stop now?'**
  String get guideFreeze;

  /// No description provided for @guideLastTurn.
  ///
  /// In en, this message translates to:
  /// **'{player} knocked. This is your last turn.'**
  String guideLastTurn(String player);

  /// No description provided for @guideSecondChance.
  ///
  /// In en, this message translates to:
  /// **'You already have one. Who gets this second chance?'**
  String get guideSecondChance;

  /// No description provided for @guideSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap it with one of your cards'**
  String get guideSwap;

  /// No description provided for @guideSwapOrDiscard.
  ///
  /// In en, this message translates to:
  /// **'Swap it with one of your cards, or discard it'**
  String get guideSwapOrDiscard;

  /// No description provided for @handPoints.
  ///
  /// In en, this message translates to:
  /// **'Your hand: {points}'**
  String handPoints(int points);

  /// No description provided for @identityChangeableLater.
  ///
  /// In en, this message translates to:
  /// **'You can change this later'**
  String get identityChangeableLater;

  /// No description provided for @identityFirstSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Others see this name at the table.'**
  String get identityFirstSubtitle;

  /// No description provided for @identityFirstTitle.
  ///
  /// In en, this message translates to:
  /// **'Who are you?'**
  String get identityFirstTitle;

  /// No description provided for @identityHostHint.
  ///
  /// In en, this message translates to:
  /// **'You\'re the host.'**
  String get identityHostHint;

  /// No description provided for @identityJoinHint.
  ///
  /// In en, this message translates to:
  /// **'You have a link or table name.'**
  String get identityJoinHint;

  /// No description provided for @identitySignInWithApple.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Apple'**
  String get identitySignInWithApple;

  /// No description provided for @identitySignInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get identitySignInWithGoogle;

  /// No description provided for @instructionsFlip7.
  ///
  /// In en, this message translates to:
  /// **'- Aim for the most points. The first round that ends with someone at 200 decides the game.\n- On your turn, flip a card or stay. Staying keeps the points in front of you.\n- Flip a number you already have and you bust: no points this round.\n- Seven different numbers end the round at once and earn 15 extra points.\n- There is one 1, two 2s, and so on up to twelve 12s, and a single 0.\n- **x2** doubles your numbers. **+2** to **+10** are added after that.\n- **Freeze**: the player you pick stops and keeps their points.\n- **Flip Three**: the player you pick flips three cards.\n- **Second Chance**: saves you once from a repeated number.\n\n\nLearn more [Flip 7](https://www.geekyhobbies.com/flip-7-rules/)'**
  String get instructionsFlip7;

  /// No description provided for @instructionsFrenchCards9.
  ///
  /// In en, this message translates to:
  /// **'- Aim for the lowest score.\n- Choose a card from either the Deck or Discard pile.\n- Swap the chosen card with a card in your 3x3 grid, or discard it and flip over one of your face-down cards.\n- Three cards of the same rank in a row or column score zero.\n- The first player to reveal all nine cards challenges others, claiming the lowest score.\n- If someone else has an equal or lower score, the challenger doubles their points!\n- Players are eliminated after busting 100 points.\n\n\nLearn more [Wikipedia](https://en.wikipedia.org/wiki/Golf_(card_game))'**
  String get instructionsFrenchCards9;

  /// No description provided for @instructionsSkyjo.
  ///
  /// In en, this message translates to:
  /// **'- Aim for the lowest score.\n- Choose a card from either the Deck or Discard pile.\n- Swap the chosen card with a card in your 4x3 grid, or discard it and flip over one of your face-down cards.\n- When 3 cards of the same rank are lined up in a column they are moved to the discard pile.\n- The first player to reveal all their cards challenges others, claiming the lowest score.\n- If someone else has an equal or lower score, the challenger doubles their points!\n\n\nLearn more [Skyjo](https://www.geekyhobbies.com/how-to-play-skyjo-card-game-rules-and-instructions/)'**
  String get instructionsSkyjo;

  /// No description provided for @instructionsThirtyOne.
  ///
  /// In en, this message translates to:
  /// **'- Everyone holds 3 cards. Only your best suit counts: an ace is 11, a face card 10, the others their number.\n- On your turn, draw a card from either pile, then throw one away. A card taken from the discard pile can\'t go straight back.\n- Instead of drawing, you can knock. Everyone else then has one more turn.\n- The lowest hand loses a life; if several tie for lowest, each of them does.\n- If the player who knocked is lowest alone, they lose 2 lives. If they tie for lowest, they are safe.\n- Exactly 31 ends the round at once, and everyone else loses a life.\n- You start with 3 lives. With none left you get one last chance. The last player left wins.\n\n\nLearn more [31](https://www.pagat.com/draw/scat.html)'**
  String get instructionsThirtyOne;

  /// No description provided for @invitePlayerWithQr.
  ///
  /// In en, this message translates to:
  /// **'Invite a player with QR'**
  String get invitePlayerWithQr;

  /// No description provided for @itsPlayersTurn.
  ///
  /// In en, this message translates to:
  /// **'It\'s {player}\'s turn'**
  String itsPlayersTurn(String player);

  /// No description provided for @itsYourTurn.
  ///
  /// In en, this message translates to:
  /// **'It\'s your turn {player}'**
  String itsYourTurn(String player);

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @joinExistingGame.
  ///
  /// In en, this message translates to:
  /// **'Join a Game'**
  String get joinExistingGame;

  /// No description provided for @joinGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Join Game'**
  String get joinGameTitle;

  /// No description provided for @joinScoreSheet.
  ///
  /// In en, this message translates to:
  /// **'Join a Score Sheet'**
  String get joinScoreSheet;

  /// No description provided for @joinScoreSheetHint.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code or enter the table name'**
  String get joinScoreSheetHint;

  /// No description provided for @joinScoreSheetPrompt.
  ///
  /// In en, this message translates to:
  /// **'Scan the host\'s QR code with your camera, or enter the table name shown on their score sheet.'**
  String get joinScoreSheetPrompt;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// DO NOT TRANSLATE. Language selector badge with representative flag and locale code.
  ///
  /// In en, this message translates to:
  /// **'🇬🇧\nEN'**
  String get languageEnglish;

  /// DO NOT TRANSLATE. Language selector badge with representative flag and locale code.
  ///
  /// In en, this message translates to:
  /// **'🇫🇷\nFR'**
  String get languageFrench;

  /// DO NOT TRANSLATE. Language selector badge with representative flag and locale code.
  ///
  /// In en, this message translates to:
  /// **'🇵🇹\nPT'**
  String get languagePortuguesePortugal;

  /// DO NOT TRANSLATE. Language selector badge with representative flag and locale code.
  ///
  /// In en, this message translates to:
  /// **'🇪🇸\nES'**
  String get languageSpanish;

  /// No description provided for @last.
  ///
  /// In en, this message translates to:
  /// **'LAST'**
  String get last;

  /// No description provided for @lastChance.
  ///
  /// In en, this message translates to:
  /// **'Last chance'**
  String get lastChance;

  /// No description provided for @leaderboard.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderboard;

  /// No description provided for @leaderboardAverage.
  ///
  /// In en, this message translates to:
  /// **'Avg {score}'**
  String leaderboardAverage(String score);

  /// No description provided for @leaderboardBest.
  ///
  /// In en, this message translates to:
  /// **'Best {score}'**
  String leaderboardBest(int score);

  /// No description provided for @leaderboardChooseTable.
  ///
  /// In en, this message translates to:
  /// **'Choose a Table'**
  String get leaderboardChooseTable;

  /// No description provided for @leaderboardEmpty.
  ///
  /// In en, this message translates to:
  /// **'No games recorded yet. Finish a game to get on the board.'**
  String get leaderboardEmpty;

  /// No description provided for @leaderboardGamesPlayed.
  ///
  /// In en, this message translates to:
  /// **'{count} played'**
  String leaderboardGamesPlayed(int count);

  /// No description provided for @leaderboardGlobal.
  ///
  /// In en, this message translates to:
  /// **'Global'**
  String get leaderboardGlobal;

  /// No description provided for @leaderboardHint.
  ///
  /// In en, this message translates to:
  /// **'See who wins the most'**
  String get leaderboardHint;

  /// No description provided for @leaderboardMyStats.
  ///
  /// In en, this message translates to:
  /// **'My Stats'**
  String get leaderboardMyStats;

  /// No description provided for @leaderboardNoStats.
  ///
  /// In en, this message translates to:
  /// **'Finish a game to start your stats.'**
  String get leaderboardNoStats;

  /// No description provided for @leaderboardNoTables.
  ///
  /// In en, this message translates to:
  /// **'Your tables show up here after you finish a game.'**
  String get leaderboardNoTables;

  /// No description provided for @leaderboardRank.
  ///
  /// In en, this message translates to:
  /// **'Rank #{rank}'**
  String leaderboardRank(int rank);

  /// No description provided for @leaderboardTables.
  ///
  /// In en, this message translates to:
  /// **'My Tables'**
  String get leaderboardTables;

  /// No description provided for @leaderboardWinRate.
  ///
  /// In en, this message translates to:
  /// **'{percent}% won'**
  String leaderboardWinRate(int percent);

  /// No description provided for @leaderboardWins.
  ///
  /// In en, this message translates to:
  /// **'Wins'**
  String get leaderboardWins;

  /// No description provided for @livesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} life} other{{count} lives}}'**
  String livesCount(int count);

  /// No description provided for @livesLeft.
  ///
  /// In en, this message translates to:
  /// **'Lives Left'**
  String get livesLeft;

  /// No description provided for @lobbyAddPlayer.
  ///
  /// In en, this message translates to:
  /// **'Add a player'**
  String get lobbyAddPlayer;

  /// No description provided for @lobbyInviteHint.
  ///
  /// In en, this message translates to:
  /// **'Friends can also join with the table name or a shared link.'**
  String get lobbyInviteHint;

  /// No description provided for @newGame.
  ///
  /// In en, this message translates to:
  /// **'New Game'**
  String get newGame;

  /// No description provided for @newTable.
  ///
  /// In en, this message translates to:
  /// **'New Table'**
  String get newTable;

  /// No description provided for @newTableForThisGroup.
  ///
  /// In en, this message translates to:
  /// **'New table for this group. Its name is yours to change.'**
  String get newTableForThisGroup;

  /// No description provided for @nextRound.
  ///
  /// In en, this message translates to:
  /// **'Next Round'**
  String get nextRound;

  /// No description provided for @noCardsAvailableToDraw.
  ///
  /// In en, this message translates to:
  /// **'No cards available to draw!'**
  String get noCardsAvailableToDraw;

  /// No description provided for @noOne.
  ///
  /// In en, this message translates to:
  /// **'No one'**
  String get noOne;

  /// No description provided for @noOpenTables.
  ///
  /// In en, this message translates to:
  /// **'No open tables right now.'**
  String get noOpenTables;

  /// No description provided for @noTablesYet.
  ///
  /// In en, this message translates to:
  /// **'You have no tables for this game yet.'**
  String get noTablesYet;

  /// No description provided for @notAllowed.
  ///
  /// In en, this message translates to:
  /// **'Not allowed!'**
  String get notAllowed;

  /// No description provided for @notYourTurn.
  ///
  /// In en, this message translates to:
  /// **'It\'s not your turn!'**
  String get notYourTurn;

  /// No description provided for @pileDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get pileDiscard;

  /// No description provided for @pileDraw.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get pileDraw;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play Again'**
  String get playAgain;

  /// No description provided for @playAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Play as a guest'**
  String get playAsGuest;

  /// No description provided for @playAsGuestHint.
  ///
  /// In en, this message translates to:
  /// **'Just a name. No stats saved.'**
  String get playAsGuestHint;

  /// No description provided for @player.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get player;

  /// No description provided for @playerCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 player} other{{count} players}}'**
  String playerCount(int count);

  /// No description provided for @playerIsPlaying.
  ///
  /// In en, this message translates to:
  /// **'{player} is playing'**
  String playerIsPlaying(String player);

  /// No description provided for @players.
  ///
  /// In en, this message translates to:
  /// **'Players'**
  String get players;

  /// No description provided for @playerWonTimesAtTable.
  ///
  /// In en, this message translates to:
  /// **'{player} won {count} times at table {table}'**
  String playerWonTimesAtTable(String player, int count, String table);

  /// No description provided for @playForAction.
  ///
  /// In en, this message translates to:
  /// **'Play for {player}'**
  String playForAction(String player);

  /// No description provided for @playForConfirm.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playForConfirm;

  /// No description provided for @playForHint.
  ///
  /// In en, this message translates to:
  /// **'Do it only when they are away or need help. Their cards show here until this turn ends.'**
  String get playForHint;

  /// No description provided for @playForStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get playForStop;

  /// No description provided for @playForTitle.
  ///
  /// In en, this message translates to:
  /// **'Play for {player}?'**
  String playForTitle(String player);

  /// No description provided for @playingAs.
  ///
  /// In en, this message translates to:
  /// **'Playing as {name}'**
  String playingAs(String name);

  /// No description provided for @playingAsGuestHint.
  ///
  /// In en, this message translates to:
  /// **'No stats saved. See why to sign in.'**
  String get playingAsGuestHint;

  /// No description provided for @playingFor.
  ///
  /// In en, this message translates to:
  /// **'Playing for {player}'**
  String playingFor(String player);

  /// No description provided for @playInPerson.
  ///
  /// In en, this message translates to:
  /// **'Play in Person'**
  String get playInPerson;

  /// No description provided for @playInPersonDescription.
  ///
  /// In en, this message translates to:
  /// **'Play with real cards. One person keeps score, or everyone updates the same score sheet.'**
  String get playInPersonDescription;

  /// No description provided for @playInPersonHint.
  ///
  /// In en, this message translates to:
  /// **'Real cards, the app keeps score'**
  String get playInPersonHint;

  /// No description provided for @playModeTitle.
  ///
  /// In en, this message translates to:
  /// **'How are you playing?'**
  String get playModeTitle;

  /// No description provided for @playOnline.
  ///
  /// In en, this message translates to:
  /// **'Play Online'**
  String get playOnline;

  /// No description provided for @playOnlineDescription.
  ///
  /// In en, this message translates to:
  /// **'Everyone sees virtual cards on their own device. Scores are counted for you.'**
  String get playOnlineDescription;

  /// No description provided for @playOnlineHint.
  ///
  /// In en, this message translates to:
  /// **'Virtual cards, automatic scoring'**
  String get playOnlineHint;

  /// No description provided for @readyToPlayPlayersAtTable.
  ///
  /// In en, this message translates to:
  /// **'Ready to play! {count} players at table.'**
  String readyToPlayPlayersAtTable(int count);

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @removePlayer.
  ///
  /// In en, this message translates to:
  /// **'Remove Player'**
  String get removePlayer;

  /// No description provided for @removePlayerConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove \"{playerName}\"?'**
  String removePlayerConfirmation(String playerName);

  /// Button on the backend banner that sends requests again.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @roundOver.
  ///
  /// In en, this message translates to:
  /// **'Round over'**
  String get roundOver;

  /// No description provided for @roundPoints.
  ///
  /// In en, this message translates to:
  /// **'This round: {points}'**
  String roundPoints(int points);

  /// No description provided for @rounds.
  ///
  /// In en, this message translates to:
  /// **'{count} Rounds'**
  String rounds(int count);

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveResultAndNewGame.
  ///
  /// In en, this message translates to:
  /// **'Close Game & Save Result'**
  String get saveResultAndNewGame;

  /// No description provided for @scanCameraError.
  ///
  /// In en, this message translates to:
  /// **'Camera error: '**
  String get scanCameraError;

  /// No description provided for @scanCard.
  ///
  /// In en, this message translates to:
  /// **'Count Cards'**
  String get scanCard;

  /// No description provided for @scanCardHint.
  ///
  /// In en, this message translates to:
  /// **'Total a hand with the camera'**
  String get scanCardHint;

  /// No description provided for @scanCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Count Cards'**
  String get scanCardTitle;

  /// No description provided for @scanCorrectCardValueTitle.
  ///
  /// In en, this message translates to:
  /// **'Correct Card Value'**
  String get scanCorrectCardValueTitle;

  /// No description provided for @scanCorrectionRequiresSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with an account to correct card values.'**
  String get scanCorrectionRequiresSignIn;

  /// No description provided for @scanCorrectionSaved.
  ///
  /// In en, this message translates to:
  /// **'Correction saved for model retraining'**
  String get scanCorrectionSaved;

  /// No description provided for @scanFailedDecode.
  ///
  /// In en, this message translates to:
  /// **'Failed to decode captured image.'**
  String get scanFailedDecode;

  /// No description provided for @scanMacosPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'On macOS, choose a card photo from your library to scan.'**
  String get scanMacosPhotoHint;

  /// No description provided for @scanModelError.
  ///
  /// In en, this message translates to:
  /// **'Could not load model: '**
  String get scanModelError;

  /// No description provided for @scanModelLoading.
  ///
  /// In en, this message translates to:
  /// **'Model is still loading — please wait.'**
  String get scanModelLoading;

  /// No description provided for @scanNoCameraFound.
  ///
  /// In en, this message translates to:
  /// **'No camera found on this device.'**
  String get scanNoCameraFound;

  /// No description provided for @scanQrToJoin.
  ///
  /// In en, this message translates to:
  /// **'Scan to join this table.'**
  String get scanQrToJoin;

  /// No description provided for @scanRankAce.
  ///
  /// In en, this message translates to:
  /// **'A (1)'**
  String get scanRankAce;

  /// No description provided for @scanRankAceTitle.
  ///
  /// In en, this message translates to:
  /// **'Ace (1)'**
  String get scanRankAceTitle;

  /// No description provided for @scanRankJack.
  ///
  /// In en, this message translates to:
  /// **'J (11)'**
  String get scanRankJack;

  /// No description provided for @scanRankJackTitle.
  ///
  /// In en, this message translates to:
  /// **'Jack (11)'**
  String get scanRankJackTitle;

  /// DO NOT TRANSLATE. Joker is the universal card game term.
  ///
  /// In en, this message translates to:
  /// **'Joker (-2)'**
  String get scanRankJoker;

  /// No description provided for @scanRankKing.
  ///
  /// In en, this message translates to:
  /// **'K (0)'**
  String get scanRankKing;

  /// No description provided for @scanRankKingTitle.
  ///
  /// In en, this message translates to:
  /// **'King (0)'**
  String get scanRankKingTitle;

  /// No description provided for @scanRankQueen.
  ///
  /// In en, this message translates to:
  /// **'Q (12)'**
  String get scanRankQueen;

  /// No description provided for @scanRankQueenTitle.
  ///
  /// In en, this message translates to:
  /// **'Queen (12)'**
  String get scanRankQueenTitle;

  /// No description provided for @scanTapToCorrect.
  ///
  /// In en, this message translates to:
  /// **'Tap a card value bubble to correct it'**
  String get scanTapToCorrect;

  /// No description provided for @scanWebPhotoHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a card photo from your device to scan.'**
  String get scanWebPhotoHint;

  /// No description provided for @scoreSheetNotFound.
  ///
  /// In en, this message translates to:
  /// **'No score sheet found for that table name.'**
  String get scoreSheetNotFound;

  /// No description provided for @selectTableToJoin.
  ///
  /// In en, this message translates to:
  /// **'Select a Table to Join'**
  String get selectTableToJoin;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signInBenefitProfile.
  ///
  /// In en, this message translates to:
  /// **'Your photo on the leaderboard'**
  String get signInBenefitProfile;

  /// No description provided for @signInBenefitStats.
  ///
  /// In en, this message translates to:
  /// **'Keep your stats on any device'**
  String get signInBenefitStats;

  /// No description provided for @signInBenefitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Why sign in?'**
  String get signInBenefitsTitle;

  /// No description provided for @signInBenefitTables.
  ///
  /// In en, this message translates to:
  /// **'Reopen your tables anywhere'**
  String get signInBenefitTables;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign out failed.'**
  String get signOutFailed;

  /// DO NOT TRANSLATE. This is the official brand name.
  ///
  /// In en, this message translates to:
  /// **'Skyjo'**
  String get skyjo;

  /// No description provided for @startGame.
  ///
  /// In en, this message translates to:
  /// **'Start Game'**
  String get startGame;

  /// No description provided for @starting.
  ///
  /// In en, this message translates to:
  /// **'Starting'**
  String get starting;

  /// No description provided for @startNewGameWithQr.
  ///
  /// In en, this message translates to:
  /// **'Start with QR'**
  String get startNewGameWithQr;

  /// No description provided for @startScoreSheet.
  ///
  /// In en, this message translates to:
  /// **'Start a Score Sheet'**
  String get startScoreSheet;

  /// No description provided for @startScoreSheetHint.
  ///
  /// In en, this message translates to:
  /// **'Keep score alone or share a QR code'**
  String get startScoreSheetHint;

  /// No description provided for @startTable.
  ///
  /// In en, this message translates to:
  /// **'Start a Table'**
  String get startTable;

  /// No description provided for @statusBrb.
  ///
  /// In en, this message translates to:
  /// **'BRB'**
  String get statusBrb;

  /// No description provided for @statusBusted.
  ///
  /// In en, this message translates to:
  /// **'Bust'**
  String get statusBusted;

  /// No description provided for @statusFeelingGood.
  ///
  /// In en, this message translates to:
  /// **'Feeling Good!'**
  String get statusFeelingGood;

  /// No description provided for @statusFrozen.
  ///
  /// In en, this message translates to:
  /// **'Frozen'**
  String get statusFrozen;

  /// No description provided for @statusKnocked.
  ///
  /// In en, this message translates to:
  /// **'Knocked'**
  String get statusKnocked;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @statusOhNo.
  ///
  /// In en, this message translates to:
  /// **'Oh NO!'**
  String get statusOhNo;

  /// No description provided for @statusOut.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get statusOut;

  /// No description provided for @statusStayed.
  ///
  /// In en, this message translates to:
  /// **'Stayed'**
  String get statusStayed;

  /// No description provided for @statusThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking...'**
  String get statusThinking;

  /// No description provided for @statusVoila.
  ///
  /// In en, this message translates to:
  /// **'Voila!'**
  String get statusVoila;

  /// No description provided for @table.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get table;

  /// No description provided for @tableForThisGroup.
  ///
  /// In en, this message translates to:
  /// **'This group already plays at this table.'**
  String get tableForThisGroup;

  /// No description provided for @tableLabel.
  ///
  /// In en, this message translates to:
  /// **'Table: \"{table}\"'**
  String tableLabel(String table);

  /// No description provided for @tableNameTaken.
  ///
  /// In en, this message translates to:
  /// **'Another table already uses that name.'**
  String get tableNameTaken;

  /// No description provided for @tableNotFound.
  ///
  /// In en, this message translates to:
  /// **'No table found with that name.'**
  String get tableNotFound;

  /// No description provided for @tableRename.
  ///
  /// In en, this message translates to:
  /// **'Rename Table'**
  String get tableRename;

  /// DO NOT TRANSLATE. This is the official brand name.
  ///
  /// In en, this message translates to:
  /// **'31'**
  String get thirtyOne;

  /// No description provided for @thirtyOneHint.
  ///
  /// In en, this message translates to:
  /// **'3 cards, closest to 31 in one suit'**
  String get thirtyOneHint;

  /// No description provided for @thisGame.
  ///
  /// In en, this message translates to:
  /// **'This Game'**
  String get thisGame;

  /// No description provided for @typeOfOAuthUsed.
  ///
  /// In en, this message translates to:
  /// **'Type of OAuth used'**
  String get typeOfOAuthUsed;

  /// No description provided for @waitForYourTurnSmiley.
  ///
  /// In en, this message translates to:
  /// **'Wait for your turn :)'**
  String get waitForYourTurnSmiley;

  /// No description provided for @waitingDiscard.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {player} to throw away a card.'**
  String waitingDiscard(String player);

  /// No description provided for @waitingDrawOrKnock.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {player} to draw or knock.'**
  String waitingDrawOrKnock(String player);

  /// No description provided for @waitingFlipOrStay.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {player} to flip or stay.'**
  String waitingFlipOrStay(String player);

  /// No description provided for @waitingLastTurn.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {player} to take their last turn.'**
  String waitingLastTurn(String player);

  /// No description provided for @waitingTarget.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {player} to choose who gets {card}.'**
  String waitingTarget(String player, String card);

  /// No description provided for @waitingForMorePlayers.
  ///
  /// In en, this message translates to:
  /// **'Waiting for more players to join...'**
  String get waitingForMorePlayers;

  /// No description provided for @waitYourTurn.
  ///
  /// In en, this message translates to:
  /// **'Wait your turn!'**
  String get waitYourTurn;

  /// No description provided for @whatTypeOfGame.
  ///
  /// In en, this message translates to:
  /// **'What type of game?'**
  String get whatTypeOfGame;

  /// No description provided for @whoIsPlayingHint.
  ///
  /// In en, this message translates to:
  /// **'Add everyone at the table. We\'ll find your table for this game, or start a new one.'**
  String get whoIsPlayingHint;

  /// No description provided for @whoIsPlayingQrHint.
  ///
  /// In en, this message translates to:
  /// **'Players who scan join this sheet. You can also type names below.'**
  String get whoIsPlayingQrHint;

  /// No description provided for @whoIsPlayingTitle.
  ///
  /// In en, this message translates to:
  /// **'Who is playing?'**
  String get whoIsPlayingTitle;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @youAreDone.
  ///
  /// In en, this message translates to:
  /// **'You are done.'**
  String get youAreDone;

  /// No description provided for @yourTurn.
  ///
  /// In en, this message translates to:
  /// **'Your turn'**
  String get yourTurn;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'fr', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'PT':
            return AppLocalizationsPtPt();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

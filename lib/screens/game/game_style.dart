import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/gen/l10n/app_localizations_en.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/card/card_dimensions.dart';
import 'package:cards/models/card/card_model_french.dart';
import 'package:cards/models/game/game_constants.dart';
import 'package:cards/models/game/game_model.dart';
import 'package:cards/models/game/game_styles.dart';
import 'package:cards/models/table_game/flip7_card.dart';
import 'package:cards/models/table_game/thirty_one_card.dart';
import 'package:cards/widgets/cards/card_widget.dart';
import 'package:cards/widgets/cards/round_card.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher_string.dart';

/// File: game_style.dart
///
/// This file defines the models and widgets for different game styles in a card game application.
/// It includes GameStyle enum, GameStyle widget, functions to get card lists,
/// instructions, and other utility functions related to game settings.

/// A StatelessWidget representing the game style UI.
///
/// Displays game instructions and available cards for the selected game style.
class GameStyle extends StatelessWidget {
  /// Creates a GameStyle widget.
  ///
  /// The [style] parameter determines which game variant to display.
  const GameStyle({super.key, required this.style});
  static const double _cardHeight =
      CardDimensions.height / GameConstants.cardDisplayDivisor;

  /// The selected game style to display.
  final GameStyles style;
  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations =
        Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizationsEn();
    return Column(
      children: [
        Expanded(
          child: Markdown(
            selectable: true,
            styleSheet: MarkdownStyleSheet(
              textScaler: TextScaler.linear(ConstLayout.markdownTextScale),
            ),
            data: gameInstructions(style, localizations),
            onTapLink: (_ /* text */, href, _ /* title */) async {
              if (href != null) {
                await launchUrlString(href);
              }
            },
          ),
        ),
        showAllCards(),
      ],
    );
  }

  /// Retrieves all French Cards based on the game rules.
  ///
  /// Returns a [List<CardModel>] containing all French cards including
  /// special cards and standard ranked cards.
  List<CardModel> getAllFrenchCards() {
    List<CardModel> cards = [];
    cards.add(
      CardModel(
        suit: '*',
        rank: '§',
        value: GameConstants.skyjoSpecialValue,
        isRevealed: false,
      ),
    );
    cards.add(
      CardModel(
        suit: '*',
        rank: '§',
        value: GameConstants.skyjoSpecialValue,
        isRevealed: true,
      ),
    );
    int suit = 0;
    for (String rank in CardModelFrench.ranks) {
      cards.add(
        CardModel(
          suit: CardModelFrench.suits[suit],
          rank: rank,
          value: CardModelFrench.getValue(rank),
          isRevealed: true,
        ),
      );
      suit++;
      if (suit == CardModelFrench.suits.length) {
        suit = 0;
      }
    }
    return cards;
  }

  /// Retrieves all Skyjo Cards based on the game rules.
  ///
  /// Returns a [List<CardModel>] containing all Skyjo cards with values
  /// ranging from -2 to 12.
  List<CardModel> getAllSkyjoCards() {
    List<CardModel> cards = [];
    cards.add(CardModel(suit: '', rank: '1', value: 1, isRevealed: false));

    for (
      int rank = GameConstants.skyjoRankMin;
      rank <= GameConstants.skyjoRankMax;
      rank++
    ) {
      cards.add(
        CardModel(
          suit: '',
          rank: rank.toString(),
          value: rank,
          isRevealed: true,
        ),
      );
    }
    return cards;
  }

  /// Displays all cards based on the selected game style.
  ///
  /// Returns a [Widget] containing a wrapped layout of all available cards
  /// for the current game style.
  Widget showAllCards() {
    return Wrap(
      spacing: ConstLayout.sizeM,
      runSpacing: ConstLayout.sizeM,
      children: switch (style) {
        GameStyles.frenchCards9 => _gridCards(getAllFrenchCards()),
        GameStyles.skyjo => _gridCards(getAllSkyjoCards()),
        GameStyles.flip7 => _roundCards(Flip7Card.deck().toSet()),
        GameStyles.thirtyOne => _roundCards(<String>[
          for (final (int index, String rank) in ThirtyOneCard.ranks.indexed)
            '$rank${ThirtyOneCard.suits[index % ThirtyOneCard.suits.length]}',
        ]),
      },
    );
  }

  /// Small views of the cards of a game with a grid of cards.
  static List<Widget> _gridCards(List<CardModel> cards) => <Widget>[
    for (final CardModel card in cards)
      SizedBox(
        width: RoundCard.widthFor(_cardHeight),
        height: _cardHeight,
        child: CardWidget(card: card),
      ),
  ];

  /// Small views of the cards of Flip 7 or 31.
  static List<Widget> _roundCards(Iterable<String> cards) => <Widget>[
    for (final String card in cards) RoundCard(card: card, height: _cardHeight),
  ];
}

/// Returns the instructions for a given game style.
///
/// Takes a [GameStyles] parameter and returns a formatted string containing
/// the rules and instructions for that game variant.
String gameInstructions(GameStyles style, AppLocalizations localizations) {
  switch (style) {
    case GameStyles.frenchCards9:
      return localizations.instructionsFrenchCards9;
    case GameStyles.skyjo:
      return localizations.instructionsSkyjo;
    case GameStyles.flip7:
      return localizations.instructionsFlip7;
    case GameStyles.thirtyOne:
      return localizations.instructionsThirtyOne;
  }
}

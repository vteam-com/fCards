import 'package:cards/models/card/card_model.dart';
import 'package:cards/models/game/game_constants.dart';

const String _noGridMessage = 'Not a game with a grid of cards';

enum GameStyles {
  /// Classic French cards with a 9x9 grid and special rules.
  frenchCards9,

  /// Skyjo card game style with specific rules.
  skyjo,

  /// Flip cards without repeating a number; most points win.
  flip7,

  /// Three cards, closest to 31 in one suit; also called Scat or Blitz.
  thirtyOne;

  /// Whether every player has a grid of cards and the lowest score wins.
  /// These games also have a score sheet for physical cards.
  bool get isGridGame => this == frenchCards9 || this == skyjo;

  /// The games with a grid of cards.
  static List<GameStyles> get gridGames =>
      values.where((GameStyles style) => style.isGridGame).toList();
}

/// Configuration for a specific game style
class GameStyleConfig {
  /// Number of cards to reveal at startup
  final int cardsToReveal;

  /// Number of cards to deal to each player
  final int cardsToDeal;

  /// Number of decks required for the given number of players
  final int decks;

  const GameStyleConfig({
    required this.cardsToReveal,
    required this.cardsToDeal,
    required this.decks,
  });
}

/// Returns the complete configuration for a given game style
///
/// Takes a [GameStyles] parameter and [numberOfPlayers] to return
/// a comprehensive configuration object for the game.
GameStyleConfig getGameStyleConfig(GameStyles style, int numberOfPlayers) {
  switch (style) {
    case GameStyles.frenchCards9:
      return GameStyleConfig(
        cardsToReveal: CardModel.frenchCardsRevealCount,
        cardsToDeal: GameConstants.standardCardCount,
        decks: GameConstants.calculateDecks(numberOfPlayers),
      );
    case GameStyles.skyjo:
      return GameStyleConfig(
        cardsToReveal: CardModel.skyjoRevealCount,
        cardsToDeal: GameConstants.skyjoCardCount,
        decks: 1,
      );
    case GameStyles.flip7:
    case GameStyles.thirtyOne:
      throw ArgumentError.value(style, 'style', _noGridMessage);
  }
}

/// Returns the number of decks required for a given game style and number of players.
///
/// Takes a [GameStyles] parameter and [numberOfPlayers] to calculate
/// how many card decks are needed for the game.
@Deprecated('Use getGameStyleConfig().decks instead')
int numberOfDecks(GameStyles style, int numberOfPlayers) {
  switch (style) {
    case GameStyles.frenchCards9:
      return GameConstants.calculateDecks(numberOfPlayers);
    case GameStyles.skyjo:
      return 1;
    case GameStyles.flip7:
    case GameStyles.thirtyOne:
      throw ArgumentError.value(style, 'style', _noGridMessage);
  }
}

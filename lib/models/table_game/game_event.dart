const String _typeNode = 'type';
const String _playerNode = 'player';
const String _targetNode = 'target';
const String _cardsNode = 'cards';
const String _cardSeparator = ',';

/// What can happen at a table, told to everyone who plays.
enum GameEventType {
  /// Drew an unseen card.
  drew,

  /// Took the top card of the discard pile.
  tookDiscard,

  /// Knocked, so everyone else has one turn left.
  knocked,

  /// Holds exactly 31.
  has31,

  /// Turned over number, bonus or action cards.
  flipped,

  /// Turned over a number they already had.
  busted,

  /// Kept playing thanks to a second chance.
  saved,

  /// Stopped and kept the points of the round.
  stayed,

  /// Stopped another player, or themselves.
  froze,

  /// Made a player flip three cards.
  madeFlipThree,

  /// Gave a second chance away.
  gaveSecondChance,

  /// Turned over seven different numbers.
  flippedSeven,
}

/// Something a player did since the last move, to tell the others.
class GameEvent {
  /// Creates an event of [player], an index in the seat order.
  const GameEvent(
    this.type, {
    required this.player,
    int? target,
    this.cards = const <String>[],
  }) : target = target ?? player;

  /// Reads an event from a saved game.
  factory GameEvent.fromJson(Map<String, dynamic> json) => GameEvent(
    GameEventType.values.byName(json[_typeNode] as String),
    player: (json[_playerNode] as num).toInt(),
    target: (json[_targetNode] as num?)?.toInt(),
    cards: splitCards(json[_cardsNode]),
  );

  /// The cards involved, if any.
  final List<String> cards;

  /// Seat of the player who acted.
  final int player;

  /// Seat of the player it happened to, often [player].
  final int target;

  /// What happened.
  final GameEventType type;

  /// Writes the event for a saved game.
  Map<String, Object> toJson() => <String, Object>{
    _typeNode: type.name,
    _playerNode: player,
    _targetNode: target,
    _cardsNode: joinCards(cards),
  };

  /// Writes [cards] as one text; the database drops empty lists.
  static String joinCards(List<String> cards) => cards.join(_cardSeparator);

  /// Reads the cards written by [joinCards].
  static List<String> splitCards(Object? value) =>
      value is String && value.isNotEmpty
      ? value.split(_cardSeparator)
      : <String>[];
}

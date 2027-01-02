import 'dart:math';

import 'package:cards/models/game/game_styles.dart';
import 'package:cards/models/table_game/table_game.dart';
import 'package:cards/models/table_game/thirty_one_card.dart';

export 'package:cards/models/table_game/table_game.dart';
export 'package:cards/models/table_game/thirty_one_card.dart';

const String _phaseNode = 'phase';
const String _actingNode = 'turn';
const String _knockerNode = 'knocker';
const String _firstNode = 'first';
const String _stockNode = 'stock';
const String _discardsNode = 'discards';
const String _fromDiscardNode = 'fromDiscard';
const String _handNode = 'hand';
const String _livesNode = 'lives';
const String _lostNode = 'lost';

/// Steps of a game of 31.
enum ThirtyOnePhase {
  /// The player draws, takes the discard, or knocks.
  draw,

  /// The player holds four cards and discards one.
  discard,

  /// The hands are open and lives were lost.
  roundOver,

  /// One player is left.
  gameOver,
}

/// 31, also called Scat or Blitz.
///
/// Three cards each; the best total in one suit counts. The lowest hand of
/// each round loses a life and the last player left wins. Knocking gives
/// everyone else one more turn, and costs two lives when the knocker alone is
/// lowest. Exactly 31 ends the round at once and everyone else loses a life.
/// With no lives left a player stays in until they lose once more.
class ThirtyOneGame extends TableGame {
  /// Creates a game; call [startGame] to deal.
  ThirtyOneGame({
    required super.roomName,
    required super.tableId,
    required super.tableName,
    required super.loginUserName,
    required super.names,
    super.random,
  }) : super(gameStyle: GameStyles.thirtyOne);

  /// Lives everyone starts with.
  static const int startLives = 3;

  /// Cards in a hand between turns.
  static const int handSize = 3;

  /// Lives value of a player who is out; zero is the last chance.
  static const int outLives = -1;

  static const int _playersPerDeck = 9;
  static const int _knockerPenalty = 2;
  static const int _nobody = -1;

  /// Thrown-away cards, the top one last.
  List<String> discards = <String>[];

  /// Cards of every player; four for the one who has to discard.
  List<List<String>> hands = <List<String>>[];

  /// Seat of the player who knocked this round, or -1.
  int knockerIndex = _nobody;

  /// Lives of every player; see [outLives].
  List<int> lives = <int>[];

  /// Lives everyone lost in the round that just ended.
  List<int> livesLost = <int>[];

  /// The step the game is at.
  ThirtyOnePhase phase = ThirtyOnePhase.draw;

  /// Cards left to draw.
  List<String> stock = <String>[];

  int _acting = 0;
  int _firstPlayer = _nobody;
  bool _fromDiscard = false;

  @override
  int get actingIndex => _acting;

  @override
  bool get isGameOver => phase == ThirtyOnePhase.gameOver;

  @override
  bool get isRoundOver => phase == ThirtyOnePhase.roundOver || isGameOver;

  @override
  List<int> get scores => <int>[for (final int count in lives) max(0, count)];

  @override
  int get winnerIndex => lives.indexWhere((int count) => count > outLives);

  /// Whether the acting player may knock now.
  bool get canKnock => phase == ThirtyOnePhase.draw && knockerIndex == _nobody;

  /// Whether the player at [index] still plays.
  bool isIn(int index) => lives[index] > outLives;

  /// Points of the player at [index].
  int pointsOf(int index) => ThirtyOneCard.handPoints(hands[index]);

  /// Whether the acting player may discard card [index] of their hand; a card
  /// just taken from the discard pile may not go straight back.
  bool canDiscard(int index) =>
      phase == ThirtyOnePhase.discard &&
      index >= 0 &&
      index < hands[_acting].length &&
      !(_fromDiscard && index == handSize);

  /// Draws the top card of the stock.
  void drawFromStock() {
    if (phase != ThirtyOnePhase.draw) {
      return;
    }
    if (stock.isEmpty) {
      _refillStock();
    }
    _take(stock.removeLast(), GameEventType.drew);
  }

  /// Takes the top card of the discard pile.
  void takeDiscard() {
    if (phase != ThirtyOnePhase.draw || discards.isEmpty) {
      return;
    }
    _take(discards.removeLast(), GameEventType.tookDiscard);
  }

  /// Discards card [index] of the acting player and ends their turn.
  void discard(int index) {
    if (!canDiscard(index)) {
      return;
    }
    discards.add(hands[_acting].removeAt(index));
    if (pointsOf(_acting) == ThirtyOneCard.bestPoints) {
      _declare31(<int>[_acting]);
    } else {
      _endTurn();
    }
    commit();
  }

  /// Ends the acting player's turn and gives everyone else one more.
  void knock() {
    if (!canKnock) {
      return;
    }
    knockerIndex = _acting;
    events = <GameEvent>[GameEvent(GameEventType.knocked, player: _acting)];
    _endTurn();
    commit();
  }

  @override
  void dealRound() {
    stock = <String>[
      for (int i = 0; i <= (playerCount - 1) ~/ _playersPerDeck; i++)
        ...ThirtyOneCard.deck(),
    ]..shuffle(random);
    hands = <List<String>>[
      for (int i = 0; i < playerCount; i++)
        isIn(i) ? _takeFromStock(handSize) : <String>[],
    ];
    discards = _takeFromStock(1);
    livesLost = List<int>.filled(playerCount, 0);
    knockerIndex = _nobody;
    _fromDiscard = false;
    _firstPlayer = _nextIn(_firstPlayer);
    _acting = _firstPlayer;
    phase = ThirtyOnePhase.draw;
    final List<int> dealt31 = <int>[
      for (int i = 0; i < playerCount; i++)
        if (pointsOf(i) == ThirtyOneCard.bestPoints) i,
    ];
    if (dealt31.isNotEmpty) {
      _declare31(dealt31);
    }
  }

  @override
  void resetPlayers() {
    lives = List<int>.filled(playerCount, startLives);
    livesLost = List<int>.filled(playerCount, 0);
    hands = List<List<String>>.generate(playerCount, (int _) => <String>[]);
    _firstPlayer = _nobody;
  }

  @override
  void loadPlayer(int index, Map<String, dynamic> json) {
    hands[index] = GameEvent.splitCards(json[_handNode]);
    lives[index] = (json[_livesNode] as num).toInt();
    livesLost[index] = (json[_lostNode] as num).toInt();
  }

  @override
  void loadGame(Map<String, dynamic> json) {
    phase = ThirtyOnePhase.values.byName(json[_phaseNode] as String);
    _acting = (json[_actingNode] as num).toInt();
    _firstPlayer = (json[_firstNode] as num).toInt();
    _fromDiscard = json[_fromDiscardNode] as bool;
    knockerIndex = (json[_knockerNode] as num).toInt();
    stock = GameEvent.splitCards(json[_stockNode]);
    discards = GameEvent.splitCards(json[_discardsNode]);
  }

  @override
  bool isFinished(Map<String, dynamic> json) =>
      json[_phaseNode] == ThirtyOnePhase.gameOver.name;

  @override
  Map<String, Object> playerState(int index) => <String, Object>{
    _handNode: GameEvent.joinCards(hands[index]),
    _livesNode: lives[index],
    _lostNode: livesLost[index],
  };

  @override
  Map<String, Object> gameState() => <String, Object>{
    _phaseNode: phase.name,
    _actingNode: _acting,
    _firstNode: _firstPlayer,
    _fromDiscardNode: _fromDiscard,
    _knockerNode: knockerIndex,
    _stockNode: GameEvent.joinCards(stock),
    _discardsNode: GameEvent.joinCards(discards),
  };

  /// Ends the round for [holders] of 31: everyone else loses a life.
  void _declare31(List<int> holders) {
    events = <GameEvent>[
      for (final int index in holders)
        GameEvent(GameEventType.has31, player: index),
    ];
    _finishRound(<int, int>{
      for (int i = 0; i < playerCount; i++)
        if (isIn(i) && !holders.contains(i)) i: 1,
    });
  }

  /// Passes the turn on, or compares the hands once it is back at the knocker.
  void _endTurn() {
    final int next = _nextIn(_acting);
    if (next == knockerIndex) {
      _compareHands();
      return;
    }
    _acting = next;
    _fromDiscard = false;
    phase = ThirtyOnePhase.draw;
  }

  /// Takes lives from the lowest hand after a knock. A knocker who ties for
  /// lowest is safe; one who is lowest alone loses two.
  void _compareHands() {
    events = <GameEvent>[
      GameEvent(GameEventType.knocked, player: knockerIndex),
    ];
    final List<int> seats = <int>[
      for (int i = 0; i < playerCount; i++)
        if (isIn(i)) i,
    ];
    final int lowest = seats.map(pointsOf).reduce(min);
    final List<int> losers = <int>[
      for (final int seat in seats)
        if (pointsOf(seat) == lowest) seat,
    ];
    if (losers.length > 1) {
      losers.remove(knockerIndex);
    }
    _finishRound(<int, int>{
      for (final int seat in losers)
        seat: seat == knockerIndex ? _knockerPenalty : 1,
    });
  }

  /// Takes the [lost] lives by seat, and ends the game with one player left.
  void _finishRound(Map<int, int> lost) {
    livesLost = List<int>.filled(playerCount, 0);
    lost.forEach((int seat, int count) {
      livesLost[seat] = count;
      lives[seat] = max(outLives, lives[seat] - count);
    });
    final int left = lives.where((int count) => count > outLives).length;
    phase = left == 1 ? ThirtyOnePhase.gameOver : ThirtyOnePhase.roundOver;
  }

  /// Seat of the next player still in after [seat].
  int _nextIn(int seat) {
    int next = (seat + 1) % playerCount;
    while (!isIn(next)) {
      next = (next + 1) % playerCount;
    }
    return next;
  }

  /// Shuffles all but the top discard back into the stock.
  void _refillStock() {
    final String top = discards.removeLast();
    stock = discards..shuffle(random);
    discards = <String>[top];
  }

  /// Adds [card] to the acting hand; they discard next.
  void _take(String card, GameEventType type) {
    _fromDiscard = type == GameEventType.tookDiscard;
    hands[_acting].add(card);
    events = <GameEvent>[
      GameEvent(
        type,
        player: _acting,
        // What came from the stock is for its player only.
        cards: _fromDiscard ? <String>[card] : const <String>[],
      ),
    ];
    phase = ThirtyOnePhase.discard;
    commit();
  }

  List<String> _takeFromStock(int count) => <String>[
    for (int i = 0; i < count; i++) stock.removeLast(),
  ];
}

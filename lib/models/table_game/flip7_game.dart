import 'dart:math';

import 'package:cards/models/game/game_styles.dart';
import 'package:cards/models/table_game/flip7_card.dart';
import 'package:cards/models/table_game/flip7_forced_flips.dart';
import 'package:cards/models/table_game/flip7_status.dart';
import 'package:cards/models/table_game/table_game.dart';

export 'package:cards/models/table_game/flip7_card.dart';
export 'package:cards/models/table_game/flip7_status.dart';
export 'package:cards/models/table_game/table_game.dart';

const String _phaseNode = 'phase';
const String _turnNode = 'turn';
const String _firstNode = 'first';
const String _dealtNode = 'dealt';
const String _stockNode = 'stock';
const String _discardsNode = 'discards';
const String _forcedNode = 'forced';
const String _waitingNode = 'waiting';
const String _chooserNode = 'chooser';
const String _cardNode = 'card';
const String _cardsNode = 'cards';
const String _statusNode = 'status';
const String _totalNode = 'total';

/// Steps of a game of Flip 7.
enum Flip7Phase {
  /// The acting player flips a card or stays.
  play,

  /// The acting player picks who gets the action card they turned over.
  chooseTarget,

  /// The points of the round are in.
  roundOver,

  /// Somebody won.
  gameOver,
}

/// Flip 7: flip cards one by one, and stop before a number comes twice.
///
/// Seven different numbers end the round and earn a bonus. Action cards are
/// played the moment they turn up, also during the deal. The player with the
/// most points wins once a round ends with someone at [winningTotal]; a tie
/// at the top plays another round.
class Flip7Game extends TableGame {
  /// Creates a game; call [startGame] to deal.
  Flip7Game({
    required super.roomName,
    required super.tableId,
    required super.tableName,
    required super.loginUserName,
    required super.names,
    super.random,
  }) : super(gameStyle: GameStyles.flip7);

  /// Points that end the game.
  static const int winningTotal = 200;

  static const int _forcedFlipCount = 3;

  /// Fewer than the official 18, so that the cards never run out.
  static const int _playersPerDeck = 12;
  static const int _nobody = -1;

  /// Cards in front of every player; a busted hand ends with the repeat.
  List<List<String>> hands = <List<String>>[];

  /// The step the game is at.
  Flip7Phase phase = Flip7Phase.play;

  /// How every player stands this round.
  List<Flip7Status> statuses = <Flip7Status>[];

  /// Cards left to flip.
  List<String> stock = <String>[];

  /// Points of every player from the finished rounds.
  List<int> totals = <int>[];

  int _chooser = _nobody;
  int _dealtCount = 0;
  List<String> _discards = <String>[];
  int _firstPlayer = _nobody;
  List<Flip7ForcedFlips> _forced = <Flip7ForcedFlips>[];
  String _pendingCard = '';
  int _turn = 0;

  /// Action cards to play next, each with the seat of who turned it over.
  List<(int, String)> _waiting = <(int, String)>[];

  @override
  int get actingIndex => phase == Flip7Phase.chooseTarget ? _chooser : _turn;

  @override
  bool get isGameOver => phase == Flip7Phase.gameOver;

  @override
  bool get isRoundOver => phase == Flip7Phase.roundOver || isGameOver;

  @override
  List<int> get scores => totals;

  @override
  int get winnerIndex => totals.indexOf(totals.reduce(max));

  /// The action card that needs a target, while in [Flip7Phase.chooseTarget].
  String get pendingCard => _pendingCard;

  /// Whether the acting player may stay: not before they have a card.
  bool get canStay => phase == Flip7Phase.play && hands[_turn].isNotEmpty;

  /// Seats the pending action card can go to.
  List<int> get targets => phase == Flip7Phase.chooseTarget
      ? _targetsFor(_pendingCard)
      : const <int>[];

  /// Points the player at [index] has this round; a busted hand has none.
  int pointsOf(int index) => statuses[index] == Flip7Status.busted
      ? 0
      : Flip7Card.points(hands[index]);

  /// Flips one card for the acting player.
  void flip() {
    if (phase != Flip7Phase.play) {
      return;
    }
    events = <GameEvent>[];
    _giveCard(_turn);
    _passTurn();
    _resolve();
    commit();
  }

  /// Keeps the acting player's points and ends the round for them.
  void stay() {
    if (!canStay) {
      return;
    }
    events = <GameEvent>[GameEvent(GameEventType.stayed, player: _turn)];
    statuses[_turn] = Flip7Status.stayed;
    _passTurn();
    _resolve();
    commit();
  }

  /// Gives the pending action card to the player at [target].
  void chooseTarget(int target) {
    if (!targets.contains(target)) {
      return;
    }
    events = <GameEvent>[];
    final int chooser = _chooser;
    final String card = _pendingCard;
    _chooser = _nobody;
    _pendingCard = '';
    phase = Flip7Phase.play;
    _playAction(chooser, card, target);
    _resolve();
    commit();
  }

  @override
  void dealRound() {
    for (final List<String> hand in hands) {
      _discards.addAll(hand);
    }
    hands = List<List<String>>.generate(playerCount, (int _) => <String>[]);
    statuses = List<Flip7Status>.filled(playerCount, Flip7Status.playing);
    _forced = <Flip7ForcedFlips>[];
    _waiting = <(int, String)>[];
    _firstPlayer = (_firstPlayer + 1) % playerCount;
    _turn = _firstPlayer;
    _dealtCount = 0;
    phase = Flip7Phase.play;
    _resolve();
  }

  @override
  void resetPlayers() {
    totals = List<int>.filled(playerCount, 0);
    hands = List<List<String>>.generate(playerCount, (int _) => <String>[]);
    statuses = List<Flip7Status>.filled(playerCount, Flip7Status.playing);
    stock = <String>[
      for (int i = 0; i <= (playerCount - 1) ~/ _playersPerDeck; i++)
        ...Flip7Card.deck(),
    ]..shuffle(random);
    _discards = <String>[];
    _firstPlayer = _nobody;
    _chooser = _nobody;
    _pendingCard = '';
  }

  @override
  void loadPlayer(int index, Map<String, dynamic> json) {
    hands[index] = GameEvent.splitCards(json[_cardsNode]);
    statuses[index] = Flip7Status.values.byName(json[_statusNode] as String);
    totals[index] = (json[_totalNode] as num).toInt();
  }

  @override
  void loadGame(Map<String, dynamic> json) {
    phase = Flip7Phase.values.byName(json[_phaseNode] as String);
    _turn = (json[_turnNode] as num).toInt();
    _firstPlayer = (json[_firstNode] as num).toInt();
    _dealtCount = (json[_dealtNode] as num).toInt();
    _chooser = (json[_chooserNode] as num).toInt();
    _pendingCard = json[_cardNode] as String;
    stock = GameEvent.splitCards(json[_stockNode]);
    _discards = GameEvent.splitCards(json[_discardsNode]);
    _forced = <Flip7ForcedFlips>[
      for (final dynamic flips
          in json[_forcedNode] as List<dynamic>? ?? <dynamic>[])
        Flip7ForcedFlips.fromJson(flips as Map<String, dynamic>),
    ];
    _waiting = <(int, String)>[
      for (final dynamic action
          in json[_waitingNode] as List<dynamic>? ?? <dynamic>[])
        (
          ((action as Map<String, dynamic>)[_chooserNode] as num).toInt(),
          action[_cardNode] as String,
        ),
    ];
  }

  @override
  bool isFinished(Map<String, dynamic> json) =>
      json[_phaseNode] == Flip7Phase.gameOver.name;

  @override
  Map<String, Object> playerState(int index) => <String, Object>{
    _cardsNode: GameEvent.joinCards(hands[index]),
    _statusNode: statuses[index].name,
    _totalNode: totals[index],
  };

  @override
  Map<String, Object> gameState() => <String, Object>{
    _phaseNode: phase.name,
    _turnNode: _turn,
    _firstNode: _firstPlayer,
    _dealtNode: _dealtCount,
    _chooserNode: _chooser,
    _cardNode: _pendingCard,
    _stockNode: GameEvent.joinCards(stock),
    _discardsNode: GameEvent.joinCards(_discards),
    _forcedNode: <Object>[
      for (final Flip7ForcedFlips flips in _forced) flips.toJson(),
    ],
    _waitingNode: <Object>[
      for (final (int chooser, String card) in _waiting)
        <String, Object>{_chooserNode: chooser, _cardNode: card},
    ],
  };

  bool _isPlaying(int index) => statuses[index] == Flip7Status.playing;

  bool get _hasSeven => hands.indexed.any(
    ((int, List<String>) hand) =>
        _isPlaying(hand.$1) &&
        Flip7Card.countNumbers(hand.$2) >= Flip7Card.numbersToWin,
  );

  /// Plays on until a player has to decide something or the round is over:
  /// first forced flips, then action cards, then the deal, then a turn.
  void _resolve() {
    while (phase == Flip7Phase.play) {
      if (_hasSeven || !statuses.contains(Flip7Status.playing)) {
        _finishRound();
      } else if (_forced.isNotEmpty) {
        _continueForcedFlips();
      } else if (_waiting.isNotEmpty) {
        final (int chooser, String card) = _waiting.removeAt(0);
        _offerAction(chooser, card);
      } else if (_dealtCount < playerCount) {
        final int seat = (_firstPlayer + _dealtCount) % playerCount;
        _dealtCount++;
        if (_isPlaying(seat) && hands[seat].isEmpty) {
          _giveCard(seat);
        }
      } else {
        if (!_isPlaying(_turn)) {
          _passTurn();
        }
        return;
      }
    }
  }

  /// Takes the next forced card, or ends a Flip Three and lines up the
  /// action cards it turned over, unless that player busted.
  void _continueForcedFlips() {
    final Flip7ForcedFlips flips = _forced.last;
    if (flips.remaining > 0 && _isPlaying(flips.player)) {
      flips.remaining--;
      _giveCard(flips.player, flips: flips);
      return;
    }
    _forced.removeLast();
    if (statuses[flips.player] == Flip7Status.busted) {
      _discards.addAll(flips.deferred);
    } else {
      _waiting.insertAll(0, <(int, String)>[
        for (final String card in flips.deferred) (flips.player, card),
      ]);
    }
  }

  /// Turns over the next card for [seat], during [flips] when it is forced.
  void _giveCard(int seat, {Flip7ForcedFlips? flips}) {
    final String card = _nextCard();
    _logFlip(seat, card);
    if (card == Flip7Card.secondChance) {
      if (hands[seat].contains(card)) {
        _offerAction(seat, card);
      } else {
        hands[seat].add(card);
      }
    } else if (Flip7Card.actions.contains(card)) {
      if (flips == null) {
        _waiting.add((seat, card));
      } else {
        flips.deferred.add(card);
      }
    } else if (Flip7Card.isNumber(card) && hands[seat].contains(card)) {
      _repeatNumber(seat, card);
    } else {
      hands[seat].add(card);
    }
  }

  /// Spends a second chance on the repeated [card], or busts.
  void _repeatNumber(int seat, String card) {
    if (hands[seat].remove(Flip7Card.secondChance)) {
      _discards.addAll(<String>[Flip7Card.secondChance, card]);
      events.add(GameEvent(GameEventType.saved, player: seat));
      return;
    }
    hands[seat].add(card);
    statuses[seat] = Flip7Status.busted;
    events.add(GameEvent(GameEventType.busted, player: seat));
  }

  /// Tells the others about [card], together with the cards just before it.
  void _logFlip(int seat, String card) {
    final GameEvent? last = events.lastOrNull;
    if (last != null &&
        last.type == GameEventType.flipped &&
        last.player == seat) {
      events.removeLast();
      events.add(
        GameEvent(
          GameEventType.flipped,
          player: seat,
          cards: <String>[...last.cards, card],
        ),
      );
    } else {
      events.add(
        GameEvent(GameEventType.flipped, player: seat, cards: <String>[card]),
      );
    }
  }

  /// Lets [chooser] pick who gets [card], or plays it when there is only one
  /// player it can go to. A card nobody can take is discarded.
  void _offerAction(int chooser, String card) {
    final List<int> seats = _targetsFor(card);
    if (seats.isEmpty) {
      _discards.add(card);
    } else if (seats.length == 1) {
      _playAction(chooser, card, seats.single);
    } else {
      _chooser = chooser;
      _pendingCard = card;
      phase = Flip7Phase.chooseTarget;
    }
  }

  /// Carries out [card] on [target], chosen by [chooser].
  void _playAction(int chooser, String card, int target) {
    if (card == Flip7Card.secondChance) {
      hands[target].add(card);
      events.add(
        GameEvent(
          GameEventType.gaveSecondChance,
          player: chooser,
          target: target,
        ),
      );
      return;
    }
    _discards.add(card);
    if (card == Flip7Card.freeze) {
      statuses[target] = Flip7Status.frozen;
      events.add(
        GameEvent(GameEventType.froze, player: chooser, target: target),
      );
    } else {
      _forced.add(
        Flip7ForcedFlips(player: target, remaining: _forcedFlipCount),
      );
      events.add(
        GameEvent(GameEventType.madeFlipThree, player: chooser, target: target),
      );
    }
  }

  /// Seats [card] can go to: whoever still plays and has room for it.
  List<int> _targetsFor(String card) => <int>[
    for (int i = 0; i < playerCount; i++)
      if (_isPlaying(i) &&
          (card != Flip7Card.secondChance || !hands[i].contains(card)))
        i,
  ];

  /// The next card, shuffling the discards once the stock is used up.
  String _nextCard() {
    if (stock.isEmpty) {
      stock = _discards..shuffle(random);
      _discards = <String>[];
    }
    return stock.removeLast();
  }

  /// Moves the turn to the next player who still plays, if any.
  void _passTurn() {
    for (int step = 1; step <= playerCount; step++) {
      final int seat = (_turn + step) % playerCount;
      if (_isPlaying(seat)) {
        _turn = seat;
        return;
      }
    }
  }

  /// Adds the points up and looks for a winner.
  void _finishRound() {
    for (int i = 0; i < playerCount; i++) {
      totals[i] += pointsOf(i);
      if (_isPlaying(i) &&
          Flip7Card.countNumbers(hands[i]) >= Flip7Card.numbersToWin) {
        events.add(GameEvent(GameEventType.flippedSeven, player: i));
      }
    }
    _discards.addAll(<String>[
      for (final Flip7ForcedFlips flips in _forced) ...flips.deferred,
      for (final (int _, String card) in _waiting) card,
    ]);
    _forced = <Flip7ForcedFlips>[];
    _waiting = <(int, String)>[];
    final int best = totals.reduce(max);
    final bool isDecided =
        best >= winningTotal &&
        totals.where((int total) => total == best).length == 1;
    phase = isDecided ? Flip7Phase.gameOver : Flip7Phase.roundOver;
  }
}

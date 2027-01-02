import 'dart:math';

import 'package:cards/models/game/game_styles.dart';
import 'package:cards/models/table_game/game_event.dart';
import 'package:flutter/foundation.dart';

export 'package:cards/models/table_game/game_event.dart';

const String _gameTypeNode = 'gameType';
const String _inviteesNode = 'invitees';
const String _startedAtNode = 'gameStartedAt';
const String _roundNode = 'round';
const String _revisionNode = 'revision';
const String _playersNode = 'players';
const String _nameNode = 'name';
const String _eventsNode = 'events';

/// A game played over several rounds, without a grid of cards per player.
///
/// It holds the rules and the state only. Every move ends in [commit], which
/// tells the screen and hands the new state to [onMove] for the other devices.
abstract class TableGame extends ChangeNotifier {
  /// Creates a game between [names]; call [startGame] to deal.
  TableGame({
    required this.gameStyle,
    required this.roomName,
    required this.tableId,
    required this.tableName,
    required this.loginUserName,
    required List<String> names,
    Random? random,
  }) : names = List<String>.of(names),
       random = random ?? Random.secure();

  /// What happened in the last move, oldest first.
  List<GameEvent> events = <GameEvent>[];

  /// Which game this is.
  final GameStyles gameStyle;

  /// The name of the person running the app.
  final String loginUserName;

  /// Names of the players, in seat order.
  List<String> names;

  /// Called after each move made on this device.
  VoidCallback? onMove;

  /// Counts the moves of this game, to recognize an outdated state.
  int revision = 0;

  /// Shuffles the cards.
  final Random random;

  /// Id of the live room the devices sync through.
  final String roomName;

  /// Number of the round being played, from 1.
  int round = 0;

  /// When the game started; shared, so every device uses one game id.
  DateTime startedAt = DateTime.now();

  /// Table this group plays at; results are kept per table.
  final String tableId;

  /// Display name of [tableId].
  final String tableName;

  /// Seat of the player who has to do something now.
  int get actingIndex;

  /// True once somebody has won the game.
  bool get isGameOver;

  /// True while everyone looks at the result of a round, also at the end.
  bool get isRoundOver;

  /// Points or lives of every player, in seat order.
  List<int> get scores;

  /// Seat of the winner once [isGameOver].
  int get winnerIndex;

  /// Number of players, also those who are out.
  int get playerCount => names.length;

  /// Ends a move made on this device.
  @protected
  void commit() {
    revision++;
    notifyListeners();
    onMove?.call();
  }

  /// Deals the next round without telling anyone yet.
  @protected
  void dealRound();

  /// Forgets everything of an earlier game.
  @protected
  void resetPlayers();

  /// Reads what [playerState] wrote for the player at [index].
  @protected
  void loadPlayer(int index, Map<String, dynamic> json);

  /// Reads what [gameState] wrote.
  @protected
  void loadGame(Map<String, dynamic> json);

  /// The state of the player at [index] to share.
  @protected
  Map<String, Object> playerState(int index);

  /// The state to share besides the players.
  @protected
  Map<String, Object> gameState();

  /// Starts a new game with the same players.
  void startGame() {
    startedAt = DateTime.now();
    revision = 0;
    round = 1;
    events = <GameEvent>[];
    resetPlayers();
    dealRound();
    commit();
  }

  /// Deals the next round, once the last one is over.
  void startNextRound() {
    if (!isRoundOver || isGameOver) {
      return;
    }
    round++;
    events = <GameEvent>[];
    dealRound();
    commit();
  }

  /// Whether [json] is an unfinished game of this type and these players.
  bool canResume(Map<String, dynamic> json) {
    if (json[_gameTypeNode] != gameStyle.name || json[_playersNode] is! List) {
      return false;
    }
    final Set<String> saved = <String>{
      for (final dynamic player in json[_playersNode] as List<dynamic>)
        (player as Map<String, dynamic>)[_nameNode] as String,
    };
    return setEquals(saved, names.toSet()) && !isFinished(json);
  }

  /// Whether [json] is this game before a move already made here. The
  /// database repeats each move of this device, at times after the next one.
  bool isOutdated(Map<String, dynamic> json) =>
      json[_startedAtNode] == startedAt.millisecondsSinceEpoch &&
      (json[_revisionNode] as num? ?? 0) < revision;

  /// Whether the saved game [json] has a winner.
  @protected
  bool isFinished(Map<String, dynamic> json);

  /// Replaces the state with the one saved in [json], when it is this game.
  void loadJson(Map<String, dynamic> json) {
    if (json[_gameTypeNode] != gameStyle.name || json[_playersNode] is! List) {
      return;
    }
    final List<Map<String, dynamic>> players =
        (json[_playersNode] as List<dynamic>).cast<Map<String, dynamic>>();
    names = <String>[
      for (final Map<String, dynamic> player in players)
        player[_nameNode] as String,
    ];
    startedAt = DateTime.fromMillisecondsSinceEpoch(
      (json[_startedAtNode] as num).toInt(),
    );
    round = (json[_roundNode] as num).toInt();
    revision = (json[_revisionNode] as num).toInt();
    events = <GameEvent>[
      for (final dynamic event
          in json[_eventsNode] as List<dynamic>? ?? <dynamic>[])
        GameEvent.fromJson(event as Map<String, dynamic>),
    ];
    resetPlayers();
    for (int i = 0; i < players.length; i++) {
      loadPlayer(i, players[i]);
    }
    loadGame(json);
    notifyListeners();
  }

  /// The whole game, to share with the other devices.
  Map<String, Object> toJson() => <String, Object>{
    _gameTypeNode: gameStyle.name,
    _inviteesNode: names,
    _startedAtNode: startedAt.millisecondsSinceEpoch,
    _roundNode: round,
    _revisionNode: revision,
    _eventsNode: <Object>[for (final GameEvent event in events) event.toJson()],
    _playersNode: <Object>[
      for (int i = 0; i < names.length; i++)
        <String, Object>{_nameNode: names[i], ...playerState(i)},
    ],
    ...gameState(),
  };
}

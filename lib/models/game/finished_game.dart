import 'package:cards/models/game/game_styles.dart';

/// A game that just ended on this device, ready to record and to show.
class FinishedGame {
  /// Creates the outcome of a game.
  const FinishedGame({
    required this.tableId,
    required this.tableName,
    required this.style,
    required this.startedAt,
    required this.endedAt,
    required this.loginUserName,
    required this.names,
    required this.scores,
    this.winnerIndex,
  });

  /// When the last move was made.
  final DateTime endedAt;

  /// The name of the person running the app.
  final String loginUserName;

  /// Names of the players, best first.
  final List<String> names;

  /// Final scores, in the order of [names].
  final List<int> scores;

  /// When the game started; the same on every device.
  final DateTime startedAt;

  /// Which game was played.
  final GameStyles style;

  /// Table the group plays at.
  final String tableId;

  /// Display name of [tableId].
  final String tableName;

  /// Index of the winner, or null when every lowest score wins.
  final int? winnerIndex;
}

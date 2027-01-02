import 'package:cards/models/table_game/game_event.dart';

const String _playerNode = 'player';
const String _remainingNode = 'remaining';
const String _deferredNode = 'deferred';

/// Cards a player still has to take because of a Flip Three card.
class Flip7ForcedFlips {
  /// Makes the player at seat [player] take [remaining] cards.
  Flip7ForcedFlips({
    required this.player,
    required this.remaining,
    List<String>? deferred,
  }) : deferred = deferred ?? <String>[];

  /// Reads what [toJson] wrote.
  factory Flip7ForcedFlips.fromJson(Map<String, dynamic> json) =>
      Flip7ForcedFlips(
        player: (json[_playerNode] as num).toInt(),
        remaining: (json[_remainingNode] as num).toInt(),
        deferred: GameEvent.splitCards(json[_deferredNode]),
      );

  /// Action cards turned over on the way; they are played afterwards.
  final List<String> deferred;

  /// Seat of the player who takes the cards.
  final int player;

  /// Cards still to take.
  int remaining;

  /// Writes the state for a saved game.
  Map<String, Object> toJson() => <String, Object>{
    _playerNode: player,
    _remainingNode: remaining,
    _deferredNode: GameEvent.joinCards(deferred),
  };
}

import 'package:cards/models/game/game_lobby.dart';

/// Who is about to play a physical-card game, and the shared sheet they
/// joined by QR code, if any.
class PlayerSelection {
  /// Creates a selection.
  const PlayerSelection({
    required this.players,
    this.lobby,
    this.typedPlayers = const <String>[],
  });

  /// Player names in column order.
  final List<String> players;

  /// The [players] whose names the scorekeeper typed.
  final List<String> typedPlayers;

  /// Lobby whose shared sheet the players joined; null for a local sheet.
  final GameLobby? lobby;
}

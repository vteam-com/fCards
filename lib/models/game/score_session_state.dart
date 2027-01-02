/// Shared Score Keeper state synchronized between QR-session participants.
class ScoreSessionState {
  /// Creates a normalized score-session snapshot.
  const ScoreSessionState({
    required this.playerIds,
    required this.playerNames,
    required this.scores,
  });

  /// Firebase user IDs in score-column order.
  final List<String> playerIds;

  /// Displayed player names in score-column order.
  final List<String> playerNames;

  /// Round scores, where each inner list follows [playerIds] order.
  final List<List<int>> scores;

  /// Moves a player and their scores in the shared column order.
  ScoreSessionState movePlayer(String playerId, String targetPlayerId) {
    final int fromIndex = playerIds.indexOf(playerId);
    final int toIndex = playerIds.indexOf(targetPlayerId);
    if (fromIndex < 0 || toIndex < 0 || fromIndex == toIndex) {
      return this;
    }
    final List<String> nextIds = [...playerIds];
    final List<String> nextNames = [...playerNames];
    return ScoreSessionState(
      playerIds: nextIds..insert(toIndex, nextIds.removeAt(fromIndex)),
      playerNames: nextNames..insert(toIndex, nextNames.removeAt(fromIndex)),
      scores: scores.map((List<int> round) {
        final List<int> nextRound = [...round];
        return nextRound..insert(toIndex, nextRound.removeAt(fromIndex));
      }).toList(),
    );
  }

  /// Hands the column of [oldId] to the player [newId] called [name].
  ScoreSessionState replacePlayer(String oldId, String newId, String name) {
    final int index = playerIds.indexOf(oldId);
    if (index < 0) {
      return this;
    }
    return ScoreSessionState(
      playerIds: <String>[...playerIds]..[index] = newId,
      playerNames: <String>[...playerNames]..[index] = name,
      scores: scores,
    );
  }

  /// Gives a returning guest their column back, or returns null when [name]
  /// has none.
  ///
  /// A guest who closed the app comes back with a new [uid], so their column
  /// is found by name among those of the [guestIds].
  ScoreSessionState? resumeGuest(
    String uid,
    String name,
    Set<String> guestIds,
  ) {
    for (int index = 0; index < playerIds.length; index++) {
      if (playerNames[index] == name && guestIds.contains(playerIds[index])) {
        return ScoreSessionState(
          playerIds: <String>[...playerIds]..[index] = uid,
          playerNames: playerNames,
          scores: scores,
        );
      }
    }
    return null;
  }

  /// Parses a Firebase Realtime Database score-state value.
  factory ScoreSessionState.fromValue(Object? value) {
    if (value is! Map) {
      return const ScoreSessionState(
        playerIds: [],
        playerNames: [],
        scores: [],
      );
    }
    return ScoreSessionState(
      playerIds: _stringList(value['player_ids']),
      playerNames: _stringList(value['player_names']),
      scores: _scoreList(value['scores']),
    );
  }

  /// Serializes this state for Firebase Realtime Database.
  Map<String, Object> toValue() => <String, Object>{
    'player_ids': playerIds,
    'player_names': playerNames,
    'scores': scores,
  };

  static List<String> _stringList(Object? value) {
    if (value is! List) return <String>[];
    return value.whereType<String>().toList();
  }

  static List<List<int>> _scoreList(Object? value) {
    if (value is! List) return <List<int>>[];
    return value.whereType<List>().map((List<dynamic> round) {
      return round
          .map((dynamic score) => (score as num?)?.toInt() ?? 0)
          .toList();
    }).toList();
  }
}

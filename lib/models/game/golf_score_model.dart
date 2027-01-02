import 'dart:convert';

import 'package:cards/models/app/guest_session.dart';
import 'package:cards/models/app/identity_service.dart';
import 'package:cards/models/game/game_styles.dart';
import 'package:cards/models/game/score_sheet_setup.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _prefsKeyPlayerNames = 'playerNames';
const String _prefsKeyScores = 'scores';
const String _prefsKeyGameType = 'scoreSheetGameType';
const String _prefsKeyTableName = 'scoreSheetTableName';
const List<String> _defaultPlayers = <String>['P1', 'P2', 'P3'];
const int _minimumPlayersToClose = 2;

// ignore: sort_constructors_first
/// A physical-card score sheet: players, round scores, game type, and the
/// name of the table it will be saved to. Lowest total wins.
class GolfScoreModel {
  // ignore: sort_constructors_first
  /// Creates a [GolfScoreModel] instance.
  GolfScoreModel({
    required this.playerNames,
    List<List<int>>? scores,
    this.persistChanges = true,
    this.gameType = GameStyles.frenchCards9,
    this.tableName = '',
  }) : scores = scores ?? [] {
    if (this.scores.isEmpty) {
      addRound();
    }
  }

  /// The names of the players in the game.
  List<String> playerNames;

  /// A list of lists, where each inner list represents a round
  /// and contains the scores for each player in that round.
  List<List<int>> scores;

  /// Whether mutations should be written to local storage.
  final bool persistChanges;

  /// Game being scored.
  GameStyles gameType;

  /// Name of the table this sheet belongs to: a reopened table's name, or the
  /// proposed name of a new table.
  String tableName;

  /// Starts a fresh sheet from [setup], dropping the previous scores.
  ///
  /// Completes once the new sheet is saved.
  Future<void> startNew(ScoreSheetSetup setup) {
    gameType = setup.gameType;
    tableName = setup.tableName;
    playerNames = setup.players.isEmpty
        ? List<String>.from(_defaultPlayers)
        : List<String>.from(setup.players);
    scores = <List<int>>[
      List<int>.filled(playerNames.length, 0, growable: true),
    ];
    return _save();
  }

  /// Changes the sheet's table name and persists it.
  void setTableName(String name) {
    tableName = name;
    _save();
  }

  /// Adds a new round to the game with initial scores (e.g., all zeros).
  void addRound() {
    scores.add(List.filled(playerNames.length, 0, growable: true));
    _save();
  }

  /// Gets the total score for a specific player.
  ///
  /// [playerIndex] The index of the player.
  /// Returns the total score for the player.
  int getPlayerTotalScore(int playerIndex) {
    int total = 0;
    for (var roundScores in scores) {
      if (playerIndex < roundScores.length) {
        total += roundScores[playerIndex];
      }
    }
    return total;
  }

  /// Whether the game can be closed with a result: at least two players and
  /// at least one score entered.
  bool get canClose =>
      playerNames.length >= _minimumPlayersToClose &&
      scores.any((List<int> round) => round.any((int score) => score != 0));

  /// Indexes of the players tied for the lowest total, in seat order.
  ///
  /// More than one index means the host must pick the single winner.
  List<int> leaderIndexes() {
    if (playerNames.isEmpty) {
      return <int>[];
    }
    final List<int> totals = List<int>.generate(
      playerNames.length,
      getPlayerTotalScore,
    );
    final int lowest = totals.reduce((int a, int b) => a < b ? a : b);
    return <int>[
      for (int index = 0; index < totals.length; index++)
        if (totals[index] == lowest) index,
    ];
  }

  /// Updates the score for a specific player in a specific round.
  ///
  /// [roundIndex] The index of the round.
  /// [playerIndex] The index of the player.
  /// [score] The new score for the player in that round.
  void updateScore(int roundIndex, int playerIndex, int score) {
    if (roundIndex < scores.length && playerIndex < scores[roundIndex].length) {
      scores[roundIndex][playerIndex] = score;
      _save();
    }
  }

  /// Clears all scores and player names from the model.
  void clearScores() {
    scores.clear();
    addRound();
    _save();
  }

  /// Replaces local data with a shared score-session snapshot.
  void applySharedState({
    required List<String> names,
    required List<List<int>> sharedScores,
  }) {
    playerNames = List<String>.from(names);
    scores = sharedScores
        .map((List<int> round) => List<int>.from(round, growable: true))
        .toList(growable: true);
    if (scores.isEmpty) {
      scores.add(List<int>.filled(playerNames.length, 0, growable: true));
    }
    _save();
  }

  /// Removes a round at the specified index.
  ///
  /// [roundIndex] The index of the round to remove.
  void removeRoundAt(int roundIndex) {
    if (roundIndex >= 0 && roundIndex < scores.length) {
      scores.removeAt(roundIndex);
      _save();
    }
  }

  /// Removes a player at the specified index.
  ///
  /// [playerIndex] The index of the player to remove.
  void removePlayerAt(int playerIndex) {
    if (playerIndex >= 0 && playerIndex < playerNames.length) {
      playerNames.removeAt(playerIndex);
      for (var roundScores in scores) {
        if (playerIndex < roundScores.length) {
          roundScores.removeAt(playerIndex);
        }
      }
      _save();
    }
  }

  /// Moves a player and all of their round scores to another column.
  void movePlayer(int fromIndex, int toIndex) {
    if (fromIndex < 0 ||
        fromIndex >= playerNames.length ||
        toIndex < 0 ||
        toIndex >= playerNames.length ||
        fromIndex == toIndex) {
      return;
    }
    playerNames.insert(toIndex, playerNames.removeAt(fromIndex));
    for (final List<int> roundScores in scores) {
      roundScores.insert(toIndex, roundScores.removeAt(fromIndex));
    }
    _save();
  }

  /// Removes a player from the game by name.
  ///
  /// [playerName] The name of the player to remove.
  void removePlayer(String playerName) {
    final int index = playerNames.indexOf(playerName);
    if (index != -1) {
      removePlayerAt(index);
    }
  }

  /// Adds a new player to the game.
  ///
  /// [playerName] The name of the player to add.
  void addPlayer(String playerName) {
    playerNames.add(playerName);
    for (int i = 0; i < scores.length; i++) {
      final List<int> newRound = List<int>.from(scores[i], growable: true)
        ..add(0);
      scores[i] = newRound;
    }
    _save();
  }

  /// Renames a player and persists the new label.
  void renamePlayer(int playerIndex, String name) {
    if (playerIndex >= 0 && playerIndex < playerNames.length) {
      playerNames[playerIndex] = name;
      _save();
    }
  }

  /// Replaces players and scores with an edited snapshot and persists it.
  void replacePlayersAndScores({
    required List<String> names,
    required List<List<int>> updatedScores,
  }) {
    playerNames = List<String>.from(names);
    scores = updatedScores
        .map((List<int> round) => List<int>.from(round, growable: true))
        .toList(growable: true);
    _save();
  }

  /// Gets the rank of each player based on their total score.
  ///
  /// Returns a list of integers representing the rank of each player.
  /// The player with the lowest score gets rank 1.
  /// Players with the same score get the same rank.
  List<int> getPlayerRanks() {
    if (playerNames.isEmpty) {
      return [];
    }
    final List<int> totalScores = List.generate(
      playerNames.length,
      (index) => getPlayerTotalScore(index),
    );

    final List<MapEntry<int, int>> indexedScores = totalScores
        .asMap()
        .entries
        .map((entry) => MapEntry(entry.key, entry.value))
        .toList();

    indexedScores.sort((a, b) => a.value.compareTo(b.value));

    final List<int> ranks = List.filled(playerNames.length, 0);
    for (int i = 0; i < indexedScores.length; i++) {
      final int rank = i + 1;
      final int originalIndex = indexedScores[i].key;
      if (i > 0 && indexedScores[i].value == indexedScores[i - 1].value) {
        ranks[originalIndex] = ranks[indexedScores[i - 1].key];
      } else {
        ranks[originalIndex] = rank;
      }
    }
    return ranks;
  }

  ///
  Future<void> _save() async {
    if (!persistChanges) {
      return;
    }
    final Map<String, String> values = <String, String>{
      _prefsKeyPlayerNames: jsonEncode(playerNames),
      _prefsKeyScores: jsonEncode(scores),
      _prefsKeyGameType: gameType.name,
      _prefsKeyTableName: tableName,
    };
    final prefs = await SharedPreferences.getInstance();
    if (IdentityService.isGuestOn(prefs)) {
      values.forEach(writeGuestSession);
      return;
    }
    values.forEach(prefs.setString);
  }

  /// Forgets the sheet a guest left behind in this visit.
  static void forgetGuestSheet() => <String>[
    _prefsKeyPlayerNames,
    _prefsKeyScores,
    _prefsKeyGameType,
    _prefsKeyTableName,
  ].forEach(removeGuestSession);

  /// Loads the sheet in progress; a guest's lasts only as long as the visit.
  static Future<GolfScoreModel> load() async {
    final prefs = await SharedPreferences.getInstance();
    final String? Function(String) read = IdentityService.isGuestOn(prefs)
        ? readGuestSession
        : prefs.getString;
    final playerNamesJson = read(_prefsKeyPlayerNames);
    final scoresJson = read(_prefsKeyScores);

    if (playerNamesJson != null && scoresJson != null) {
      try {
        final playerNames = (jsonDecode(playerNamesJson) as List)
            .cast<String>();
        final scores = (jsonDecode(scoresJson) as List)
            .map((list) => (list as List).cast<int>())
            .toList();
        return GolfScoreModel(
          playerNames: playerNames,
          scores: scores,
          gameType:
              GameStyles.values.asNameMap()[read(_prefsKeyGameType)] ??
              GameStyles.frenchCards9,
          tableName: read(_prefsKeyTableName) ?? '',
        );
      } catch (_) {
        // Handle corrupted JSON data by returning default model
        return GolfScoreModel(playerNames: List<String>.from(_defaultPlayers));
      }
    } else {
      return GolfScoreModel(playerNames: List<String>.from(_defaultPlayers));
    }
  }
}

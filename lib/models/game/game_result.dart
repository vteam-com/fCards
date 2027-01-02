import 'package:cards/models/game/card_medium.dart';
import 'package:cards/models/game/game_result_player.dart';
import 'package:cards/models/game/game_styles.dart';

export 'package:cards/models/game/game_result_player.dart';
export 'package:cards/models/game/game_styles.dart';
export 'package:cards/models/game/card_medium.dart';

const String _tableNameNode = 'table_name';
const String _styleNode = 'style';
const String _endedAtNode = 'ended_at';
const String _playersNode = 'players';
const String _cardsNode = 'cards';

/// Characters Firebase Realtime Database does not allow in keys.
final RegExp _invalidKeyCharacters = RegExp(r'[.#$\[\]/]');

/// Converts [value] into a string usable as a Realtime Database key.
String firebaseSafeKey(String value) =>
    value.trim().replaceAll(_invalidKeyCharacters, '_');

/// A finished game, as recorded for the leaderboards.
class GameResult {
  /// Creates a finished game result.
  const GameResult({
    required this.id,
    required this.tableKey,
    required this.tableName,
    required this.style,
    required this.cards,
    required this.endedAt,
    required this.players,
  });

  /// Builds a result from final scores; every lowest score is a win unless
  /// [winnerIndex] names the single winner (for example, a host-broken tie).
  ///
  /// [userIds] follows [names] order; a missing or empty entry marks a
  /// name-only player.
  factory GameResult.fromScores({
    required String id,
    required String tableKey,
    required String tableName,
    required GameStyles style,
    required CardMedium cards,
    required DateTime endedAt,
    required List<String> names,
    required List<int> scores,
    List<String> userIds = const <String>[],
    int? winnerIndex,
  }) {
    final int count = names.length < scores.length
        ? names.length
        : scores.length;
    final int? lowest = count == 0
        ? null
        : scores.take(count).reduce((int a, int b) => a < b ? a : b);
    return GameResult(
      id: firebaseSafeKey(id),
      tableKey: firebaseSafeKey(tableKey),
      tableName: tableName,
      style: style,
      cards: cards,
      endedAt: endedAt,
      players: List<GameResultPlayer>.generate(
        count,
        (int index) => GameResultPlayer(
          name: names[index],
          uid: index < userIds.length ? userIds[index] : '',
          score: scores[index],
          isWinner: winnerIndex == null
              ? scores[index] == lowest
              : index == winnerIndex,
        ),
      ),
    );
  }

  /// Parses a result stored at `table_results/{tableKey}/{id}`.
  factory GameResult.fromValue(String tableKey, String id, Object? value) {
    if (value is! Map) {
      return GameResult(
        id: id,
        tableKey: tableKey,
        tableName: tableKey,
        style: GameStyles.frenchCards9,
        cards: CardMedium.virtual,
        endedAt: DateTime.fromMillisecondsSinceEpoch(0),
        players: const <GameResultPlayer>[],
      );
    }
    final Object? tableName = value[_tableNameNode];
    final Object? style = value[_styleNode];
    final Object? cards = value[_cardsNode];
    final Object? endedAt = value[_endedAtNode];
    final Object? players = value[_playersNode];
    final Iterable<Object?> playerValues = players is List
        ? players
        : players is Map
        ? players.values
        : const <Object?>[];
    return GameResult(
      id: id,
      tableKey: tableKey,
      tableName: tableName is String ? tableName : tableKey,
      style: GameStyles.values.asNameMap()[style] ?? GameStyles.frenchCards9,
      cards: CardMedium.values.asNameMap()[cards] ?? CardMedium.virtual,
      endedAt: DateTime.fromMillisecondsSinceEpoch(
        endedAt is num ? endedAt.toInt() : 0,
      ),
      players: playerValues
          .where((Object? player) => player != null)
          .map(GameResultPlayer.fromValue)
          .where((GameResultPlayer player) => player.name.isNotEmpty)
          .toList(),
    );
  }

  /// Unique game id, shared by every device that saw the game.
  final String id;

  /// Firebase-safe key of the room or score sheet.
  final String tableKey;

  /// Human-readable room or score sheet name.
  final String tableName;

  /// Which game was played.
  final GameStyles style;

  /// Whether the game used physical or virtual cards.
  final CardMedium cards;

  /// When the game finished.
  final DateTime endedAt;

  /// Every player's outcome, in seat order.
  final List<GameResultPlayer> players;

  /// Players who finished with the lowest score.
  Iterable<GameResultPlayer> get winners =>
      players.where((GameResultPlayer player) => player.isWinner);

  /// Returns this result without [guests], whose games aren't kept.
  GameResult withoutGuests(Iterable<String> guests) {
    final Set<String> names = guests.toSet();
    return _withPlayers(
      players
          .where(
            (GameResultPlayer player) =>
                player.hasAccount || !names.contains(player.name),
          )
          .toList(),
    );
  }

  /// Returns this result with the players and account ids of [other] added.
  ///
  /// Each device of an online game reports only its own player, so results
  /// are merged as devices report in.
  GameResult mergeAccounts(GameResult other) {
    final Map<String, String> uidsByName = <String, String>{
      for (final GameResultPlayer player in other.players)
        if (player.hasAccount) player.name: player.uid,
    };
    final Set<String> names = players
        .map((GameResultPlayer player) => player.name)
        .toSet();
    return _withPlayers(<GameResultPlayer>[
      for (final GameResultPlayer player in players)
        player.hasAccount || !uidsByName.containsKey(player.name)
            ? player
            : player.withUid(uidsByName[player.name]!),
      ...other.players.where(
        (GameResultPlayer player) => !names.contains(player.name),
      ),
    ]);
  }

  GameResult _withPlayers(List<GameResultPlayer> players) => GameResult(
    id: id,
    tableKey: tableKey,
    tableName: tableName,
    style: style,
    cards: cards,
    endedAt: endedAt,
    players: players,
  );

  /// Serializes the result for Firebase.
  Map<String, Object> toValue() => <String, Object>{
    _tableNameNode: tableName,
    _styleNode: style.name,
    _cardsNode: cards.name,
    _endedAtNode: endedAt.millisecondsSinceEpoch,
    _playersNode: players
        .map((GameResultPlayer player) => player.toValue())
        .toList(),
  };
}

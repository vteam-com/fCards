import 'package:cards/models/game/card_medium.dart';
import 'package:cards/models/game/game_styles.dart';

const String _nameNode = 'name';
const String _gameTypeNode = 'game_type';
const String _cardsNode = 'cards';
const String _tableIdNode = 'table_id';
const String _createdAtNode = 'created_at';
const String _erasableNode = 'erasable';

/// Child of a lobby that lists the guests who joined it.
const String lobbyGuestsNode = 'guests';

/// Host of the web app that invitation links and QR codes open.
const String appInviteHost = 'cards.vteam.com';

/// Query parameter of an invitation link that names the lobby to open.
const String lobbyLinkParameter = 'lobby';

/// A group getting ready to play, before its table is known.
///
/// Virtual-card lobbies live at `rooms/{id}`, shared physical-card sheets at
/// `score_sessions/{id}`. The table is resolved from the final players when
/// the game starts (virtual) or closes (physical); a new group's table takes
/// the lobby [name].
class GameLobby {
  /// Creates a lobby.
  const GameLobby({
    required this.id,
    required this.name,
    required this.gameType,
    required this.cards,
    required this.createdAt,
    this.tableId,
    this.guests = const <String>{},
    this.isErasable = true,
  });

  /// Parses a lobby stored at `lobbies/{id}`, or null when absent.
  static GameLobby? fromValue(String id, Object? value) {
    if (value is! Map) {
      return null;
    }
    final Object? name = value[_nameNode];
    final GameStyles? gameType = GameStyles.values
        .asNameMap()[value[_gameTypeNode]];
    final CardMedium? cards = CardMedium.values.asNameMap()[value[_cardsNode]];
    final Object? tableId = value[_tableIdNode];
    final Object? createdAt = value[_createdAtNode];
    final Object? guests = value[lobbyGuestsNode];
    if (name is! String || gameType == null || cards == null) {
      return null;
    }
    return GameLobby(
      id: id,
      name: name,
      gameType: gameType,
      cards: cards,
      tableId: tableId is String && tableId.isNotEmpty ? tableId : null,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        createdAt is num ? createdAt.toInt() : 0,
      ),
      guests: guests is Map
          ? guests.values.whereType<String>().toSet()
          : const <String>{},
      isErasable: value[_erasableNode] == true,
    );
  }

  /// Lobby id, shared with its live room or score session.
  final String id;

  /// HTTPS link that opens this lobby, for sharing and QR codes.
  String get inviteUrl =>
      Uri.https(appInviteHost, '/', {lobbyLinkParameter: id}).toString();

  /// Name shown while gathering: the reopened table's name, or the proposed
  /// name of a new table.
  final String name;

  /// Game type chosen for this lobby.
  final GameStyles gameType;

  /// Physical or virtual cards.
  final CardMedium cards;

  /// Table this lobby reopened, if any.
  final String? tableId;

  /// When the lobby was opened.
  final DateTime createdAt;

  /// Names of the players without an account, which are erased with the
  /// lobby instead of being kept.
  final Set<String> guests;

  /// Whether the game may be erased when guests joined it.
  ///
  /// False for games opened before guests were promised that nothing is
  /// kept, so a guest who reopens one doesn't erase the others' scores.
  final bool isErasable;

  /// Returns a copy with a new [name].
  GameLobby renamed(String name) => GameLobby(
    id: id,
    name: name,
    gameType: gameType,
    cards: cards,
    tableId: tableId,
    createdAt: createdAt,
    guests: guests,
    isErasable: isErasable,
  );

  /// Serializes the lobby for Firebase.
  Map<String, Object> toValue() => <String, Object>{
    _nameNode: name,
    _gameTypeNode: gameType.name,
    _cardsNode: cards.name,
    _tableIdNode: ?tableId,
    _createdAtNode: createdAt.millisecondsSinceEpoch,
    if (isErasable) _erasableNode: true,
  };
}

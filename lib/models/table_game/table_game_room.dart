import 'dart:async';
import 'dart:convert';

import 'package:cards/models/game/table_service.dart';
import 'package:cards/models/table_game/table_game.dart';
import 'package:cards/utils/logger.dart';

const String _roomsNode = 'rooms';

/// Keeps a [TableGame] the same on every device in its room.
///
/// Each move replaces the whole game in the database, which is safe because
/// only one player can move at a time.
class TableGameRoom {
  /// Creates the room of [game]; call [open] to play in it.
  TableGameRoom(this.game) {
    game.onMove = _push;
  }

  /// The game played in the room.
  final TableGame game;

  StreamSubscription<Object?>? _subscription;

  String get _path => '$_roomsNode/${game.roomName}';

  /// Joins the game these players already started in the room, or deals a new
  /// one. Returns false when the room can't be read, because dealing then
  /// could wipe out a game the others are playing.
  Future<bool> open() async {
    try {
      final Map<String, dynamic>? saved = _decode(
        await TableService.store.read(_path),
      );
      if (saved != null && game.canResume(saved)) {
        game.loadJson(saved);
      } else if (game.round == 0) {
        game.startGame();
      }
      _listen();
      return true;
    } catch (error) {
      logger.w('opening the game room failed: $error');
      return false;
    }
  }

  /// Stops following the room.
  void close() {
    _subscription?.cancel();
    game.onMove = null;
  }

  /// Follows the moves made on other devices.
  void _listen() {
    _subscription?.cancel();
    _subscription = TableService.store.watch(_path).listen((Object? value) {
      final Map<String, dynamic>? saved = _decode(value);
      if (saved != null && !game.isOutdated(saved)) {
        game.loadJson(saved);
      }
    }, onError: (Object error) => logger.w('game room listener: $error'));
  }

  /// Shares the game after a move on this device.
  Future<void> _push() async {
    try {
      await TableService.store.write(_path, game.toJson());
    } catch (error) {
      logger.w('sharing the move failed: $error');
    }
  }

  /// Turns a database value into plain JSON maps, or null without a game.
  static Map<String, dynamic>? _decode(Object? value) {
    final Object? json = jsonDecode(jsonEncode(value));
    return json is Map<String, dynamic> ? json : null;
  }
}

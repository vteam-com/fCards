import 'package:cards/models/game/memory_table_store.dart';
import 'package:cards/models/game/table_service.dart';
import 'package:cards/models/game/table_store.dart';
import 'package:cards/models/table_game/flip7_game.dart';
import 'package:cards/models/table_game/table_game_room.dart';
import 'package:cards/models/table_game/thirty_one_game.dart';
import 'package:flutter_test/flutter_test.dart';

const List<String> _names = <String>['SAM', 'MAYA', 'LEO'];

ThirtyOneGame _device(String player, {List<String> names = _names}) =>
    ThirtyOneGame(
      roomName: 'room',
      tableId: 'table',
      tableName: 'TABLE',
      loginUserName: player,
      names: names,
    );

/// A database that can't be reached.
class _BrokenStore extends MemoryTableStore {
  @override
  Future<Object?> read(String path) => throw StateError('unreachable');
}

void main() {
  late TableStore store;
  setUp(() => TableService.store = store = MemoryTableStore());

  test('devices join the same game and follow each other', () async {
    final ThirtyOneGame sam = _device('SAM');
    final ThirtyOneGame maya = _device('MAYA');
    final TableGameRoom samRoom = TableGameRoom(sam);
    final TableGameRoom mayaRoom = TableGameRoom(maya);
    addTearDown(samRoom.close);
    addTearDown(mayaRoom.close);
    await samRoom.open();
    await mayaRoom.open();
    expect(maya.toJson(), sam.toJson(), reason: 'joining does not deal anew');
    if (sam.isRoundOver) {
      return; // Somebody was dealt 31.
    }

    sam
      ..drawFromStock()
      ..discard(3);
    await pumpEventQueue();
    expect(maya.toJson(), sam.toJson());
    maya.drawFromStock();
    await pumpEventQueue();
    expect(sam.toJson(), maya.toJson());

    maya.startGame();
    await pumpEventQueue();
    expect(sam.toJson(), maya.toJson());
  });

  test('other players or another game get a new deal', () async {
    final TableGameRoom first = TableGameRoom(_device('SAM'));
    addTearDown(first.close);
    await first.open();

    final Flip7Game flip7 = Flip7Game(
      roomName: 'room',
      tableId: 'table',
      tableName: 'TABLE',
      loginUserName: 'SAM',
      names: _names,
    );
    final TableGameRoom second = TableGameRoom(flip7);
    addTearDown(second.close);
    await second.open();
    expect(flip7.round, 1);
    final Map<dynamic, dynamic>? saved =
        await store.read('rooms/room') as Map<dynamic, dynamic>?;
    expect(saved?['gameType'], 'flip7');
  });

  test('an unreachable room is not dealt over', () async {
    TableService.store = _BrokenStore();
    final ThirtyOneGame game = _device('SAM');
    expect(await TableGameRoom(game).open(), isFalse);
    expect(game.round, 0);
  });

  test('an echo of an earlier move is ignored', () {
    final ThirtyOneGame game = _device('SAM')..startGame();
    final Map<String, dynamic> before = game.toJson();
    game.revision++;
    expect(game.isOutdated(before), isTrue);
    expect(game.isOutdated(game.toJson()), isFalse);
  });
}

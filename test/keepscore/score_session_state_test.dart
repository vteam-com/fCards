import 'package:cards/models/game/score_session_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('round trips shared score state through Firebase values', () {
    const ScoreSessionState state = ScoreSessionState(
      playerIds: ['host', 'guest'],
      playerNames: ['JP', 'AB'],
      scores: [
        [12, 7],
        [3, 9],
      ],
    );

    final ScoreSessionState parsed = ScoreSessionState.fromValue(
      state.toValue(),
    );

    expect(parsed.playerIds, state.playerIds);
    expect(parsed.playerNames, state.playerNames);
    expect(parsed.scores, state.scores);
  });

  test('parses numeric Firebase values as integer scores', () {
    final ScoreSessionState parsed = ScoreSessionState.fromValue({
      'player_ids': ['host'],
      'player_names': ['JP'],
      'scores': [
        [12.0],
      ],
    });

    expect(parsed.scores, [
      [12],
    ]);
  });

  test('moves IDs, names and scores together in either direction', () {
    const ScoreSessionState state = ScoreSessionState(
      playerIds: ['a', 'b', 'c'],
      playerNames: ['Alice', 'Bob', 'Charlie'],
      scores: [
        [12, 7, 4],
        [3, 9, 1],
      ],
    );

    final ScoreSessionState moved = state.movePlayer('a', 'c');
    expect(moved.playerIds, ['b', 'c', 'a']);
    expect(moved.playerNames, ['Bob', 'Charlie', 'Alice']);
    expect(moved.scores, [
      [7, 4, 12],
      [9, 1, 3],
    ]);
    expect(moved.movePlayer('a', 'b').playerIds, state.playerIds);
    expect(state.movePlayer('missing', 'b'), same(state));
  });

  test('a guest who signs in keeps their column under the new name', () {
    const ScoreSessionState state = ScoreSessionState(
      playerIds: ['guest', 'b'],
      playerNames: ['DUDE', 'SAM'],
      scores: [
        [12, 7],
      ],
    );

    final ScoreSessionState seated = state.replacePlayer(
      'guest',
      'account',
      'ALEX',
    );
    expect(seated.playerIds, ['account', 'b']);
    expect(seated.playerNames, ['ALEX', 'SAM']);
    expect(seated.scores, state.scores);
    expect(state.replacePlayer('missing', 'x', 'X'), same(state));
  });

  test('a returning guest gets their column and scores back', () {
    const ScoreSessionState state = ScoreSessionState(
      playerIds: ['host', 'old-guest'],
      playerNames: ['JP', 'SAM'],
      scores: [
        [12, 7],
      ],
    );

    final ScoreSessionState? resumed = state.resumeGuest('new-guest', 'SAM', {
      'old-guest',
    });
    expect(resumed?.playerIds, ['host', 'new-guest']);
    expect(resumed?.scores, state.scores);
    expect(state.resumeGuest('new-guest', 'JP', {'old-guest'}), isNull);
  });
}

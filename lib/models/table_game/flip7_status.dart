/// How a player stands in a round of Flip 7.
enum Flip7Status {
  /// Still flipping cards.
  playing,

  /// Stopped and keeps the points.
  stayed,

  /// Stopped by a Freeze card and keeps the points.
  frozen,

  /// Flipped a number twice and gets nothing.
  busted,
}

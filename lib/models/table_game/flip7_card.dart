/// The cards of Flip 7: one 0, one 1, two 2s and so on up to twelve 12s,
/// six bonus cards and three of each action card, 94 in all.
///
/// A card is a short text: a number, `+4`, `x2` or the name of an action.
class Flip7Card {
  /// Stops a player, who keeps their points.
  static const String freeze = 'freeze';

  /// Makes a player flip three cards.
  static const String flipThree = 'flip3';

  /// Saves its player from busting once.
  static const String secondChance = 'second';

  /// Doubles the numbers.
  static const String timesTwo = 'x2';

  /// Different numbers that end the round.
  static const int numbersToWin = 7;

  /// Points for [numbersToWin] different numbers.
  static const int sevenBonus = 15;

  /// The highest number.
  static const int maxNumber = 12;

  static const int _copiesPerAction = 3;
  static const int _doubling = 2;
  static const List<String> _additions = <String>[
    '+2',
    '+4',
    '+6',
    '+8',
    '+10',
  ];

  /// Cards that are played the moment they turn up.
  static const List<String> actions = <String>[freeze, flipThree, secondChance];

  /// Cards that add to the points of a round.
  static const List<String> bonuses = <String>[..._additions, timesTwo];

  /// A whole deck.
  static List<String> deck() => <String>[
    '0',
    for (int number = 1; number <= maxNumber; number++)
      for (int i = 0; i < number; i++) '$number',
    ...bonuses,
    for (int i = 0; i < _copiesPerAction; i++) ...actions,
  ];

  /// Whether [card] is a number, the only kind that can bust a player.
  static bool isNumber(String card) => _number(card) != null;

  /// Points of [cards] in a round. Only the numbers are doubled.
  static int points(Iterable<String> cards) {
    final Set<int> numbers = cards.map(_number).nonNulls.toSet();
    int total = numbers.fold(0, (int sum, int number) => sum + number);
    if (cards.contains(timesTwo)) {
      total *= _doubling;
    }
    for (final String card in cards.where(_additions.contains)) {
      total += int.parse(card);
    }
    return numbers.length >= numbersToWin ? total + sevenBonus : total;
  }

  /// How many different numbers are in [cards].
  static int countNumbers(Iterable<String> cards) =>
      cards.where(isNumber).toSet().length;

  /// The number on [card], or null for bonus and action cards.
  static int? _number(String card) =>
      _additions.contains(card) ? null : int.tryParse(card);
}

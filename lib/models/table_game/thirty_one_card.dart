/// The cards of 31: a standard deck of 52 without jokers.
///
/// A card is a short text, its rank and then its suit, such as `7H` or `XS`.
class ThirtyOneCard {
  /// Ranks from low to high; X is the ten.
  static const List<String> ranks = <String>[
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    'X',
    'J',
    'Q',
    'K',
    'A',
  ];

  /// Spades, hearts, clubs and diamonds.
  static const List<String> suits = <String>['S', 'H', 'C', 'D'];

  /// The best hand there is: an ace and two cards worth ten, in one suit.
  static const int bestPoints = 31;

  static const int _acePoints = 11;
  static const int _facePoints = 10;
  static const String _ten = 'X';
  static const String _tenLabel = '10';

  /// Every card once.
  static List<String> deck() => <String>[
    for (final String suit in suits)
      for (final String rank in ranks) '$rank$suit',
  ];

  /// Rank of [card] as printed on it.
  static String label(String card) =>
      card.startsWith(_ten) ? _tenLabel : card.substring(0, 1);

  /// Suit of [card], one of [suits].
  static String suitOf(String card) => card.substring(1);

  /// Points of [card]: an ace is 11, a face card 10.
  static int points(String card) {
    final String rank = card.substring(0, 1);
    return rank == ranks.last ? _acePoints : int.tryParse(rank) ?? _facePoints;
  }

  /// Points of a hand: the best total in a single suit.
  static int handPoints(Iterable<String> hand) {
    final Map<String, int> totals = <String, int>{};
    for (final String card in hand) {
      totals.update(
        suitOf(card),
        (int total) => total + points(card),
        ifAbsent: () => points(card),
      );
    }
    return totals.values.fold(
      0,
      (int best, int total) => total > best ? total : best,
    );
  }
}

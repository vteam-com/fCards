import 'dart:math';

import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/game/game_model.dart';
import 'package:cards/screens/game/play_for_dialog.dart';
import 'package:cards/widgets/helpers/screen.dart';
import 'package:cards/widgets/player/mini_table_widget.dart';
import 'package:cards/widgets/player/player_zone_widget.dart';
import 'package:material_ui/material_ui.dart';

/// The game on a phone held upright: everyone's cards in a mini table on top
/// and one hand at full size below, all without scrolling.
///
/// The large hand is the one of the person using this device, also while
/// others play. To help someone who is away or new to the game, they can tap
/// the player whose turn it is and, once confirmed, play that one turn for
/// them. Someone who only watches follows the active player.
class PhoneTableLayout extends StatefulWidget {
  /// Creates the phone layout of [gameModel].
  const PhoneTableLayout({super.key, required this.gameModel});

  /// The game being played.
  final GameModel gameModel;

  @override
  State<PhoneTableLayout> createState() => _PhoneTableLayoutState();
}

class _PhoneTableLayoutState extends State<PhoneTableLayout> {
  /// Cards of every hand as last shown, to notice which one changed.
  List<List<String>> _knownHands = [];
  CardPosition? _lastChangedCard;

  /// Player whose turn it was when last shown.
  int _playingIndex = 0;

  /// Player this person plays the current turn for, or null when they only
  /// play for themselves.
  int? _standInIndex;
  @override
  void initState() {
    super.initState();
    _knownHands = _readHands();
    _playingIndex = widget.gameModel.playerIdPlaying;
  }

  @override
  void didUpdateWidget(PhoneTableLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    _trackTurn();
    _trackLastChangedCard();
  }

  @override
  Widget build(BuildContext context) {
    final int? ownIndex = _ownPlayerIndex;
    final int viewedIndex = _viewedPlayerIndex(ownIndex);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return Padding(
          padding: Screen.withBottomInset(
            context,
            const EdgeInsets.all(ConstLayout.paddingM),
          ),
          child: Column(
            spacing: ConstLayout.paddingM,
            children: [
              MiniTableWidget(
                gameModel: widget.gameModel,
                maxHeight:
                    constraints.maxHeight * ConstLayout.miniTableHeightFraction,
                viewedPlayerIndex: viewedIndex,
                ownPlayerIndex: ownIndex,
                lastChangedCard: _lastChangedCard,
                onPlayerTap: (int index) =>
                    index == ownIndex ? _stopStandIn() : _startStandIn(index),
              ),
              Expanded(child: _buildLargeHand(viewedIndex, ownIndex)),
            ],
          ),
        );
      },
    );
  }

  /// Builds the full-size zone of the player at [viewedIndex], with a way to
  /// stop when that is someone [ownIndex] plays for.
  Widget _buildLargeHand(int viewedIndex, int? ownIndex) {
    return LayoutBuilder(
      builder: (BuildContext _, BoxConstraints constraints) {
        final double height = min(
          constraints.maxHeight,
          ConstLayout.playerZoneHeight,
        );
        return Align(
          alignment: Alignment.topCenter,
          child: PlayerZoneWidget(
            // A new zone per player, so no state carries over between them.
            key: ValueKey<int>(viewedIndex),
            gameModel: widget.gameModel,
            player: widget.gameModel.players[viewedIndex],
            heightZone: height,
            heightOfCTA: height < ConstLayout.playerZoneShortHeight
                ? ConstLayout.playerZoneShortCTAHeight
                : ConstLayout.playerZoneCTAHeight,
            heightOfCardGrid: ConstLayout.playerCardGridHeight,
            isFramed: false,
            showPilesWhileWaiting: true,
            highlightedCardIndex: _lastChangedCard?.playerIndex == viewedIndex
                ? _lastChangedCard?.cardIndex
                : null,
            onStopPlayingFor: ownIndex == null || viewedIndex == ownIndex
                ? null
                : _stopStandIn,
          ),
        );
      },
    );
  }

  /// True once the game has ended.
  bool get _isGameOver => widget.gameModel.gameState == GameStates.gameOver;

  /// Index of the person using this device, or null when they only watch.
  int? get _ownPlayerIndex {
    final int index = widget.gameModel.players.indexWhere(
      (PlayerModel player) => player.name == widget.gameModel.loginUserName,
    );
    return index < 0 ? null : index;
  }

  /// Returns the look of every card in every hand.
  List<List<String>> _readHands() => [
    for (final PlayerModel player in widget.gameModel.players)
      [
        for (int i = 0; i < player.hand.length; i++)
          '${player.hand[i].rank}${player.hand[i].suit}'
              '${player.hand[i].isRevealed}',
      ],
  ];

  /// Asks whether to play the turn of the player at [index], then shows their
  /// cards, unless that turn ended in the meantime.
  Future<void> _startStandIn(int index) async {
    final bool isConfirmed = await confirmPlayFor(
      context,
      widget.gameModel.players[index].name,
    );
    if (!isConfirmed ||
        !mounted ||
        _isGameOver ||
        widget.gameModel.playerIdPlaying != index) {
      return;
    }
    setState(() => _standInIndex = index);
  }

  /// Returns to this person's own cards.
  void _stopStandIn() => setState(() => _standInIndex = null);

  /// Remembers the card that changed since the last update. A new deal
  /// changes many cards at once and clears it.
  void _trackLastChangedCard() {
    final List<List<String>> hands = _readHands();
    final List<CardPosition> changes = [];
    final bool isSameDeal = hands.length == _knownHands.length;
    for (int p = 0; isSameDeal && p < hands.length; p++) {
      for (int c = 0; c < hands[p].length; c++) {
        if (c >= _knownHands[p].length || hands[p][c] != _knownHands[p][c]) {
          changes.add((playerIndex: p, cardIndex: c));
        }
      }
    }
    _knownHands = hands;
    if (changes.length == 1) {
      _lastChangedCard = changes.single;
    } else if (!isSameDeal || changes.isNotEmpty) {
      _lastChangedCard = null;
    }
  }

  /// Ends playing for someone else as soon as that turn is over.
  void _trackTurn() {
    final int playingIndex = widget.gameModel.playerIdPlaying;
    if (playingIndex == _playingIndex && !_isGameOver) {
      return;
    }
    _playingIndex = playingIndex;
    _standInIndex = null;
  }

  /// Index of the player to show at full size.
  int _viewedPlayerIndex(int? ownIndex) {
    final int index =
        _standInIndex ?? ownIndex ?? widget.gameModel.playerIdPlaying;
    return index.clamp(0, max(0, widget.gameModel.numPlayers - 1)).toInt();
  }
}

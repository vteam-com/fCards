import 'dart:math';

import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/game/game_model.dart';
import 'package:cards/widgets/buttons/my_button_rectangle.dart';
import 'package:cards/widgets/helpers/screen.dart';
import 'package:cards/widgets/player/mini_table_widget.dart';
import 'package:cards/widgets/player/player_zone_widget.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// The game on a phone held upright: everyone's cards in a mini table on top
/// and one hand at full size below, all without scrolling.
///
/// The large hand is the one of the person using this device. Tapping a
/// player in the mini table shows that player instead, until it is this
/// person's turn. Someone who only watches follows the active player.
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

  /// Player picked in the mini table, or null to show the default one.
  int? _pickedPlayerIndex;

  /// Player whose turn it was when last shown.
  int _playingIndex = 0;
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
                    setState(() => _pickedPlayerIndex = index),
              ),
              Expanded(child: _buildLargeHand(viewedIndex, ownIndex)),
            ],
          ),
        );
      },
    );
  }

  /// Builds the full-size zone of the player at [viewedIndex], with a way
  /// back when it is not the one at [ownIndex].
  Widget _buildLargeHand(int viewedIndex, int? ownIndex) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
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
            headerAction: ownIndex == null || viewedIndex == ownIndex
                ? null
                : MyButtonRectangle(
                    key: const Key('phoneTable.myCards'),
                    width: ConstLayout.dialogButtonWideWidth,
                    onTap: () => setState(() => _pickedPlayerIndex = null),
                    child: TextLabel(AppLocalizations.of(context).myCards),
                  ),
          ),
        );
      },
    );
  }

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

  /// Returns to this person's own cards when their turn starts.
  void _trackTurn() {
    final int playingIndex = widget.gameModel.playerIdPlaying;
    if (playingIndex == _playingIndex) {
      return;
    }
    _playingIndex = playingIndex;
    final int? ownIndex = _ownPlayerIndex;
    if (ownIndex == null || ownIndex == playingIndex) {
      _pickedPlayerIndex = null;
    }
  }

  /// Index of the player to show at full size.
  int _viewedPlayerIndex(int? ownIndex) {
    final int index =
        _pickedPlayerIndex ?? ownIndex ?? widget.gameModel.playerIdPlaying;
    return index.clamp(0, max(0, widget.gameModel.numPlayers - 1)).toInt();
  }
}

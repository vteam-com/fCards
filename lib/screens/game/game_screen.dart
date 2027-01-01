import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:ui';

import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/card/card_dimensions.dart';
import 'package:cards/models/game/backend_model.dart';
import 'package:cards/models/game/game_model.dart';
import 'package:cards/models/game/game_table.dart';
import 'package:cards/screens/game/game_over_dialog.dart';
import 'package:cards/screens/game/phone_table_layout.dart';
import 'package:cards/widgets/cards/card_widget.dart';
import 'package:cards/widgets/helpers/responsive_layout.dart';
import 'package:cards/widgets/helpers/screen.dart';
import 'package:cards/widgets/player/player_zone_widget.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:material_ui/material_ui.dart';

/// Returns true when [error] represents a Firebase permission denial.
bool _isPermissionDeniedError(Object error) {
  final String text = error.toString().toLowerCase();
  return text.contains('permission-denied') ||
      text.contains('permission_denied');
}

/// Widget for the main game screen.
///
/// Displays the game board and player information based on the [GameModel]
/// provided.  Player zones wrap into as many columns as the width allows, turn
/// into a scaled horizontal strip when the height is too short, and split
/// across the two halves of a folded foldable.  Scrolls the active player
/// into view.
///
/// Requires a [GameModel] to be passed in during construction.
class GameScreen extends StatefulWidget {
  /// Creates a new GameScreen widget.
  ///
  /// [gameModel]: The game model providing the game state and player data.
  const GameScreen({super.key, required this.gameModel});

  /// The game model containing the game state and player data.
  final GameModel gameModel;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

/// Widget for the main game screen.
///
/// Displays the game board and player information based on the [GameModel]
/// provided. Adapts the layout to the screen (see [GameScreen]) and scrolls
/// the active player into view.
///
/// Key features:
/// - Responsive layout for phones, foldables, tablets and desktop
/// - Real-time synchronization with Firebase database
/// - Automatic scrolling to keep active player in view
/// - Game state management and updates
/// - Game over dialog display
///
/// The widget maintains several important state variables:
/// - [_streamSubscription]: Subscription for Firebase database updates
/// - [_playerKeys]: Global keys for each player widget used in scrolling
/// - [isReady]: Flag indicating if initial data is loaded
///
/// The layout adapts to the space available:
/// - Phone held upright: a mini table of everyone above one large hand
/// - Tall enough for a player zone: zones wrap into columns, scrolling down
/// - Too short (phone in landscape): zones shrink to fit, scrolling sideways
/// - Folded foldable: the players are split across the two halves
///
/// Firebase integration:
/// - Listens for real-time updates to game state
/// - Handles data synchronization and model updates
/// - Supports offline mode for testing
///
/// Required parameters:
/// - [gameModel]: The [GameModel] containing game state and player data
///
/// Usage:
/// ```dart
/// GameScreen(
///   gameModel: myGameModel,
/// )
/// ```  /// Stream subscription for listening to changes in the Firebase database.
class _GameScreenState extends State<GameScreen> {
  ({CardModel discardedCard, Offset? origin, bool wasHidden})?
  _activeSwapAnimationEvent;
  static const int _firebaseUpdateDebounceMs = 1500;

  /// Timer to debounce Firebase updates after local changes.
  /// Prevents stale Firebase data from overwriting local changes during async push.
  Timer? _firebaseUpdateDebounceTimer;

  /// Number of panes the players are split across on a folded foldable.
  static const int _foldPaneCount = 2;

  /// Whether the current game's game over dialog was already shown.
  bool _isGameOverShown = false;
  int _lastHandledSwapAnimationEventId = 0;

  /// List of GlobalKeys for each player widget, used for scrolling.
  List<GlobalKey> _playerKeys = [];
  late StreamSubscription _streamSubscription;
  Timer? _swapAnimationCleanupTimer;
  int _swapAnimationRunId = 0;

  /// Flag indicating whether the initial game data has been loaded and processed.
  /// Set to [isRunningOffLine] initially since offline mode doesn't need to wait for data loading.
  /// Used to control display of loading indicator and enable/disable game interactions.
  bool isReady = isRunningOffLine;
  @override
  void initState() {
    super.initState();
    _syncPlayerKeys();
    widget.gameModel.addListener(_onGameModelUpdated);
    if (isRunningOffLine) {
      _getFirebaseData();
    } else {
      _initializeFirebaseListener();
    }

    /// Scroll to the active player after the layout is built.
    _setupScrollToActivePlayer();
  }

  @override
  void dispose() {
    _swapAnimationCleanupTimer?.cancel();
    _firebaseUpdateDebounceTimer?.cancel();
    widget.gameModel.removeListener(_onGameModelUpdated);
    if (!isRunningOffLine) {
      _streamSubscription.cancel();
    }
    super.dispose();
  }

  /// Builds the widget for the game screen.
  ///
  /// Wraps the adaptive player layout in a [Screen] widget
  /// which provides a title, active player display, and refresh functionality.  The
  /// displayed title reflects the current game state. A loading indicator is shown
  /// while the game data is being fetched.
  ///
  /// Returns:
  ///   The widget tree for the game screen.
  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final String tableName = widget.gameModel.tableName;
    // A phone's app bar has no room for the turn message and the table name
    // side by side; there the guide beside the piles tells whose turn it is.
    final bool isTitleTableName = _isPhoneUpright && tableName.isNotEmpty;

    return Screen(
      isWaiting: !isReady,
      title: isTitleTableName
          ? tableName
          : widget.gameModel.getGameStateAsStringLocalized(
              localizations.noOne,
              localizations.itsYourTurn,
              localizations.itsPlayersTurn,
              localizations.finalRoundYouHaveToBeat,
            ),
      rightText: isTitleTableName || tableName.isEmpty
          ? ''
          : GameTable.quoted(tableName),
      spanFold: true,
      onRefresh: _onRefresh,
      getLinkToShare: () {
        return widget.gameModel.getLinkToGame();
      },
      child: _buildLayoutWithSwapAnimation(_adaptiveLayout()),
    );
  }

  /// Returns a simulated data snapshot for offline testing mode.
  ///
  /// This method creates a JSON representation of the current game model state
  /// that mimics what would normally be received from Firebase. Used only when
  /// [isRunningOffLine] is true to enable testing without a database connection.
  ///
  /// Returns:
  ///   A ```Map<String, dynamic>``` containing the game model data in JSON format
  Map<String, dynamic> fakeData() {
    return widget.gameModel.toJson();
  }

  /// Lays out the player zones for the current screen.
  ///
  /// A phone held upright shows everyone in a mini table above one large hand.
  /// On a folded foldable the first half of the players goes on one side of
  /// the fold and the rest on the other; otherwise all players share one view.
  Widget _adaptiveLayout() {
    if (_isPhoneUpright && widget.gameModel.numPlayers > 0) {
      return PhoneTableLayout(gameModel: widget.gameModel);
    }
    final List<int> players = List<int>.generate(
      widget.gameModel.numPlayers,
      (int index) => index,
    );
    final int firstPaneCount = (players.length / _foldPaneCount).ceil();
    return FoldAwarePanes(
      primary: _buildPlayersPane(players.sublist(0, firstPaneCount)),
      secondary: firstPaneCount < players.length
          ? _buildPlayersPane(players.sublist(firstPaneCount))
          : null,
      flat: _buildPlayersPane(players),
    );
  }

  /// Builds the floating discarded card and applies a flip effect during
  /// the upward flight animation.
  Widget _buildDiscardedCardFlip(
    CardModel card,
    double animationValue,
    bool _,
  ) {
    final bool showFront = animationValue >= ConstLayout.scaleSmall;
    final CardModel displayCard = CardModel(
      suit: card.suit,
      rank: card.rank,
      value: card.value,
      partOfSet: card.partOfSet,
      isRevealed: showFront,
    );
    final double rotationY = pi * (1.0 - animationValue);
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()..rotateY(rotationY),
      child: Opacity(
        opacity: max(
          ConstLayout.strokeXXS,
          1.0 - (animationValue / ConstLayout.strokeS),
        ),
        child: CardWidget(card: displayCard),
      ),
    );
  }

  /// Wraps the regular game layout with a transient overlay that animates the
  /// swapped-out hidden card vertically toward the top area of the screen.
  Widget _buildLayoutWithSwapAnimation(Widget layout) {
    return Stack(
      children: [
        layout,
        if (_activeSwapAnimationEvent != null)
          Positioned.fill(
            child: IgnorePointer(
              child: TweenAnimationBuilder<double>(
                key: ValueKey<int>(_swapAnimationRunId),
                tween: Tween<double>(begin: 0.0, end: 1.0),
                duration: const Duration(
                  milliseconds: ConstLayout.swapCardFlightAnimationDuration,
                ),
                curve: Curves.easeOutCubic,
                builder: (BuildContext _, double animationValue, Widget? _) {
                  final double viewportHeight = MediaQuery.of(context)
                      .size
                      .height;
                  final double viewportWidth = MediaQuery.of(context)
                      .size
                      .width;
                  final Offset? origin = _activeSwapAnimationEvent!.origin;
                  final double endTop = ConstLayout.sizeL;
                  final double startTop =
                      (origin?.dy ?? (viewportHeight - ConstLayout.sizeXXL)) -
                      (CardDimensions.height / ConstLayout.strokeS);
                  final double left =
                      ((origin?.dx ?? (viewportWidth / ConstLayout.strokeS)) -
                              (CardDimensions.width / ConstLayout.strokeS))
                          .clamp(
                            0.0,
                            max(0.0, viewportWidth - CardDimensions.width),
                          );
                  final double top =
                      lerpDouble(startTop, endTop, animationValue) ?? endTop;
                  return Stack(
                    children: [
                      Positioned(
                        top: top,
                        left: left,
                        child: _buildDiscardedCardFlip(
                          _activeSwapAnimationEvent!.discardedCard,
                          animationValue,
                          _activeSwapAnimationEvent!.wasHidden,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  /// Builds one player zone at full scale.
  Widget _buildPlayerZone(int index) {
    return PlayerZoneWidget(
      key: _playerKeys[index],
      gameModel: widget.gameModel,
      player: widget.gameModel.players[index],
      heightZone: ConstLayout.playerZoneHeight,
      heightOfCTA: ConstLayout.playerZoneCTAHeight,
      heightOfCardGrid: ConstLayout.playerCardGridHeight,
    );
  }

  /// Shows the players at [indexes] in the layout that suits the space:
  /// wrapping columns when a full zone fits the height, a scaled strip when
  /// it does not.
  Widget _buildPlayersPane(List<int> indexes) {
    return LayoutBuilder(
      builder: (BuildContext _, BoxConstraints constraints) {
        // The pane reaches the bottom edge; zones stay above the indicator.
        final double height =
            constraints.maxHeight - MediaQuery.paddingOf(context).bottom;
        if (height < ConstLayout.playerZoneHeight) {
          return _buildPlayersStrip(indexes, height);
        }
        return _buildPlayersWrap(indexes, constraints.maxWidth);
      },
    );
  }

  /// Builds a horizontally scrolling strip of player zones scaled down to
  /// [height], for screens too short for a full zone.
  Widget _buildPlayersStrip(List<int> indexes, double height) {
    final double zoneHeight = max(
      0.0,
      height - ConstLayout.paddingS - ConstLayout.paddingS,
    );
    return Center(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: Screen.withBottomInset(
          context,
          const EdgeInsets.symmetric(
            horizontal: ConstLayout.paddingM,
            vertical: ConstLayout.paddingS,
          ),
        ),
        child: Row(
          spacing: ConstLayout.paddingM,
          children: indexes
              .map(
                (int index) => SizedBox(
                  height: zoneHeight,
                  child: FittedBox(child: _buildPlayerZone(index)),
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  /// Builds a vertically scrolling layout where player zones wrap into as
  /// many columns as [width] allows.
  Widget _buildPlayersWrap(List<int> indexes, double width) {
    final double spacing = width < ConstLayout.breakpointPhone
        ? ConstLayout.paddingL
        : ConstLayout.sizeXL;
    return Center(
      child: SingleChildScrollView(
        padding: Screen.withBottomInset(
          context,
          const EdgeInsets.all(ConstLayout.paddingM),
        ),
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: spacing,
          runSpacing: spacing,
          children: indexes.map(_buildPlayerZone).toList(),
        ),
      ),
    );
  }

  /// Converts a Firebase snapshot payload into the in-memory game model.
  void _dataSnapshotToGameModel(DataSnapshot snapshot) {
    if (!snapshot.exists) {
      return;
    }

    final Object? data = snapshot.value;
    if (data != null) {
      // Ignore Firebase updates during debounce period to prevent stale data
      // from overwriting local changes that are being pushed to backend
      if (_firebaseUpdateDebounceTimer?.isActive == true) {
        return;
      }

      // Convert the data to a Map<String, dynamic>
      String jsonData = jsonEncode(data);
      Map<String, dynamic> mapData = jsonDecode(jsonData);
      _jsonToGameModel(mapData);
    }
  }

  /// Fetches game data from Firebase
  Future<void> _getFirebaseData() async {
    if (isRunningOffLine) {
      _jsonToGameModel(fakeData());
    } else {
      try {
        final DataSnapshot snapshot = await withFirebaseRequestTimeout(
          () => FirebaseDatabase.instance.ref(_getFirebaseRef()).get(),
        );
        _dataSnapshotToGameModel(snapshot);
      } on FirebaseException catch (error) {
        if (!_isPermissionDeniedError(error)) {
          debugPrint('get game data failed: $error');
        }
      } catch (error) {
        if (!_isPermissionDeniedError(error)) {
          debugPrint('get game data failed: $error');
        }
      }
    }
  }

  /// Gets the Firebase database reference path for this game room
  String _getFirebaseRef() {
    return 'rooms/${widget.gameModel.roomName}';
  }

  /// Initializes the Firebase listener for game state updates.
  void _initializeFirebaseListener() {
    if (isRunningOffLine) {
      _jsonToGameModel(fakeData());
    } else {
      _streamSubscription =
          withFirebaseStreamTimeout(
            () => FirebaseDatabase.instance.ref(_getFirebaseRef()).onValue,
          ).listen(
            (DatabaseEvent event) {
              _dataSnapshotToGameModel(event.snapshot);
            },
            onError: (Object error) {
              if (!_isPermissionDeniedError(error)) {
                debugPrint('game listener failed: $error');
              }
            },
          );
    }
  }

  /// True on a phone held upright, where one player zone fills the screen.
  bool get _isPhoneUpright {
    final ResponsiveLayout layout = ResponsiveLayout.of(context);
    return layout.posture == DevicePosture.flat &&
        layout.windowClass == WindowClass.compact &&
        !layout.isLandscape;
  }

  /// Applies decoded game JSON to [widget.gameModel] and refreshes local UI.
  /// Also resets the Firebase update debounce timer to allow new updates.
  void _jsonToGameModel(Map<String, dynamic> mapData) {
    widget.gameModel.fromJson(mapData);
    _showGameOverOnce();
    setState(() {
      _syncPlayerKeys();
      isReady = true;
    });

    // Reset debounce timer after processing Firebase update
    _firebaseUpdateDebounceTimer?.cancel();
    _firebaseUpdateDebounceTimer = null;
  }

  /// Updates local UI and triggers the discarded-card overlay animation when a
  /// new swap animation event is emitted by the game model.
  /// Also starts a debounce timer to prevent stale Firebase updates from
  /// overwriting local changes during the async push to backend.
  void _onGameModelUpdated() {
    if (!mounted) {
      return;
    }

    // Start debounce timer to ignore stale Firebase updates during async push
    _firebaseUpdateDebounceTimer?.cancel();
    _firebaseUpdateDebounceTimer = Timer(
      const Duration(milliseconds: _firebaseUpdateDebounceMs),
      () {
        _firebaseUpdateDebounceTimer = null;
      },
    );

    final int eventId = widget.gameModel.swapAnimationEventId;
    if (eventId > _lastHandledSwapAnimationEventId &&
        widget.gameModel.lastSwapAnimationEvent != null) {
      _lastHandledSwapAnimationEventId = eventId;
      _swapAnimationRunId += CardModel.nextPlayerIncrement;
      _activeSwapAnimationEvent = widget.gameModel.lastSwapAnimationEvent;
      _swapAnimationCleanupTimer?.cancel();
      _swapAnimationCleanupTimer = Timer(
        const Duration(
          milliseconds: ConstLayout.swapCardFlightAnimationDuration,
        ),
        () {
          if (!mounted) {
            return;
          }
          setState(() {
            _activeSwapAnimationEvent = null;
          });
        },
      );
    }

    _showGameOverOnce();
    setState(() {
      // Rebuild on model changes and animation event updates.
    });
  }

  /// Refreshes the game state by fetching the latest data from Firebase.
  ///
  /// Sets the loading state to true, retrieves the game data from the
  /// corresponding Firebase node, and then updates the game model with
  /// the retrieved data.  Finally, sets the loading state back to false
  /// after the data has been processed.
  void _onRefresh() {
    _getFirebaseData();
  }

  /// Scrolls to the currently active player, whichever way its pane scrolls.
  void _setupScrollToActivePlayer() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final int playerIndex = widget.gameModel.playerIdPlaying;
      if (playerIndex >= _playerKeys.length) {
        return;
      }
      final BuildContext? playerContext =
          _playerKeys[playerIndex].currentContext;
      if (playerContext == null) {
        return;
      }
      Scrollable.ensureVisible(
        playerContext,
        duration: const Duration(
          milliseconds: ConstLayout.scrollAnimationDuration,
        ),
        curve: Curves.easeInOut,
      );
    });
  }

  /// Declares the winner and shows the game over dialog once per game.
  ///
  /// Runs for local moves and for backend updates alike: the player who
  /// makes the last move has their own echo of it ignored by the debounce,
  /// so waiting for the backend alone never ended the game on their device.
  void _showGameOverOnce() {
    if (widget.gameModel.gameState != GameStates.gameOver) {
      _isGameOverShown = false;
      return;
    }
    if (_isGameOverShown) {
      return;
    }
    _isGameOverShown = true;
    widget.gameModel.endedOn = DateTime.now();
    showGameOverDialog(context, widget.gameModel);
  }

  void _syncPlayerKeys() {
    if (_playerKeys.length == widget.gameModel.numPlayers) {
      return;
    }

    _playerKeys = List.generate(
      widget.gameModel.numPlayers,
      (_ /* index */) => GlobalKey(),
    );
  }
}

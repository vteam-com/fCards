import 'dart:async';

import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/app/identity_service.dart';
import 'package:cards/models/game/backend_model.dart';
import 'package:cards/models/game/game_styles.dart';
import 'package:cards/models/game/player_selection.dart';
import 'package:cards/models/game/score_session.dart';
import 'package:cards/models/game/score_session_service.dart';
import 'package:cards/models/game/score_session_state.dart';
import 'package:cards/models/game/table_service.dart';
import 'package:cards/screens/tables/players_section.dart';
import 'package:cards/widgets/tables/invite_card.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// Physical-card step 2: gathers the players of a new score sheet.
///
/// Opens a shared sheet right away so its QR code can be scanned; players who
/// scan appear in the list live. The scorekeeper can also type names, which
/// become columns on the same sheet. Without a connection only typed names
/// are used. Reports every change through [onChanged].
class WhoIsPlayingStep extends StatefulWidget {
  /// Creates the step for [gameType].
  const WhoIsPlayingStep({
    super.key,
    required this.gameType,
    required this.onChanged,
  });

  /// Game about to be scored.
  final GameStyles gameType;

  /// Called with the players (and shared lobby) after every change.
  final ValueChanged<PlayerSelection> onChanged;

  @override
  State<WhoIsPlayingStep> createState() => _WhoIsPlayingStepState();
}

class _WhoIsPlayingStepState extends State<WhoIsPlayingStep> {
  GameLobby? _lobby;
  String _me = '';
  bool _opening = true;
  List<String> _playerIds = <String>[];
  List<String> _players = <String>[];
  ScoreSession? _session;
  StreamSubscription<ScoreSessionState>? _stateSubscription;
  @override
  void initState() {
    super.initState();
    _open();
  }

  @override
  void dispose() {
    _stateSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final ScoreSession? session = _session;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ConstLayout.sizeL,
      children: [
        TextHero(localizations.whoIsPlayingTitle, align: TextAlign.center),
        if (_opening)
          const Center(child: CircularProgressIndicator())
        else if (session == null)
          TextBody(localizations.whoIsPlayingHint, align: TextAlign.center)
        else
          InviteCard(
            inviteUrl: session.inviteUrl,
            tableName: session.tableName,
            hint: localizations.whoIsPlayingQrHint,
          ),
        PlayersSection(
          players: _players,
          me: _me,
          onAdd: _addPlayers,
          onRemove: (String name) => _remove(_players.indexOf(name)),
        ),
      ],
    );
  }

  /// Adds players typed on this device, to the shared sheet when open.
  void _addPlayers(List<String> names) {
    final ScoreSession? session = _session;
    if (session != null) {
      for (final String name in names) {
        unawaited(ScoreSessionService.addManualPlayer(session.id, name));
      }
      return;
    }
    setState(() => _players = <String>[..._players, ...names]);
    _report();
  }

  /// Adds this player, then opens the shared sheet players can scan into.
  Future<void> _open() async {
    _me = (await IdentityService.resolveIdentityName() ?? '')
        .trim()
        .toUpperCase();
    if (!mounted) return;
    setState(() => _players = <String>[if (_me.isNotEmpty) _me]);
    _report();
    if (isRunningOffLine) {
      setState(() => _opening = false);
      return;
    }
    final GameLobby lobby = await TableService.openLobby(
      gameType: widget.gameType,
      cards: CardMedium.physical,
    );
    final ScoreSession? session = await ScoreSessionService.createSession(
      _me,
      lobby: lobby,
    );
    if (!mounted) return;
    setState(() {
      _opening = false;
      _session = session;
      _lobby = session == null ? null : lobby;
    });
    if (session == null) return;
    final List<String> typedBeforeOpen = _players
        .where((String player) => player != _me)
        .toList();
    for (final String player in typedBeforeOpen) {
      await ScoreSessionService.addManualPlayer(session.id, player);
    }
    _stateSubscription = ScoreSessionService.scoreState(session.id)
        .listen((ScoreSessionState state) {
          if (!mounted) return;
          setState(() {
            _players = List<String>.from(state.playerNames);
            _playerIds = List<String>.from(state.playerIds);
          });
          _report();
        });
  }

  /// Removes the player at [index] from the list and the shared sheet.
  void _remove(int index) {
    final ScoreSession? session = _session;
    if (session != null && index < _playerIds.length) {
      unawaited(
        ScoreSessionService.removePlayerById(session.id, _playerIds[index]),
      );
      return;
    }
    setState(() => _players = <String>[..._players]..removeAt(index));
    _report();
  }

  void _report() => widget.onChanged(
    PlayerSelection(
      players: List<String>.from(_players),
      lobby: _lobby,
      typedPlayers: <String>[
        for (int index = 0; index < _players.length; index++)
          if (index >= _playerIds.length ||
              _playerIds[index].startsWith(manualPlayerIdPrefix))
            _players[index],
      ],
    ),
  );
}

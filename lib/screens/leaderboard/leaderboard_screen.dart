import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/auth_service.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/game/game_result.dart';
import 'package:cards/models/game/game_styles.dart';
import 'package:cards/models/game/leaderboard_entry.dart';
import 'package:cards/models/game/leaderboard_service.dart';
import 'package:cards/models/game/table_service.dart';
import 'package:cards/widgets/buttons/app_selector_buttons.dart';
import 'package:cards/widgets/buttons/my_button_rectangle.dart';
import 'package:cards/widgets/buttons/my_button_round.dart';
import 'package:cards/widgets/helpers/app_bottom_sheet.dart';
import 'package:cards/widgets/helpers/player_avatar.dart';
import 'package:cards/widgets/helpers/screen.dart';
import 'package:cards/widgets/table/on_paint.dart';
import 'package:cards/widgets/tables/rename_table_dialog.dart';
import 'package:cards/widgets/tables/table_summary.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// Layout values for the leaderboard screen (Fibonacci).
class LeaderboardScreenConstants {
  /// Widest the board grows on tablets and desktop.
  static const double maxWidth = 610.0;

  /// Height of the scope and style toggle buttons.
  static const double toggleHeight = 34.0;

  /// Avatar radius on each row.
  static const double avatarRadius = 21.0;

  /// Least width of the wins column.
  static const double winsWidth = 55.0;

  /// Multiplier turning a 0–1 rate into a percentage.
  static const int percentScale = 100;

  /// Decimals shown for an average score.
  static const int averageDecimals = 1;

  /// Characters of a name used for avatar initials.
  static const int initialsLength = 2;
}

enum _LeaderboardScope { global, tables }

/// Ranks players by games played, won, and scored.
///
/// Opens on the global board, or on [initialTableKey]'s board when given
/// (for example, from the room a game was just played in).
class LeaderboardScreen extends StatefulWidget {
  /// Creates the leaderboard screen.
  const LeaderboardScreen({super.key, this.initialTableKey});

  /// Table to show first; opens the global board when null.
  final String? initialTableKey;

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  late Future<List<LeaderboardEntry>> _entries;
  GameStyles _gameType = GameStyles.frenchCards9;
  late _LeaderboardScope _scope;
  String? _tableKey;
  List<GameTable> _tables = <GameTable>[];
  @override
  void initState() {
    super.initState();
    _tableKey = widget.initialTableKey;
    _scope = _tableKey == null
        ? _LeaderboardScope.global
        : _LeaderboardScope.tables;
    _entries = _load();
    _loadTables();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    return Screen(
      title: localizations.leaderboard,
      isWaiting: false,
      onRefresh: _refresh,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: LeaderboardScreenConstants.maxWidth,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              ConstLayout.paddingL,
              ConstLayout.paddingL,
              ConstLayout.paddingL,
              0,
            ),
            child: Column(
              spacing: ConstLayout.sizeM,
              children: [
                _buildScopeToggle(localizations),
                if (_scope == _LeaderboardScope.global)
                  _buildStyleFilter(localizations),
                if (_scope == _LeaderboardScope.tables && _tables.isNotEmpty)
                  _buildTablePicker(localizations),
                Expanded(child: _buildBoard(localizations)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the ranked list, or a message while empty or unavailable.
  Widget _buildBoard(AppLocalizations localizations) {
    if (_scope == _LeaderboardScope.tables && _tableKey == null) {
      return _buildMessage(
        AuthService.isGuestVisit
            ? localizations.guestTablesNote
            : localizations.leaderboardNoTables,
      );
    }
    return FutureBuilder<List<LeaderboardEntry>>(
      future: _entries,
      builder: (BuildContext _, AsyncSnapshot<List<LeaderboardEntry>> snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final List<LeaderboardEntry> entries =
            snap.data ?? <LeaderboardEntry>[];
        if (entries.isEmpty) {
          return _buildMessage(localizations.leaderboardEmpty);
        }
        return ListView.builder(
          padding: Screen.withBottomInset(
            context,
            const EdgeInsets.only(bottom: ConstLayout.paddingL),
          ),
          itemCount: entries.length,
          itemBuilder: (BuildContext _, int index) =>
              _buildRow(entries[index], index, localizations),
        );
      },
    );
  }

  /// Builds a centered empty-state message.
  Widget _buildMessage(String message) {
    return Center(child: TextSubtitle(message, align: TextAlign.center));
  }

  /// Builds the painted circle with the place of row [index], filled for the
  /// winner.
  Widget _buildRank(int index) {
    final bool isFirst = index == 0;
    return Container(
      width: ConstLayout.rankCircleSize,
      height: ConstLayout.rankCircleSize,
      decoration: BoxDecoration(
        color: isFirst ? AppTheme.paint : null,
        shape: BoxShape.circle,
        border: Border.all(color: AppTheme.paint, width: ConstLayout.strokeM),
      ),
      child: OnPaint(
        isPainted: isFirst,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: TextLabel('${index + 1}', color: TextColor.accent),
        ),
      ),
    );
  }

  /// Builds one row under a painted line: place, avatar, name, stats, and
  /// wins. The row of the person using this device is shaded.
  Widget _buildRow(
    LeaderboardEntry entry,
    int index,
    AppLocalizations localizations,
  ) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool isMe = entry.playerKey == _uid && _uid.isNotEmpty;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: ConstLayout.paddingS,
        vertical: ConstLayout.paddingM,
      ),
      decoration: BoxDecoration(
        color: isMe ? AppTheme.feltShade : null,
        border: const Border(
          top: BorderSide(
            color: AppTheme.paintFaded,
            width: ConstLayout.strokeM,
          ),
        ),
      ),
      child: Row(
        spacing: ConstLayout.sizeM,
        children: [
          _buildRank(index),
          PlayerAvatar(
            radius: LeaderboardScreenConstants.avatarRadius,
            photoUrl: entry.avatarUrl,
            initials: _initials(entry.name),
            backgroundColor: colorScheme.surface,
            foregroundColor: colorScheme.onSurface,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextTitle(
                  entry.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                TextBody(_statsLine(entry, localizations)),
              ],
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: LeaderboardScreenConstants.winsWidth,
            ),
            child: Column(
              children: [
                TextHero('${entry.wins}', color: TextColor.accent),
                TextBody(localizations.leaderboardWins),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the Global / My Tables selector.
  Widget _buildScopeToggle(AppLocalizations localizations) {
    return AppSelectorButtons<_LeaderboardScope>(
      options: <AppSelectorOption<_LeaderboardScope>>[
        (
          value: _LeaderboardScope.global,
          label: localizations.leaderboardGlobal,
          icon: Icons.public,
          key: null,
        ),
        (
          value: _LeaderboardScope.tables,
          label: localizations.leaderboardTables,
          icon: Icons.table_restaurant,
          key: null,
        ),
      ],
      selected: _scope,
      onSelected: (_LeaderboardScope scope) => _update(() => _scope = scope),
    );
  }

  /// Builds the game type selector; the global board is always one game type.
  Widget _buildStyleFilter(AppLocalizations localizations) {
    return AppSelectorButtons<GameStyles>(
      options: <AppSelectorOption<GameStyles>>[
        for (final GameStyles gameType in GameStyles.values)
          (
            value: gameType,
            label: gameTypeLabel(gameType, localizations),
            icon: null,
            key: Key('leaderboard.gameType.${gameType.name}'),
          ),
      ],
      selected: _gameType,
      onSelected: (GameStyles gameType) => _update(() => _gameType = gameType),
    );
  }

  /// Builds the selected table (which opens the picker) and its rename button.
  Widget _buildTablePicker(AppLocalizations localizations) {
    final GameTable? selected = _tables
        .where((GameTable table) => table.id == _tableKey)
        .firstOrNull;
    return Row(
      spacing: ConstLayout.sizeS,
      children: [
        Expanded(
          child: MyButtonRectangle.menu(
            icon: Icons.table_restaurant,
            label: selected == null
                ? localizations.leaderboardChooseTable
                : GameTable.quoted(selected.name),
            subLabel: selected == null
                ? null
                : tableSummary(
                    selected.gameType,
                    selected.players,
                    localizations,
                  ),
            onTap: () => _chooseTable(localizations),
          ),
        ),
        if (selected != null)
          MyButtonRound(
            key: const Key('leaderboard.renameTable'),
            onTap: () => _renameTable(selected),
            child: const Icon(Icons.edit, size: ConstLayout.iconS),
          ),
      ],
    );
  }

  /// Lets the player pick one of their tables from a bottom sheet.
  Future<void> _chooseTable(AppLocalizations localizations) async {
    final String? tableKey = await showAppBottomSheet<String>(
      context: context,
      builder: (BuildContext sheetContext) => SingleChildScrollView(
        padding: const EdgeInsets.all(ConstLayout.paddingL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: ConstLayout.sizeM,
          children: [
            TextHero(
              localizations.leaderboardChooseTable,
              align: TextAlign.center,
            ),
            ..._tables.map(
              (GameTable table) => MyButtonRectangle.menu(
                icon: table.id == _tableKey
                    ? Icons.check_circle
                    : Icons.table_restaurant,
                label: GameTable.quoted(table.name),
                subLabel: tableSummary(
                  table.gameType,
                  table.players,
                  localizations,
                ),
                onTap: () => Navigator.of(sheetContext).pop(table.id),
              ),
            ),
          ],
        ),
      ),
    );
    if (tableKey != null && mounted) {
      _update(() => _tableKey = tableKey);
    }
  }

  /// Returns up to two leading characters of [name] for the avatar.
  String _initials(String name) {
    final String trimmed = name.trim().toUpperCase();
    return trimmed.length <= LeaderboardScreenConstants.initialsLength
        ? trimmed
        : trimmed.substring(0, LeaderboardScreenConstants.initialsLength);
  }

  /// Loads the board for the current scope, style, and table.
  Future<List<LeaderboardEntry>> _load() {
    if (_scope == _LeaderboardScope.global) {
      return LeaderboardService.globalLeaderboard(_gameType);
    }
    final String? tableKey = _tableKey;
    if (tableKey == null) {
      return Future<List<LeaderboardEntry>>.value(<LeaderboardEntry>[]);
    }
    return LeaderboardService.tableLeaderboard(tableKey);
  }

  /// Loads the player's tables and selects the latest when none is chosen.
  Future<void> _loadTables() async {
    final List<GameTable> tables = await TableService.tablesForPlayer(_uid);
    if (!mounted) {
      return;
    }
    setState(() {
      _tables = tables;
      if (_tableKey == null && tables.isNotEmpty) {
        _tableKey = tables.first.id;
        if (_scope == _LeaderboardScope.tables) {
          _entries = _load();
        }
      }
    });
  }

  /// Reloads the board and the table list.
  void _refresh() {
    setState(() => _entries = _load());
    _loadTables();
  }

  /// Renames [table] and refreshes the table list.
  Future<void> _renameTable(GameTable table) async {
    final String? name = await renameTableWithFeedback(
      context: context,
      currentName: table.name,
      rename: (String name) => TableService.renameTable(table.id, name),
    );
    if (name != null && mounted) {
      await _loadTables();
    }
  }

  /// Game type of the board on screen, or null while its table is unknown.
  GameStyles? get _shownGameType => _scope == _LeaderboardScope.global
      ? _gameType
      : _tables
            .where((GameTable table) => table.id == _tableKey)
            .firstOrNull
            ?.gameType;

  /// Played, win rate, best and average; every board is a single game type,
  /// so scores are comparable.
  String _statsLine(LeaderboardEntry entry, AppLocalizations localizations) {
    final List<String> parts = <String>[
      localizations.leaderboardGamesPlayed(entry.gamesPlayed),
      localizations.leaderboardWinRate(
        (entry.winRate * LeaderboardScreenConstants.percentScale).round(),
      ),
    ];
    final int? best = entry.bestScore;
    final double? average = entry.averageScore;
    // The lives left after a game of 31 say little about how well it went.
    if (best != null &&
        average != null &&
        _shownGameType != GameStyles.thirtyOne) {
      parts
        ..add(localizations.leaderboardBest(best))
        ..add(
          localizations.leaderboardAverage(
            average.toStringAsFixed(LeaderboardScreenConstants.averageDecimals),
          ),
        );
    }
    return parts.join(' · ');
  }

  String get _uid => AuthService.currentUser?.uid ?? '';

  /// Applies a filter [change] and reloads the board.
  void _update(VoidCallback change) {
    setState(() {
      change();
      _entries = _load();
    });
  }
}

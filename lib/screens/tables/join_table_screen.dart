import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/game/table_service.dart';
import 'package:cards/screens/tables/lobby_screen.dart';
import 'package:cards/widgets/buttons/my_button_rectangle.dart';
import 'package:cards/widgets/helpers/edit_box.dart';
import 'package:cards/widgets/helpers/screen.dart';
import 'package:cards/widgets/tables/table_summary.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// Finds a virtual-card table to join: a search field pinned at the top
/// filters the open tables as the player types, and submitting looks up a
/// table by its exact name when it is not listed.
class JoinTableScreen extends StatefulWidget {
  /// Creates the join screen.
  const JoinTableScreen({super.key});

  @override
  State<JoinTableScreen> createState() => _JoinTableScreenState();
}

class _JoinTableScreenState extends State<JoinTableScreen> {
  late Future<List<GameLobby>> _openLobbies;
  String _query = '';
  final TextEditingController _searchController = TextEditingController();
  @override
  void initState() {
    super.initState();
    _openLobbies = TableService.recentLobbies(cards: CardMedium.virtual);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    return Screen(
      isWaiting: false,
      title: localizations.joinGameTitle,
      onRefresh: () => setState(
        () => _openLobbies = TableService.recentLobbies(
          cards: CardMedium.virtual,
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: ConstLayout.mainMenuMaxWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The search stays at the top while the tables scroll.
              Padding(
                padding: const EdgeInsets.all(ConstLayout.paddingM),
                child: EditBox(
                  key: const Key('joinTable.search'),
                  hint: localizations.findTableByName,
                  prefixIcon: const Icon(Icons.search),
                  controller: _searchController,
                  onChanged: (String query) => setState(() => _query = query),
                  onSubmitted: _search,
                  errorStatus: '',
                  showKeyboard: false,
                  rightSideChild: null,
                ),
              ),
              Expanded(child: _buildTables(localizations)),
            ],
          ),
        ),
      ),
    );
  }

  /// Open tables whose name contains the typed text, scrolling to the
  /// bottom edge of the screen.
  Widget _buildTables(AppLocalizations localizations) {
    return FutureBuilder<List<GameLobby>>(
      future: _openLobbies,
      builder: (BuildContext _, AsyncSnapshot<List<GameLobby>> snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final String query = _query.trim().toUpperCase();
        final List<GameLobby> lobbies = (snapshot.data ?? <GameLobby>[])
            .where((GameLobby lobby) => lobby.name.contains(query))
            .toList();
        return ListView(
          padding: Screen.withBottomInset(
            context,
            const EdgeInsets.fromLTRB(
              ConstLayout.paddingM,
              0,
              ConstLayout.paddingM,
              ConstLayout.paddingM,
            ),
          ),
          children: [
            TextLabel(localizations.selectTableToJoin, color: TextColor.accent),
            const SizedBox(height: ConstLayout.sizeM),
            if (lobbies.isEmpty)
              TextBody(
                query.isEmpty
                    ? localizations.noOpenTables
                    : localizations.tableNotFound,
                color: TextColor.muted,
              ),
            for (final GameLobby lobby in lobbies)
              Padding(
                padding: const EdgeInsets.only(bottom: ConstLayout.sizeS),
                child: MyButtonRectangle.menu(
                  key: Key('joinTable.lobby.${lobby.id}'),
                  icon: Icons.table_restaurant,
                  label: GameTable.quoted(lobby.name),
                  subLabel: gameTypeLabel(lobby.gameType, localizations),
                  onTap: () => _open(lobby),
                ),
              ),
          ],
        );
      },
    );
  }

  void _open(GameLobby lobby) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        settings: RouteSettings(name: '/lobby', arguments: lobby.id),
        builder: (BuildContext _) => LobbyScreen(lobbyId: lobby.id),
      ),
    );
  }

  /// Opens the most recent lobby with the typed name.
  Future<void> _search() async {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final String name = _searchController.text;
    if (name.trim().isEmpty) return;
    final List<GameLobby> found = await TableService.findLobbies(
      name,
      cards: CardMedium.virtual,
    );
    if (!mounted) return;
    if (found.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(localizations.tableNotFound)));
      return;
    }
    _open(found.first);
  }
}

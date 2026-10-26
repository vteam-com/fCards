import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/buttons/my_button_rectangle.dart';
import 'package:cards/widgets/helpers/app_bottom_sheet.dart';
import 'package:cards/widgets/helpers/edit_box.dart';
import 'package:cards/widgets/tables/player_pill.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:flutter/material.dart';

/// The players gathered at a table: their count, a pill for each (the
/// player using this device, [me], highlighted and not removable), and a
/// button that opens a sheet to type the names of players sharing this
/// device.
class PlayersSection extends StatefulWidget {
  /// Creates the section for [players].
  const PlayersSection({
    super.key,
    required this.players,
    required this.me,
    required this.onAdd,
    required this.onRemove,
  });

  /// Name of the player using this device.
  final String me;

  /// Called with the new, upper-cased names typed in the add sheet.
  final ValueChanged<List<String>> onAdd;

  /// Called with the name of a player removed from the table.
  final ValueChanged<String> onRemove;

  /// Names of the players at the table.
  final List<String> players;

  @override
  State<PlayersSection> createState() => _PlayersSectionState();
}

class _PlayersSectionState extends State<PlayersSection> {
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ConstLayout.sizeM,
      children: [
        TextLabel(
          localizations.playerCount(widget.players.length),
          color: TextColor.accent,
        ),
        Wrap(
          spacing: ConstLayout.sizeS,
          runSpacing: ConstLayout.sizeS,
          children: [
            for (final String name in widget.players)
              PlayerPill(
                name: name,
                highlighted: name == widget.me,
                onRemove: name == widget.me
                    ? null
                    : () => widget.onRemove(name),
              ),
          ],
        ),
        MyButtonRectangle.secondary(
          key: const Key('players.add'),
          width: double.infinity,
          onTap: _openAddSheet,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ConstLayout.paddingXL,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: ConstLayout.sizeS,
              children: [
                const Icon(Icons.person_add, size: ConstLayout.iconS),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: TextLabel(localizations.lobbyAddPlayer),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Opens the sheet where names are typed, and adds the ones entered.
  Future<void> _openAddSheet() async {
    final AppLocalizations localizations = AppLocalizations.of(context);
    final List<String>? names = await showAppBottomSheet<List<String>>(
      context: context,
      builder: (BuildContext sheetContext) {
        // The field reports a submit twice; only the one that reads names
        // closes the sheet.
        void submit() {
          final List<String> typed = _takeTypedNames();
          if (typed.isNotEmpty) {
            Navigator.of(sheetContext).pop(typed);
          }
        }

        return Padding(
          padding: const EdgeInsets.all(ConstLayout.paddingL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: ConstLayout.sizeM,
            children: [
              TextTitle(localizations.lobbyAddPlayer, align: TextAlign.center),
              EditBox(
                key: const Key('players.nameField'),
                prefixIcon: const Icon(Icons.person_add),
                controller: _nameController,
                onSubmitted: submit,
                errorStatus: '',
                showKeyboard: false,
                autofocus: true,
                rightSideChild: IconButton(
                  key: const Key('players.confirmAdd'),
                  tooltip: localizations.lobbyAddPlayer,
                  onPressed: submit,
                  icon: const Icon(Icons.add),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (names != null && names.isNotEmpty) {
      widget.onAdd(names);
    }
  }

  /// Reads the comma-separated names typed so far, without players already
  /// at the table, and clears the field.
  List<String> _takeTypedNames() {
    final List<String> names = _nameController.text
        .toUpperCase()
        .split(',')
        .map((String name) => name.trim())
        .where(
          (String name) => name.isNotEmpty && !widget.players.contains(name),
        )
        .toSet()
        .toList();
    _nameController.clear();
    return names;
  }
}

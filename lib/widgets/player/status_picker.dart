import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/models/player/player_status.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

///
class StatusPicker extends StatefulWidget {
  ///
  const StatusPicker({
    super.key,
    required this.status,
    required this.onStatusChanged,
  });

  /// Callback function that is called when the player's status changes
  final Function(PlayerStatus) onStatusChanged;

  /// The current status of the player
  final PlayerStatus status;

  @override
  State<StatusPicker> createState() => _StatusPickerState();
}

class _StatusPickerState extends State<StatusPicker> {
  late PlayerStatus selectedStatus = findMatchingPlayerStatusInstance(
    widget.status.emoji,
    widget.status.phrase,
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    return DropdownButton<PlayerStatus>(
      value: selectedStatus,
      underline: const SizedBox.shrink(),
      iconEnabledColor: AppTheme.cream,
      // With no status picked the closed button says what it is for.
      selectedItemBuilder: (BuildContext _) => [
        for (final PlayerStatus status in playersStatuses)
          Center(
            child: TextBody(
              status.emoji.isEmpty
                  ? localizations.statusLabel
                  : '${status.emoji} ${_statusLabel(localizations, status)}',
            ),
          ),
      ],
      onChanged: (PlayerStatus? newValue) {
        setState(() {
          selectedStatus = newValue!;
        });
        if (newValue != null) {
          widget.onStatusChanged(newValue);
        }
      },
      items: playersStatuses.map((status) {
        final String label = _statusLabel(localizations, status);
        return DropdownMenuItem<PlayerStatus>(
          value: status,
          onTap: () {
            setState(() {
              selectedStatus = status;
            });
            widget.onStatusChanged(status);
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: ConstLayout.sizeS,
            children: [
              TextLabel(status.emoji, color: TextColor.accent),

              TextLabel(label, color: TextColor.accent),
            ],
          ),
        );
      }).toList(),
    );
  }

  /// Returns the localized label for a [PlayerStatus] entry.
  String _statusLabel(AppLocalizations localizations, PlayerStatus status) {
    switch (status.key) {
      case playerStatusKeyFeelingGood:
        return localizations.statusFeelingGood;
      case playerStatusKeyBrb:
        return localizations.statusBrb;
      case playerStatusKeyThinking:
        return localizations.statusThinking;
      case playerStatusKeyVoila:
        return localizations.statusVoila;
      case playerStatusKeyOhNo:
        return localizations.statusOhNo;
    }

    return status.phrase;
  }
}

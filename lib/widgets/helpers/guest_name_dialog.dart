import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/identity_service.dart';
import 'package:cards/widgets/helpers/name_entry_dialog.dart';
import 'package:material_ui/material_ui.dart';

/// Asks a guest for the name they play under and saves it on this device.
///
/// Returns the saved name, or null when cancelled.
Future<String?> askGuestName(
  BuildContext context, {
  required String confirmLabel,
}) async {
  final String current = await IdentityService.getGuestName() ?? '';
  if (!context.mounted) {
    return null;
  }
  final AppLocalizations localizations = AppLocalizations.of(context);
  final String? name = await showDialog<String>(
    context: context,
    builder: (BuildContext _) => NameEntryDialog(
      title: localizations.guestNameTitle,
      prompt: localizations.guestNamePrompt,
      hint: localizations.player,
      confirmLabel: confirmLabel,
      fieldKey: const Key('guest.name'),
      initialValue: current,
      maxLength: IdentityService.maxGuestNameLength,
    ),
  );
  if (name != null) {
    await IdentityService.saveGuestName(name);
  }
  return name;
}

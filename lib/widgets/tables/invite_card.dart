import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/buttons/my_button_round.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

/// Side of the invitation QR code (144).
const double inviteQrSize = 144.0;

/// How other players join a table: a QR code of [inviteUrl], the [tableName]
/// they can also search for (left out where the screen already shows it), a
/// [hint], and a button to share the link.
class InviteCard extends StatelessWidget {
  /// Creates the invitation for [inviteUrl].
  const InviteCard({
    super.key,
    required this.inviteUrl,
    this.tableName,
    required this.hint,
    this.canShare = true,
  });

  /// Whether to show the button that shares [inviteUrl].
  final bool canShare;

  /// What joining does here, shown under the table name.
  final String hint;

  /// Link encoded in the QR code and shared.
  final String inviteUrl;

  /// Name of the table being joined; hidden when null.
  final String? tableName;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: ConstLayout.sizeM,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(ConstLayout.radiusS),
          child: QrImageView(
            key: const Key('invite.qrCode'),
            data: inviteUrl,
            size: inviteQrSize,
            backgroundColor: Colors.white,
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: ConstLayout.sizeXS,
            children: [
              TextLabel(localizations.scanQrToJoin),
              if (tableName != null)
                TextLabel(
                  localizations.tableLabel(tableName!),
                  color: TextColor.accent,
                ),
              TextBody(hint, color: TextColor.muted),
              if (canShare)
                MyButtonRound(
                  key: const Key('invite.share'),
                  onTap: () =>
                      SharePlus.instance.share(ShareParams(text: inviteUrl)),
                  child: const Icon(Icons.ios_share, size: ConstLayout.iconS),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

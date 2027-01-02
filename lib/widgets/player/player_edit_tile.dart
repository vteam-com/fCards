import 'package:cards/models/app/app_theme.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/helpers/player_avatar.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// Compact player tile used while editing the Score Keeper player list.
class PlayerEditTile extends StatelessWidget {
  /// Creates an editable player tile with identity and remove action.
  const PlayerEditTile({
    super.key,
    required this.initials,
    required this.width,
    required this.editLabel,
    required this.removeTooltip,
    required this.onEditInitials,
    required this.onRemove,
    this.avatarUrl,
    this.email,
  });
  static const int _emailMaxLines = 1;

  /// Account avatar image URL, when available.
  final String? avatarUrl;

  /// Height shared by editable player and add-player cards.
  /// Height of the card itself (89).
  static const double cardHeight = ConstLayout.sizeXXL + ConstLayout.sizeXL;

  /// Localized label describing the initials edit action.
  final String editLabel;

  /// Account email, when available.
  final String? email;

  /// Player initials shown when no avatar image is available.
  final String initials;

  /// Largest comfortable player tile width on roomy screens.
  static const double maxWidth = 144.0;

  /// Smallest tile width before the row switches to horizontal scrolling.
  static const double minWidth = 55.0;

  /// Called when the identity area is tapped.
  final VoidCallback onEditInitials;

  /// Called when the remove action is tapped.
  final VoidCallback onRemove;

  /// How far the remove badge sits outside the card's top-left corner.
  static const double removeBadgeOverhang = ConstLayout.paddingM;

  /// Accessible tooltip for the icon-only remove button.
  final String removeTooltip;

  /// Height of the tile: the card plus the badge overhanging its corner.
  static const double tileHeight = cardHeight + removeBadgeOverhang;

  /// Responsive width selected by the parent player row.
  final double width;
  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final String? playerEmail = email;

    // A compact card with the avatar (and email) in the middle and the drag
    // handle in its top-right corner. Like removing an app on the iPhone
    // home screen, a grey minus badge sits on its top-left corner.
    return SizedBox(
      width: width,
      height: tileHeight,
      child: Stack(
        children: [
          Positioned.fill(
            left: removeBadgeOverhang,
            top: removeBadgeOverhang,
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.panelInputZone,
                border: Border.all(
                  color: AppTheme.paintFaded,
                  width: ConstLayout.strokeS,
                ),
                borderRadius: BorderRadius.circular(ConstLayout.radiusS),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Tooltip(
                      message: editLabel,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(
                          ConstLayout.radiusS,
                        ),
                        onTap: onEditInitials,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: ConstLayout.paddingM,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            spacing: ConstLayout.sizeXS,
                            children: [
                              PlayerAvatar(
                                radius: ConstLayout.sizeL,
                                photoUrl: avatarUrl,
                                initials: initials,
                              ),
                              if (playerEmail != null && playerEmail.isNotEmpty)
                                Tooltip(
                                  message: playerEmail,
                                  child: TextBody(
                                    playerEmail,
                                    maxLines: _emailMaxLines,
                                    overflow: TextOverflow.ellipsis,
                                    align: TextAlign.center,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: ConstLayout.paddingS,
                    right: ConstLayout.paddingS,
                    child: IgnorePointer(
                      child: Icon(
                        Icons.drag_indicator,
                        color: colorScheme.outline,
                        size: ConstLayout.iconXS,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            child: IconButton(
              tooltip: removeTooltip,
              constraints: const BoxConstraints.tightFor(
                width: ConstLayout.sizeXL,
                height: ConstLayout.sizeXL,
              ),
              padding: EdgeInsets.zero,
              alignment: Alignment.topLeft,
              onPressed: onRemove,
              icon: Container(
                width: ConstLayout.iconS,
                height: ConstLayout.iconS,
                decoration: BoxDecoration(
                  color: AppTheme.railBottom,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.paint,
                    width: ConstLayout.strokeS,
                  ),
                ),
                child: const Icon(
                  Icons.remove,
                  size: ConstLayout.iconXS,
                  color: AppTheme.cream,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

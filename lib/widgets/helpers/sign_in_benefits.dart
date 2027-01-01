import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/app/constants_layout.dart';
import 'package:cards/widgets/helpers/app_panel.dart';
import 'package:cards/widgets/text/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// Tells a guest what signing in adds to the game.
///
/// Lists only what an account really changes: everything else, including
/// every game, works the same for guests.
class SignInBenefits extends StatelessWidget {
  /// Creates the list of benefits.
  const SignInBenefits({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations localizations = AppLocalizations.of(context);
    return AppPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: ConstLayout.sizeS,
        children: [
          TextLabel(localizations.signInBenefitsTitle),
          _buildBenefit(
            context,
            Icons.emoji_events,
            localizations.signInBenefitStats,
          ),
          _buildBenefit(
            context,
            Icons.table_restaurant,
            localizations.signInBenefitTables,
          ),
          _buildBenefit(
            context,
            Icons.account_circle,
            localizations.signInBenefitProfile,
          ),
        ],
      ),
    );
  }

  /// One benefit: its icon, then text that wraps as needed.
  Widget _buildBenefit(BuildContext context, IconData icon, String text) {
    return Row(
      spacing: ConstLayout.sizeM,
      children: [
        Icon(
          icon,
          size: ConstLayout.iconS,
          color: Theme.of(context).colorScheme.secondary,
        ),
        Expanded(child: TextBody(text, align: TextAlign.start)),
      ],
    );
  }
}

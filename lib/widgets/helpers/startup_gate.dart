import 'package:cards/gen/l10n/app_localizations.dart';
import 'package:cards/models/game/backend_model.dart';
import 'package:cards/widgets/helpers/screen.dart';
import 'package:material_ui/material_ui.dart';

/// Shows a waiting screen until the backend has started, then its content.
///
/// Screens behind it can rely on a signed-in user, or on offline mode having
/// been chosen, from their first build.
class StartupGate extends StatefulWidget {
  /// Creates a gate in front of the screen made by [builder].
  const StartupGate({
    super.key,
    required this.builder,
    this.start = startBackend,
  });

  /// Builds the screen once startup has settled.
  final WidgetBuilder builder;

  /// Starts the backend, completing when it is ready or offline.
  final Future<void> Function() start;

  @override
  State<StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends State<StartupGate> {
  bool _isOpen = isBackendStartSettled;

  @override
  void initState() {
    super.initState();
    if (!_isOpen) {
      _open();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isOpen) {
      return widget.builder(context);
    }
    return Screen(
      title: AppLocalizations.of(context).appTitle,
      isWaiting: true,
      showAvatar: false,
      child: const SizedBox.shrink(),
    );
  }

  Future<void> _open() async {
    await widget.start();
    if (mounted) {
      setState(() => _isOpen = true);
    }
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/under_development_view.dart';
import '../../../l10n/generated/app_localizations.dart';

class MemorizationScreen extends StatelessWidget {
  const MemorizationScreen({super.key});

  @override
  Widget build(BuildContext context) => UnderDevelopmentView(
        title: AppLocalizations.of(context).navMemorization,
        phase: '5',
        icon: Icons.auto_stories_outlined,
      );
}

import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/under_development_view.dart';
import '../../../l10n/generated/app_localizations.dart';

class AssistantScreen extends StatelessWidget {
  const AssistantScreen({super.key});

  @override
  Widget build(BuildContext context) => UnderDevelopmentView(
        title: AppLocalizations.of(context).navAssistant,
        phase: '8',
        icon: Icons.forum_outlined,
      );
}

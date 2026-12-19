import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/under_development_view.dart';
import '../../../l10n/generated/app_localizations.dart';

class QuranScreen extends StatelessWidget {
  const QuranScreen({super.key});

  @override
  Widget build(BuildContext context) => UnderDevelopmentView(
        title: AppLocalizations.of(context).navQuran,
        phase: '4',
        icon: Icons.menu_book_outlined,
      );
}

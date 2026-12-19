import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import 'athar_empty_state.dart';
import 'athar_page.dart';
import 'athar_status.dart';

/// صفحة موحدة لكل قسم لم يُبنَ بعد، حتى لا يظهر زر أو قسم وهمي دون توضيح.
class UnderDevelopmentView extends StatelessWidget {
  const UnderDevelopmentView({
    super.key,
    required this.title,
    required this.phase,
    required this.icon,
    this.description,
  });

  final String title;

  /// رقم المرحلة في docs/ROADMAP.md (مثل "4" أو "6–7").
  final String phase;
  final IconData icon;

  /// وصف ما سيقدمه القسم عند اكتماله.
  final String? description;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AtharPage(
      title: title,
      body: AtharListView(
        children: [
          const SizedBox(height: 24),
          AtharEmptyState(
            icon: icon,
            title: l10n.underDevelopmentTitle,
            message: description ?? l10n.underDevelopmentBody(phase),
          ),
          if (description != null)
            Center(child: AtharStatusChip(label: l10n.plannedPhase(phase))),
        ],
      ),
    );
  }
}

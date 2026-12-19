import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';

/// عرض موحّد لكل قسم لم يُبنَ بعد، حتى لا يظهر زر أو قسم وهمي دون توضيح.
class UnderDevelopmentView extends StatelessWidget {
  const UnderDevelopmentView({
    super.key,
    required this.title,
    required this.phase,
    required this.icon,
  });

  final String title;

  /// رقم المرحلة في docs/ROADMAP.md (مثل "4" أو "6–7").
  final String phase;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 64, color: theme.colorScheme.primary),
              const SizedBox(height: 16),
              Text(
                l10n.underDevelopmentTitle,
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.underDevelopmentBody(phase),
                style: theme.textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

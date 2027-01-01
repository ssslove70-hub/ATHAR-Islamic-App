import 'package:material_ui/material_ui.dart';

import '../../../core/database/athar_database.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/isnad_repository.dart';

String statusLabel(AppLocalizations l10n, String status) => switch (status) {
  ScholarlyStatus.inReview => l10n.isnadStatusInReview,
  ScholarlyStatus.approved => l10n.isnadStatusApproved,
  ScholarlyStatus.rejected => l10n.isnadStatusRejected,
  _ => l10n.isnadStatusDraft,
};

String provenanceLabel(AppLocalizations l10n, String p) => switch (p) {
  Provenance.automated => l10n.isnadProvAutomated,
  Provenance.editorial => l10n.isnadProvEditorial,
  _ => l10n.isnadProvTransmitted,
};

/// شارة صغيرة للحالة أو المصدر أو الاقتراح الآلي.
class IsnadBadge extends StatelessWidget {
  const IsnadBadge(this.label, {super.key, this.warn = false});

  final String label;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AtharSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: warn ? cs.errorContainer : cs.secondaryContainer,
        borderRadius: BorderRadius.circular(AtharRadius.pill),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: warn ? cs.onErrorContainer : cs.onSecondaryContainer,
        ),
      ),
    );
  }
}

/// «المصدر — الطبعة · الجزء · الصفحة · الرقم».
String citationText(
  AppLocalizations l10n,
  ScholarlySource? s, {
  String? volume,
  String? page,
  String? number,
}) {
  final parts = <String>[
    if (s != null) s.title,
    if (s?.edition != null) '${l10n.isnadEdition}: ${s!.edition}',
    if (volume != null) '${l10n.isnadVolume} $volume',
    if (page != null) '${l10n.isnadPage} $page',
    if (number != null) '${l10n.isnadNumber} $number',
  ];
  return parts.join(' · ');
}

/// عنوان قسم صغير داخل صفحة.
class IsnadSubheader extends StatelessWidget {
  const IsnadSubheader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      top: AtharSpacing.lg,
      bottom: AtharSpacing.sm,
    ),
    child: Text(title, style: Theme.of(context).textTheme.titleSmall),
  );
}

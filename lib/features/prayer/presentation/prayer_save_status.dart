import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/prayer_settings_codec.dart';
import 'prayer_persistence.dart';

/// سطر يقول بصدق أين تُحفظ إعدادات الصلاة الآن: في الذاكرة، أو على الجهاز،
/// أو أن الحفظ فشل (مع زر إعادة المحاولة).
class PrayerSaveStatusNote extends ConsumerWidget {
  const PrayerSaveStatusNote({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final status = ref.watch(prayerPersistenceProvider.select((s) => s.status));
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return switch (status) {
      PrayerSaveStatus.memoryOnly => Text(
        l10n.prayerNotSavedNote,
        style: muted,
      ),
      // لا يُقال «محفوظة» عن إعدادات لم تُقرأ من القاعدة.
      PrayerSaveStatus.notLoaded => Text(l10n.prayerReadFailed, style: muted),
      PrayerSaveStatus.saved => Text(l10n.prayerSavedNote, style: muted),
      PrayerSaveStatus.saving => Text(l10n.prayerSavingNote, style: muted),
      PrayerSaveStatus.failed => Semantics(
        container: true,
        liveRegion: true,
        child: Wrap(
          spacing: AtharSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              l10n.prayerSaveFailedNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
            TextButton.icon(
              key: const Key('prayer-save-retry'),
              onPressed: () =>
                  ref.read(prayerPersistenceProvider.notifier).retry(),
              icon: const Icon(Icons.refresh),
              label: Text(l10n.prayerSaveRetry),
            ),
          ],
        ),
      ),
    };
  }
}

/// لافتة تُظهر ما لم يُستعد من الإعدادات المحفوظة عند التشغيل، حتى تُغلق.
class PrayerRestoreBanner extends ConsumerWidget {
  const PrayerRestoreBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(prayerPersistenceProvider);
    if (!state.readFailed && state.issues.isEmpty) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final lines = [
      if (state.readFailed) l10n.prayerReadFailed,
      for (final issue in PrayerRestoreIssue.values)
        if (state.issues.contains(issue)) restoreIssueText(l10n, issue),
    ];
    return Padding(
      key: const Key('prayer-restore-banner'),
      padding: const EdgeInsets.only(bottom: AtharSpacing.md),
      child: Semantics(
        container: true,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AtharSpacing.md),
          decoration: BoxDecoration(
            color: scheme.errorContainer,
            borderRadius: BorderRadius.circular(AtharRadius.md),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.info_outline, color: scheme.onErrorContainer),
                  const SizedBox(width: AtharSpacing.sm),
                  Expanded(
                    child: Text(
                      l10n.prayerRestoreTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AtharSpacing.sm),
              for (final line in lines)
                Padding(
                  padding: const EdgeInsets.only(bottom: AtharSpacing.xs),
                  child: Text(
                    '• $line',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onErrorContainer,
                    ),
                  ),
                ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  key: const Key('prayer-restore-dismiss'),
                  onPressed: () => ref
                      .read(prayerPersistenceProvider.notifier)
                      .dismissIssues(),
                  child: Text(l10n.prayerRestoreDismiss),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String restoreIssueText(
  AppLocalizations l10n,
  PrayerRestoreIssue issue,
) => switch (issue) {
  PrayerRestoreIssue.newerFormat => l10n.prayerRestoreNewerFormat,
  PrayerRestoreIssue.invalidFormat => l10n.prayerRestoreInvalidFormat,
  PrayerRestoreIssue.unknownMethod => l10n.prayerRestoreUnknownMethod,
  PrayerRestoreIssue.invalidMadhab => l10n.prayerRestoreInvalidMadhab,
  PrayerRestoreIssue.invalidHighLatitudeRule => l10n.prayerRestoreInvalidRule,
  PrayerRestoreIssue.invalidAdjustment => l10n.prayerRestoreInvalidAdjustment,
  PrayerRestoreIssue.invalidLocation => l10n.prayerRestoreInvalidLocation,
  PrayerRestoreIssue.unknownTimeZone => l10n.prayerRestoreUnknownTimeZone,
};

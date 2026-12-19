import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/athar_card.dart';
import '../../../l10n/generated/app_localizations.dart';

/// أسماء الصلوات الست بالترتيب (أسماء فقط — لا أوقات).
List<(IconData, String)> prayerNames(AppLocalizations l10n) => [
      (Icons.nights_stay_outlined, l10n.prayerFajr),
      (Icons.wb_twilight_rounded, l10n.prayerSunrise),
      (Icons.wb_sunny_outlined, l10n.prayerDhuhr),
      (Icons.light_mode_outlined, l10n.prayerAsr),
      (Icons.brightness_4_outlined, l10n.prayerMaghrib),
      (Icons.bedtime_outlined, l10n.prayerIsha),
    ];

/// بطاقة مواقيت الصلاة في الرئيسية: تصميم بلا أوقات حتى تُفعَّل الخدمة.
class PrayerOverviewCard extends StatelessWidget {
  const PrayerOverviewCard({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AtharCard(
      key: const Key('prayer-card'),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.prayerNext,
                      style: theme.textTheme.labelMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    Text('—', style: theme.textTheme.headlineSmall),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    l10n.prayerCountdown,
                    style: theme.textTheme.labelMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  Text(
                    '--:--',
                    textDirection: TextDirection.ltr,
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AtharSpacing.lg),
          const PrayerTimeline(),
          const SizedBox(height: AtharSpacing.md),
          Text(
            l10n.prayerNotActive,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// تسلسل الصلوات الست. المؤشر غير مفعّل لعدم وجود أوقات محسوبة.
class PrayerTimeline extends StatelessWidget {
  const PrayerTimeline({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final names = prayerNames(l10n);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < names.length; i++)
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 2,
                        color: i == 0 ? Colors.transparent : scheme.outlineVariant,
                      ),
                    ),
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: scheme.surface,
                        border: Border.all(color: scheme.outline, width: 2),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 2,
                        color: i == names.length - 1
                            ? Colors.transparent
                            : scheme.outlineVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AtharSpacing.xs),
                Text(
                  names[i].$2,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/athar_card.dart';
import '../../../core/widgets/athar_logo.dart';
import '../../../core/widgets/athar_motion.dart';
import '../../../core/widgets/athar_page.dart';
import '../../../core/widgets/athar_section_header.dart';
import '../../../core/widgets/athar_status.dart';
import '../../../l10n/generated/app_localizations.dart';

/// واجهة «رفيق أثر». غير مرتبطة بأي نموذج ذكاء اصطناعي في هذه المرحلة،
/// ولا تعرض أي إجابة؛ الإدخال والإرسال معطّلان بوضوح.
class AssistantScreen extends StatelessWidget {
  const AssistantScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    var i = 0;
    final suggestions = [
      (Icons.menu_book_rounded, l10n.suggestTafsir),
      (Icons.format_quote_rounded, l10n.suggestHadith),
      (Icons.balance_rounded, l10n.suggestFiqh),
      (Icons.graphic_eq_rounded, l10n.suggestTajweed),
      (Icons.translate_rounded, l10n.suggestLanguage),
    ];
    final anatomy = [
      (Icons.notes_rounded, l10n.anatomyAnswer, l10n.anatomyAnswerDesc),
      (Icons.format_quote_rounded, l10n.anatomyQuotes, l10n.anatomyQuotesDesc),
      (Icons.library_books_outlined, l10n.anatomySources, l10n.anatomySourcesDesc),
      (Icons.call_split_rounded, l10n.anatomyDisagreement, l10n.anatomyDisagreementDesc),
      (Icons.verified_outlined, l10n.anatomyConfidence, l10n.anatomyConfidenceDesc),
      (Icons.flag_outlined, l10n.anatomyReport, l10n.anatomyReportDesc),
    ];

    return AtharPage(
      body: Column(
        children: [
          Expanded(
            child: AtharListView(
              children: [
                const SizedBox(height: AtharSpacing.sm),
                // هوية المساعد: هالة دائرية بدل فقاعات المحادثة التقليدية.
                AtharFadeIn(
                  index: i++,
                  child: AtharCard(
                    gradient: AtharGradients.hero(theme.brightness),
                    borderRadius: AtharRadius.hero,
                    padding: const EdgeInsets.all(AtharSpacing.xl),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(AtharSpacing.md),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.matteGold, width: 1.5),
                            color: Colors.white.withValues(alpha: 0.08),
                          ),
                          child: const AtharLogo(size: 56),
                        ),
                        const SizedBox(height: AtharSpacing.md),
                        Text(
                          l10n.navAssistant,
                          style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: AtharSpacing.xs),
                        Text(
                          l10n.assistantTagline,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AtharSpacing.lg),
                AtharFadeIn(
                  index: i++,
                  child: AtharStatusBanner(
                    key: const Key('assistant-status'),
                    phase: '8',
                    title: l10n.assistantStatusTitle,
                    message: l10n.assistantStatusMessage,
                  ),
                ),
                AtharSectionHeader(title: l10n.assistantSuggestedTitle),
                Wrap(
                  spacing: AtharSpacing.sm,
                  runSpacing: AtharSpacing.sm,
                  children: [
                    for (final (icon, text) in suggestions)
                      Chip(
                        avatar: Icon(icon, size: AtharSizes.iconSm, color: scheme.primary),
                        label: Text(text),
                      ),
                  ],
                ),
                AtharSectionHeader(title: l10n.assistantAnatomyTitle),
                AtharFadeIn(
                  index: i++,
                  child: AtharCard(
                    key: const Key('assistant-anatomy'),
                    child: Column(
                      children: [
                        for (final (icon, title, desc) in anatomy)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(icon),
                            title: Text(title, style: theme.textTheme.titleSmall),
                            subtitle: Text(desc),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AtharSpacing.md),
                Text(
                  l10n.assistantNotFatwa,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          _Composer(l10n: l10n),
        ],
      ),
    );
  }
}

/// شريط الإدخال: معطّل بالكامل حتى تفعيل المساعد.
class _Composer extends StatelessWidget {
  const _Composer({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: AtharContentWidth(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AtharSpacing.page - 8,
            AtharSpacing.sm,
            AtharSpacing.page - 8,
            AtharSpacing.sm,
          ),
          child: Row(
            children: [
              IconButton(
                tooltip: l10n.assistantVoice,
                onPressed: null,
                icon: const Icon(Icons.mic_none_rounded),
              ),
              Expanded(
                child: TextField(
                  key: const Key('assistant-input'),
                  enabled: false,
                  minLines: 1,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: l10n.assistantInputHint,
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: AtharSpacing.xs),
              IconButton.filled(
                key: const Key('assistant-send'),
                tooltip: l10n.assistantSend,
                onPressed: null,
                icon: Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? Icons.send_rounded
                      : Icons.send_rounded,
                  textDirection: Directionality.of(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

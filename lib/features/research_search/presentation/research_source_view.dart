import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../domain/research_source.dart';

/// (أيقونة، اسم، وصف) لكل مصدر من ملفات الترجمة.
(IconData, String, String) researchSourceView(AppLocalizations l10n, ResearchSource s) =>
    switch (s.id) {
      'dorar' => (Icons.format_quote_rounded, l10n.researchSrcDorar, l10n.researchSrcDorarDesc),
      'alifta-sunnah' => (Icons.menu_book_outlined, l10n.researchSrcAlifta, l10n.researchSrcAliftaDesc),
      'shamela' => (Icons.local_library_outlined, l10n.researchSrcShamela, l10n.researchSrcShamelaDesc),
      'ketabonline' => (Icons.auto_stories_outlined, l10n.researchSrcKetab, l10n.researchSrcKetabDesc),
      'waqfeya' => (Icons.collections_bookmark_outlined, l10n.researchSrcWaqfeya, l10n.researchSrcWaqfeyaDesc),
      'turath' => (Icons.history_edu_outlined, l10n.researchSrcTurath, l10n.researchSrcTurathDesc),
      'openalex' => (Icons.hub_outlined, l10n.researchSrcOpenalex, l10n.researchSrcOpenalexDesc),
      'crossref' => (Icons.article_outlined, l10n.researchSrcCrossref, l10n.researchSrcCrossrefDesc),
      _ => throw ArgumentError.value(s.id, 'source'),
    };

String researchGroupTitle(AppLocalizations l10n, ResearchSourceGroup g) => switch (g) {
      ResearchSourceGroup.shariaHadith => l10n.researchGroupSharia,
      ResearchSourceGroup.booksManuscripts => l10n.researchGroupBooks,
      ResearchSourceGroup.academic => l10n.researchGroupAcademic,
    };

String researchStatusLabel(AppLocalizations l10n, ResearchIntegrationStatus s) => switch (s) {
      ResearchIntegrationStatus.externalSearch => l10n.researchStatusExternal,
      ResearchIntegrationStatus.needsPermission => l10n.researchStatusNeedsPermission,
      ResearchIntegrationStatus.apiNotIntegrated => l10n.researchStatusApiNotIntegrated,
    };

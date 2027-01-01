import '../../../l10n/generated/app_localizations.dart';
import '../domain/library_search.dart';
import '../domain/library_source.dart';

String categoryLabel(AppLocalizations l, LibraryCategory c) => switch (c) {
  LibraryCategory.hadith => l.libCatHadith,
  LibraryCategory.quran => l.libCatQuran,
  LibraryCategory.fiqh => l.libCatFiqh,
  LibraryCategory.aqidah => l.libCatAqidah,
  LibraryCategory.rijal => l.libCatRijal,
  LibraryCategory.lugha => l.libCatLugha,
  LibraryCategory.tarikh => l.libCatTarikh,
  LibraryCategory.manuscripts => l.libCatManuscripts,
  LibraryCategory.general => l.libCatGeneral,
};

String integrationLabel(AppLocalizations l, IntegrationStatus s) => switch (s) {
  IntegrationStatus.connected => l.libStatusConnected,
  IntegrationStatus.documentedApiNeedsKey => l.libStatusNeedsKey,
  IntegrationStatus.documentedMcp => l.libStatusMcp,
  IntegrationStatus.externalSearchLink => l.libStatusExternal,
  IntegrationStatus.catalogOnly => l.libStatusCatalog,
  IntegrationStatus.needsRightsApproval => l.libStatusRights,
  IntegrationStatus.underStudy => l.libStatusStudy,
};

String stateLabel(AppLocalizations l, SourceState s) => switch (s) {
  SourceState.ok => l.libStateOk,
  SourceState.empty => l.libStateEmpty,
  SourceState.offline => l.libStateOffline,
  SourceState.failed => l.libStateFailed,
  SourceState.timedOut => l.libStateTimedOut,
  SourceState.needsKey => l.libStateNeedsKey,
  SourceState.needsAccount => l.libStateNeedsAccount,
  SourceState.externalOnly => l.libStateExternal,
  SourceState.needsRights => l.libStateRights,
  SourceState.notLinked => l.libStateNotLinked,
};

String provenanceLabel(AppLocalizations l, HitProvenance p) => switch (p) {
  HitProvenance.transmitted => l.libProvTransmitted,
  HitProvenance.userDocumented => l.libProvUser,
  HitProvenance.automated => l.libProvAutomated,
};

String documentationLabel(AppLocalizations l, DocumentationLevel d) =>
    switch (d) {
      DocumentationLevel.verifiedText => l.libDocVerified,
      DocumentationLevel.approved => l.libDocApproved,
      DocumentationLevel.draft => l.libDocDraft,
      DocumentationLevel.providerText => l.libDocProvider,
    };

String materialLabel(AppLocalizations l, HitMaterial m) => switch (m) {
  HitMaterial.ayah => l.libMatAyah,
  HitMaterial.hadith => l.libMatHadith,
  HitMaterial.narrator => l.libMatNarrator,
  HitMaterial.criticStatement => l.libMatCritic,
  HitMaterial.fiqh => l.libMatFiqh,
  HitMaterial.book => l.libMatBook,
  HitMaterial.other => l.libMatOther,
};

String providerLabel(AppLocalizations l, ProviderType p) => switch (p) {
  ProviderType.bundled => l.libProvBundled,
  ProviderType.local => l.libProvLocal,
  ProviderType.api => l.libProvApi,
  ProviderType.website => l.libProvWebsite,
  ProviderType.catalog => l.libProvCatalog,
};

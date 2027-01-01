import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/athar_buttons.dart';
import '../../../core/widgets/athar_page.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/isnad_import.dart';
import '../domain/isnad_import_format.dart';
import 'isnad_providers.dart';

/// استيراد ملف محتوى علمي (docs/IMPORT.md): لصق، ثم تقرير المراجعة، ثم حفظ
/// مسودات. لا يُحفظ شيء إن كان في الملف خطأ واحد، ولا يُعتمد شيء هنا.
class IsnadImportScreen extends ConsumerStatefulWidget {
  const IsnadImportScreen({super.key});

  @override
  ConsumerState<IsnadImportScreen> createState() => _IsnadImportState();
}

class _IsnadImportState extends ConsumerState<IsnadImportScreen> {
  final _text = TextEditingController();
  ImportReport? _report;
  ImportResult? _result;
  bool _busy = false;
  String? _failure;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _check() => setState(() {
    _report = checkImport(_text.text);
    _result = null;
    _failure = null;
  });

  Future<void> _import() async {
    final report = _report;
    if (report == null || !report.ok) return;
    setState(() => _busy = true);
    try {
      final repo = await ref.read(isnadRepositoryProvider.future);
      final label = _labelOf(_text.text);
      final result = await IsnadImporter(repo).apply(report, label: label);
      ref.read(isnadRefreshProvider.notifier).bump();
      if (mounted) {
        setState(() {
          _result = result;
          _report = null;
        });
      }
    } on Object catch (e) {
      if (mounted) setState(() => _failure = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static String? _labelOf(String text) {
    final m = RegExp(r'"label"\s*:\s*"([^"]{1,200})"').firstMatch(text);
    return m?[1];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final report = _report;
    return AtharPage(
      title: l10n.isnadImportTitle,
      // قائمة غير كسولة: المحتوى قصير، وكل عناصر التقرير حاضرة للقراءة.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AtharSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.isnadImportIntro, style: theme.textTheme.bodyMedium),
            const SizedBox(height: AtharSpacing.md),
            TextField(
              key: const Key('isnad-import-text'),
              controller: _text,
              minLines: 6,
              maxLines: 14,
              textDirection: TextDirection.ltr,
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
              ),
              decoration: InputDecoration(
                labelText: l10n.isnadImportPaste,
                alignLabelWithHint: true,
              ),
              onChanged: (_) => setState(() => _report = null),
            ),
            const SizedBox(height: AtharSpacing.md),
            OutlinedButton.icon(
              key: const Key('isnad-import-check'),
              icon: const Icon(Icons.fact_check_outlined),
              label: Text(l10n.isnadImportCheck),
              onPressed: _busy ? null : _check,
            ),
            if (report != null) ...[
              const SizedBox(height: AtharSpacing.lg),
              Text(
                report.ok ? l10n.isnadImportReady : l10n.isnadImportBlocked,
                key: const Key('isnad-import-verdict'),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: report.ok
                      ? theme.colorScheme.primary
                      : theme.colorScheme.error,
                ),
              ),
              const SizedBox(height: AtharSpacing.sm),
              Text(
                l10n.isnadImportCounts(
                  report.counts['sources']!,
                  report.counts['narrators']!,
                  report.counts['hadiths']!,
                  report.counts['isnads']!,
                  report.bundle.total,
                ),
              ),
              for (final e in report.errors)
                ListTile(
                  dense: true,
                  leading: Icon(
                    Icons.error_outline,
                    color: theme.colorScheme.error,
                  ),
                  title: Text(e.message, textDirection: TextDirection.ltr),
                  subtitle: Text(e.path, textDirection: TextDirection.ltr),
                ),
              for (final w in report.warnings)
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.info_outline),
                  title: Text(w.message, textDirection: TextDirection.ltr),
                  subtitle: Text(w.path, textDirection: TextDirection.ltr),
                ),
              const SizedBox(height: AtharSpacing.md),
              AtharPrimaryButton(
                key: const Key('isnad-import-apply'),
                label: l10n.isnadImportApply,
                icon: Icons.download_done_outlined,
                expand: true,
                onPressed: report.ok && !_busy ? _import : null,
              ),
            ],
            if (_result != null) ...[
              const SizedBox(height: AtharSpacing.lg),
              Text(
                l10n.isnadImportDone(_result!.total),
                key: const Key('isnad-import-done'),
              ),
            ],
            if (_failure != null) ...[
              const SizedBox(height: AtharSpacing.lg),
              Text(
                l10n.isnadImportFailed(_failure!),
                key: const Key('isnad-import-failed'),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

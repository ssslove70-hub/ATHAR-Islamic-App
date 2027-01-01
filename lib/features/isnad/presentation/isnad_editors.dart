import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/athar_database.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/athar_buttons.dart';
import '../../../core/widgets/athar_page.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../fiqh/presentation/fiqh_labels.dart';
import '../../fiqh/presentation/fiqh_providers.dart';
import '../../quran/domain/ayah_counts.dart';
import '../data/isnad_repository.dart';
import '../domain/isnad_chain.dart';
import 'isnad_providers.dart';
import 'isnad_widgets.dart';

// محررات موسوعة المسائل الفقهية: تستعمل هيكل النماذج وحقول العزو نفسها.
part '../../fiqh/presentation/fiqh_editors.dart';

/// هيكل مشترك للنماذج: حقول، ثم زر حفظ يستدعي [save] ويبلغ بالنتيجة.
class _EditorPage extends ConsumerStatefulWidget {
  const _EditorPage({
    required this.title,
    required this.fields,
    required this.save,
  });

  final String title;
  final List<Widget> Function(BuildContext, VoidCallback refresh) fields;
  final Future<void> Function(IsnadRepository) save;

  @override
  ConsumerState<_EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends ConsumerState<_EditorPage> {
  final _form = GlobalKey<FormState>();
  bool _busy = false;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await widget.save(await ref.read(isnadRepositoryProvider.future));
      ref.read(isnadRefreshProvider.notifier).bump();
      messenger.showSnackBar(SnackBar(content: Text(l10n.isnadSaved)));
      if (mounted) context.pop();
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.isnadSaveFailed('$e'))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AtharPage(
      title: widget.title,
      body: Form(
        key: _form,
        child: AtharListView(
          children: [
            ...widget.fields(context, () => setState(() {})),
            const SizedBox(height: AtharSpacing.lg),
            AtharPrimaryButton(
              key: const Key('isnad-save'),
              label: l10n.isnadSave,
              icon: Icons.save_outlined,
              expand: true,
              onPressed: _busy ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}

Widget _field(
  BuildContext context,
  TextEditingController c,
  String label, {
  bool required = false,
  int lines = 1,
  bool number = false,
  Key? key,
}) {
  final l10n = AppLocalizations.of(context);
  return Padding(
    padding: const EdgeInsets.only(bottom: AtharSpacing.sm),
    child: TextFormField(
      key: key,
      controller: c,
      minLines: lines,
      maxLines: lines == 1 ? 1 : null,
      keyboardType: number ? TextInputType.number : null,
      decoration: InputDecoration(labelText: label),
      validator: (v) {
        if (required && (v == null || v.trim().isEmpty)) {
          return l10n.isnadRequired;
        }
        if (number && v != null && v.isNotEmpty && int.tryParse(v) == null) {
          return l10n.isnadRequired;
        }
        return null;
      },
    ),
  );
}

/// اختيار مصدر مع الجزء والصفحة والرقم.
class _CitationFields extends ConsumerWidget {
  const _CitationFields({
    required this.sourceId,
    required this.onSource,
    required this.volume,
    required this.page,
    this.number,
    this.required = true,
  });

  final String? sourceId;
  final ValueChanged<String?> onSource;
  final TextEditingController volume;
  final TextEditingController page;
  final TextEditingController? number;
  final bool required;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sources = ref.watch(
      isnadSearchProvider((
        mode: IsnadSearchMode.source,
        query: '',
        sourceId: null,
      )),
    );
    final list = sources.value?.sources ?? const <ScholarlySource>[];
    return Column(
      children: [
        DropdownButtonFormField<String>(
          key: const Key('isnad-source-field'),
          initialValue: sourceId,
          decoration: InputDecoration(
            labelText: l10n.isnadSource,
            helperText: list.isEmpty ? l10n.isnadNoSources : null,
          ),
          items: [
            for (final s in list)
              DropdownMenuItem(value: s.id, child: Text(s.title)),
          ],
          onChanged: onSource,
          validator: (v) => required && v == null ? l10n.isnadRequired : null,
        ),
        Row(
          children: [
            Expanded(child: _field(context, volume, l10n.isnadVolume)),
            const SizedBox(width: AtharSpacing.sm),
            Expanded(child: _field(context, page, l10n.isnadPage)),
            if (number != null) ...[
              const SizedBox(width: AtharSpacing.sm),
              Expanded(child: _field(context, number!, l10n.isnadNumber)),
            ],
          ],
        ),
      ],
    );
  }
}

String? _t(TextEditingController c) =>
    c.text.trim().isEmpty ? null : c.text.trim();

// ------------------------------------------------------------------ المصدر
class SourceEditorScreen extends StatefulWidget {
  const SourceEditorScreen({super.key});

  @override
  State<SourceEditorScreen> createState() => _SourceEditorState();
}

class _SourceEditorState extends State<SourceEditorScreen> {
  final _title = TextEditingController();
  final _author = TextEditingController();
  final _edition = TextEditingController();
  final _publisher = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _EditorPage(
      title: l10n.isnadAddSource,
      fields: (c, _) => [
        _field(
          c,
          _title,
          l10n.isnadSourceTitle,
          required: true,
          key: const Key('isnad-source-title'),
        ),
        _field(c, _author, l10n.isnadAuthor),
        _field(c, _edition, l10n.isnadEdition),
        _field(c, _publisher, l10n.isnadPublisher),
      ],
      save: (r) => r.addSource(
        title: _title.text,
        author: _t(_author),
        edition: _t(_edition),
        publisher: _t(_publisher),
      ),
    );
  }
}

// ------------------------------------------------------------------- الراوي
class NarratorEditorScreen extends StatefulWidget {
  const NarratorEditorScreen({super.key});

  @override
  State<NarratorEditorScreen> createState() => _NarratorEditorState();
}

class _NarratorEditorState extends State<NarratorEditorScreen> {
  final _name = TextEditingController();
  final _kunya = TextEditingController();
  final _nisba = TextEditingController();
  final _tabaqa = TextEditingController();
  final _death = TextEditingController();
  final _bio = TextEditingController();
  final _volume = TextEditingController();
  final _page = TextEditingController();
  String? _source;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _EditorPage(
      title: l10n.isnadAddNarrator,
      fields: (c, refresh) => [
        _field(
          c,
          _name,
          l10n.isnadName,
          required: true,
          key: const Key('isnad-narrator-name'),
        ),
        _field(c, _kunya, l10n.isnadKunya),
        _field(c, _nisba, l10n.isnadNisba),
        Row(
          children: [
            Expanded(child: _field(c, _tabaqa, l10n.isnadTabaqa, number: true)),
            const SizedBox(width: AtharSpacing.sm),
            Expanded(child: _field(c, _death, l10n.isnadDeathAh, number: true)),
          ],
        ),
        _field(c, _bio, l10n.isnadBio, lines: 4),
        _CitationFields(
          sourceId: _source,
          onSource: (v) => setState(() => _source = v),
          volume: _volume,
          page: _page,
          required: false,
        ),
      ],
      save: (r) {
        if (_t(_bio) != null && _source == null) {
          throw ArgumentError(l10n.isnadBioNeedsSource);
        }
        return r.addNarrator(
          name: _name.text,
          kunya: _t(_kunya),
          nisba: _t(_nisba),
          tabaqa: int.tryParse(_tabaqa.text),
          deathAh: int.tryParse(_death.text),
          bio: _t(_bio),
          bioSource: _source == null
              ? null
              : Citation(_source!, volume: _t(_volume), page: _t(_page)),
        );
      },
    );
  }
}

// ------------------------------------------------------------------- الحديث
class HadithEditorScreen extends StatefulWidget {
  const HadithEditorScreen({super.key});

  @override
  State<HadithEditorScreen> createState() => _HadithEditorState();
}

class _HadithEditorState extends State<HadithEditorScreen> {
  final _title = TextEditingController();
  final _matn = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _EditorPage(
      title: l10n.isnadAddHadith,
      fields: (c, _) => [
        _field(
          c,
          _title,
          l10n.isnadHadithTitle,
          required: true,
          key: const Key('isnad-hadith-title'),
        ),
        _field(
          c,
          _matn,
          l10n.isnadMatn,
          required: true,
          lines: 4,
          key: const Key('isnad-hadith-matn'),
        ),
      ],
      save: (r) => r.addHadith(title: _title.text, matn: _matn.text),
    );
  }
}

// -------------------------------------------------------------------- الطريق
class IsnadEditorScreen extends ConsumerStatefulWidget {
  const IsnadEditorScreen({super.key, required this.hadithId});

  final String hadithId;

  @override
  ConsumerState<IsnadEditorScreen> createState() => _IsnadEditorState();
}

class _IsnadEditorState extends ConsumerState<IsnadEditorScreen> {
  final _raw = TextEditingController();
  final _matn = TextEditingController();
  final _volume = TextEditingController();
  final _page = TextEditingController();
  final _number = TextEditingController();
  String? _source;
  bool _suggested = false;
  final _links =
      <
        ({
          TextEditingController name,
          TextEditingController form,
          Narrator? narrator,
        })
      >[];

  void _addLink([ChainLink? l]) => _links.add((
    name: TextEditingController(text: l?.name),
    form: TextEditingController(text: l?.form),
    narrator: null,
  ));

  Future<void> _pickNarrator(int i) async {
    final picked = await showDialog<Narrator>(
      context: context,
      builder: (_) => _NarratorPicker(initial: _links[i].name.text),
    );
    if (picked == null) return;
    setState(
      () => _links[i] = (
        name: _links[i].name,
        form: _links[i].form,
        narrator: picked,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _EditorPage(
      title: l10n.isnadAddIsnad,
      fields: (c, refresh) => [
        _CitationFields(
          sourceId: _source,
          onSource: (v) => setState(() => _source = v),
          volume: _volume,
          page: _page,
          number: _number,
        ),
        _field(
          c,
          _raw,
          l10n.isnadRawText,
          required: true,
          lines: 3,
          key: const Key('isnad-raw'),
        ),
        _field(c, _matn, l10n.isnadRouteMatn, lines: 2),
        OutlinedButton.icon(
          key: const Key('isnad-suggest'),
          icon: const Icon(Icons.auto_fix_high_outlined),
          label: Text(l10n.isnadSuggestChain),
          onPressed: () => setState(() {
            _links.clear();
            suggestChain(_raw.text).forEach(_addLink);
            _suggested = true;
          }),
        ),
        if (_suggested)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AtharSpacing.sm),
            child: IsnadBadge(l10n.isnadSuggestNote, warn: true),
          ),
        for (var i = 0; i < _links.length; i++)
          Row(
            key: Key('isnad-link-$i'),
            children: [
              CircleAvatar(radius: 14, child: Text('${i + 1}')),
              const SizedBox(width: AtharSpacing.sm),
              SizedBox(
                width: 90,
                child: _field(c, _links[i].form, l10n.isnadForm),
              ),
              const SizedBox(width: AtharSpacing.sm),
              Expanded(
                child: _field(
                  c,
                  _links[i].name,
                  l10n.isnadName,
                  required: true,
                ),
              ),
              IconButton(
                tooltip: _links[i].narrator == null
                    ? l10n.isnadLinkNarrator
                    : l10n.isnadUnlink,
                icon: Icon(
                  _links[i].narrator == null
                      ? Icons.link_rounded
                      : Icons.link_off_rounded,
                ),
                onPressed: _links[i].narrator == null
                    ? () => _pickNarrator(i)
                    : () => setState(
                        () => _links[i] = (
                          name: _links[i].name,
                          form: _links[i].form,
                          narrator: null,
                        ),
                      ),
              ),
              IconButton(
                tooltip: l10n.isnadRemove,
                icon: const Icon(Icons.close_rounded),
                onPressed: () => setState(() => _links.removeAt(i)),
              ),
            ],
          ),
        TextButton.icon(
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.isnadAddLink),
          onPressed: () => setState(_addLink),
        ),
      ],
      save: (r) => r.addIsnad(
        hadithId: widget.hadithId,
        citation: Citation(
          _source!,
          volume: _t(_volume),
          page: _t(_page),
          number: _t(_number),
        ),
        rawText: _raw.text, // كما أُدخل، دون تشذيب.
        matnText: _t(_matn),
        chain: [
          for (final l in _links)
            ChainLink(
              name: l.name.text.trim(),
              form: _t(l.form),
              narratorId: l.narrator?.id,
            ),
        ],
        provenance: _suggested ? Provenance.automated : Provenance.transmitted,
      ),
    );
  }
}

class _NarratorPicker extends ConsumerStatefulWidget {
  const _NarratorPicker({required this.initial});

  final String initial;

  @override
  ConsumerState<_NarratorPicker> createState() => _NarratorPickerState();
}

class _NarratorPickerState extends ConsumerState<_NarratorPicker> {
  late String _q = widget.initial;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final r = ref.watch(
      isnadSearchProvider((
        mode: IsnadSearchMode.narrator,
        query: _q,
        sourceId: null,
      )),
    );
    final list = r.value?.narrators ?? const <Narrator>[];
    return AlertDialog(
      title: Text(l10n.isnadChooseNarrator),
      content: SizedBox(
        width: 400,
        height: 360,
        child: Column(
          children: [
            TextFormField(
              initialValue: _q,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (v) => setState(() => _q = v),
            ),
            Expanded(
              child: list.isEmpty
                  ? Center(child: Text(l10n.isnadNoResults))
                  : ListView(
                      children: [
                        for (final n in list)
                          ListTile(
                            title: Text(n.name),
                            subtitle: Text(
                              [
                                n.kunya,
                                n.nisba,
                                if (n.deathAh != null) '${n.deathAh}',
                              ].whereType<String>().join(' · '),
                            ),
                            onTap: () => Navigator.of(context).pop(n),
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------------- المدار
class MadarEditorScreen extends ConsumerStatefulWidget {
  const MadarEditorScreen({super.key, required this.hadithId});

  final String hadithId;

  @override
  ConsumerState<MadarEditorScreen> createState() => _MadarEditorState();
}

class _MadarEditorState extends ConsumerState<MadarEditorScreen> {
  final _rationale = TextEditingController();
  final _quote = TextEditingController();
  final _volume = TextEditingController();
  final _page = TextEditingController();
  String? _source;
  String? _narrator;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(hadithViewProvider(widget.hadithId)).value;
    final linked = [
      for (final n in view?.graph.nodes.values ?? const <Never>[])
        if (n.isLinked) n,
    ]..sort((a, b) => b.routes.length - a.routes.length);
    return _EditorPage(
      title: l10n.isnadAddMadar,
      fields: (c, _) => [
        DropdownButtonFormField<String>(
          initialValue: _narrator,
          decoration: InputDecoration(labelText: l10n.isnadChooseNarrator),
          items: [
            for (final n in linked)
              DropdownMenuItem(
                value: n.key,
                child: Text('${view!.nameOf(n.key)} (${n.routes.length})'),
              ),
          ],
          onChanged: (v) => setState(() => _narrator = v),
          validator: (v) => v == null ? l10n.isnadRequired : null,
        ),
        _field(c, _rationale, l10n.isnadRationale, required: true, lines: 3),
        _field(c, _quote, l10n.isnadCriticQuote, lines: 2),
        _CitationFields(
          sourceId: _source,
          onSource: (v) => setState(() => _source = v),
          volume: _volume,
          page: _page,
        ),
      ],
      save: (r) => r.addMadar(
        hadithId: widget.hadithId,
        narratorId: _narrator!,
        rationale: _rationale.text,
        criticQuote: _t(_quote),
        citation: Citation(_source!, volume: _t(_volume), page: _t(_page)),
      ),
    );
  }
}

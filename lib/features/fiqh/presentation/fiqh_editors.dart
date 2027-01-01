part of '../../isnad/presentation/isnad_editors.dart';

FiqhRepository _fiqh(IsnadRepository r) =>
    r is FiqhRepository ? r : FiqhRepository(r.db, r.ownerId, clock: r.now);

// ------------------------------------------------------------------ المسألة
/// مسألة جديدة، أو تعديل مسودة ([issueId]). المعتمد لا يُعدَّل هنا.
class FiqhIssueEditorScreen extends ConsumerStatefulWidget {
  const FiqhIssueEditorScreen({super.key, this.issueId});

  final String? issueId;

  @override
  ConsumerState<FiqhIssueEditorScreen> createState() => _FiqhIssueEditorState();
}

class _FiqhIssueEditorState extends ConsumerState<FiqhIssueEditorScreen> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _topic = TextEditingController();
  final _classification = TextEditingController();
  final _keywords = TextEditingController();
  String _chapter = fiqhChapterKeys.first;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (widget.issueId == null) {
      _loaded = true;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    final repo = await ref.read(fiqhRepositoryProvider.future);
    final i = await repo.issue(widget.issueId!);
    if (!mounted || i == null) return;
    setState(() {
      _title.text = i.title;
      _description.text = i.description ?? '';
      _topic.text = i.topic ?? '';
      _classification.text = i.classification ?? '';
      _keywords.text = i.keywords ?? '';
      _chapter = i.chapter;
      _loaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!_loaded) {
      return const AtharPage(body: Center(child: CircularProgressIndicator()));
    }
    final chapters = {...fiqhChapterKeys, _chapter};
    return _EditorPage(
      title: widget.issueId == null ? l10n.fiqhNewIssue : l10n.fiqhEditIssue,
      fields: (c, refresh) => [
        _field(
          c,
          _title,
          l10n.fiqhIssueTitle,
          required: true,
          key: const Key('fiqh-issue-title'),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: AtharSpacing.sm),
          child: DropdownButtonFormField<String>(
            key: const Key('fiqh-issue-chapter'),
            isExpanded: true,
            initialValue: _chapter,
            decoration: InputDecoration(labelText: l10n.fiqhChapter),
            items: [
              for (final k in chapters)
                DropdownMenuItem(
                  value: k,
                  child: Text(fiqhChapterLabel(l10n, k)),
                ),
            ],
            onChanged: (v) => _chapter = v ?? _chapter,
          ),
        ),
        _field(c, _description, l10n.fiqhDescription, lines: 3),
        _field(c, _topic, l10n.fiqhTopic),
        _field(c, _classification, l10n.fiqhClassification),
        _field(c, _keywords, l10n.fiqhKeywords),
      ],
      save: (r) async {
        final f = _fiqh(r);
        if (widget.issueId == null) {
          await f.addIssue(
            title: _title.text,
            chapter: _chapter,
            description: _t(_description),
            topic: _t(_topic),
            classification: _t(_classification),
            keywords: _t(_keywords),
          );
        } else {
          await f.updateIssue(
            widget.issueId!,
            title: _title.text,
            chapter: _chapter,
            description: _t(_description),
            topic: _t(_topic),
            classification: _t(_classification),
            keywords: _t(_keywords),
          );
        }
      },
    );
  }
}

// -------------------------------------------------------------------- القول
const _otherSchool = '_other';

/// قول لمذهب أو لعالم: نصه المنقول إلزامي، ومصدره وموضعه إلزاميان.
class FiqhPositionEditorScreen extends StatefulWidget {
  const FiqhPositionEditorScreen({super.key, required this.issueId});

  final String issueId;

  @override
  State<FiqhPositionEditorScreen> createState() => _FiqhPositionEditorState();
}

class _FiqhPositionEditorState extends State<FiqhPositionEditorScreen> {
  String? _school = FiqhSchool.hanafi;
  final _otherKey = TextEditingController();
  final _scholar = TextEditingController();
  final _position = TextEditingController();
  final _quoted = TextEditingController();
  final _internal = TextEditingController();
  final _volume = TextEditingController();
  final _page = TextEditingController();
  String? _source;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _EditorPage(
      title: l10n.fiqhAddPosition,
      fields: (c, refresh) => [
        DropdownButtonFormField<String?>(
          key: const Key('fiqh-position-school'),
          isExpanded: true,
          initialValue: _school,
          decoration: InputDecoration(labelText: l10n.fiqhSchool),
          items: [
            for (final s in FiqhSchool.four)
              DropdownMenuItem(value: s, child: Text(fiqhSchoolLabel(l10n, s))),
            DropdownMenuItem(
              value: _otherSchool,
              child: Text(l10n.fiqhOtherSchool),
            ),
            DropdownMenuItem(child: Text(l10n.fiqhNoSchool)),
          ],
          onChanged: (v) => setState(() => _school = v),
        ),
        const SizedBox(height: AtharSpacing.sm),
        if (_school == _otherSchool)
          Padding(
            padding: const EdgeInsets.only(bottom: AtharSpacing.sm),
            child: TextFormField(
              key: const Key('fiqh-position-school-key'),
              controller: _otherKey,
              decoration: InputDecoration(labelText: l10n.fiqhOtherSchool),
              validator: (v) =>
                  FiqhSchool.valid(v?.trim() ?? '') ? null : l10n.isnadRequired,
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(bottom: AtharSpacing.sm),
          child: TextFormField(
            key: const Key('fiqh-position-scholar'),
            controller: _scholar,
            decoration: InputDecoration(labelText: l10n.fiqhScholar),
            validator: (v) => _school == null && (v?.trim() ?? '').isEmpty
                ? l10n.fiqhSpeakerRequired
                : null,
          ),
        ),
        _field(
          c,
          _position,
          l10n.fiqhPositionText,
          required: true,
          lines: 2,
          key: const Key('fiqh-position-text'),
        ),
        _field(
          c,
          _quoted,
          l10n.fiqhLayerQuoted,
          required: true,
          lines: 4,
          key: const Key('fiqh-position-quoted'),
        ),
        _field(c, _internal, l10n.fiqhInternalNote),
        _CitationFields(
          sourceId: _source,
          onSource: (v) => setState(() => _source = v),
          volume: _volume,
          page: _page,
        ),
      ],
      save: (r) => _fiqh(r).addPosition(
        issueId: widget.issueId,
        school: _school == _otherSchool ? _otherKey.text.trim() : _school,
        scholar: _t(_scholar),
        position: _position.text,
        quotedText: _quoted.text,
        internalNote: _t(_internal),
        citation: Citation(_source!, volume: _t(_volume), page: _t(_page)),
      ),
    );
  }
}

// -------------------------------------------------------------------- الدليل
/// دليل منقول: آية برقمها، أو حديث من شجرة الأسانيد، أو إجماع أو قياس أو
/// غيره، بمصدره، مع تخريجه ووجه استدلاله كما نقلهما المصدر.
class FiqhEvidenceEditorScreen extends ConsumerStatefulWidget {
  const FiqhEvidenceEditorScreen({
    super.key,
    required this.issueId,
    this.positionId,
  });

  final String issueId;
  final String? positionId;

  @override
  ConsumerState<FiqhEvidenceEditorScreen> createState() =>
      _FiqhEvidenceEditorState();
}

class _FiqhEvidenceEditorState extends ConsumerState<FiqhEvidenceEditorScreen> {
  String _kind = EvidenceKind.quran;
  final _ayah = TextEditingController();
  String? _hadith;
  final _text = TextEditingController();
  final _istidlal = TextEditingController();
  final _notes = TextEditingController();
  final _volume = TextEditingController();
  final _page = TextEditingController();
  final _tVolume = TextEditingController();
  final _tPage = TextEditingController();
  String? _source;
  String? _takhrij;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hadiths = ref.watch(fiqhHadithChoicesProvider).value ?? const [];
    return _EditorPage(
      title: l10n.fiqhAddEvidence,
      fields: (c, refresh) => [
        DropdownButtonFormField<String>(
          key: const Key('fiqh-evidence-kind'),
          isExpanded: true,
          initialValue: _kind,
          decoration: InputDecoration(labelText: l10n.fiqhEvidenceKind),
          items: [
            for (final k in EvidenceKind.all)
              DropdownMenuItem(
                value: k,
                child: Text(evidenceKindLabel(l10n, k)),
              ),
          ],
          onChanged: (v) => setState(() => _kind = v ?? _kind),
        ),
        const SizedBox(height: AtharSpacing.sm),
        if (_kind == EvidenceKind.quran)
          Padding(
            padding: const EdgeInsets.only(bottom: AtharSpacing.sm),
            child: TextFormField(
              key: const Key('fiqh-evidence-ayah'),
              controller: _ayah,
              decoration: InputDecoration(
                labelText: l10n.fiqhAyahKey,
                hintText: '2:255',
              ),
              validator: (v) =>
                  isValidAyahKey(v?.trim() ?? '') ? null : l10n.fiqhAyahInvalid,
            ),
          ),
        if (_kind == EvidenceKind.hadith)
          Padding(
            padding: const EdgeInsets.only(bottom: AtharSpacing.sm),
            child: DropdownButtonFormField<String>(
              key: const Key('fiqh-evidence-hadith'),
              initialValue: _hadith,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.fiqhHadith,
                helperText: hadiths.isEmpty ? l10n.fiqhNoHadiths : null,
              ),
              items: [
                for (final h in hadiths)
                  DropdownMenuItem(
                    value: h.id,
                    child: Text(h.title, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => setState(() => _hadith = v),
              validator: (v) => v == null ? l10n.isnadRequired : null,
            ),
          ),
        _field(
          c,
          _text,
          l10n.fiqhEvidenceText,
          required: true,
          lines: 3,
          key: const Key('fiqh-evidence-text'),
        ),
        _field(c, _istidlal, l10n.fiqhLayerIstidlal, lines: 2),
        _CitationFields(
          sourceId: _source,
          onSource: (v) => setState(() => _source = v),
          volume: _volume,
          page: _page,
        ),
        IsnadSubheader(l10n.fiqhTakhrij),
        _CitationFields(
          sourceId: _takhrij,
          onSource: (v) => setState(() => _takhrij = v),
          volume: _tVolume,
          page: _tPage,
          required: false,
        ),
        _field(c, _notes, l10n.fiqhNotes, lines: 2),
      ],
      save: (r) => _fiqh(r).addEvidence(
        issueId: widget.issueId,
        positionId: widget.positionId,
        kind: _kind,
        ayahKey: _kind == EvidenceKind.quran ? _ayah.text.trim() : null,
        hadithId: _kind == EvidenceKind.hadith ? _hadith : null,
        text: _text.text,
        istidlal: _t(_istidlal),
        notes: _t(_notes),
        citation: Citation(_source!, volume: _t(_volume), page: _t(_page)),
        takhrij: _takhrij == null
            ? null
            : Citation(_takhrij!, volume: _t(_tVolume), page: _t(_tPage)),
      ),
    );
  }
}

// ------------------------------------------------------- التحليل والترجيح
/// تحرير بشري موسوم. الترجيح لا يظهر إلا بعد اعتماده على الخادم.
class FiqhNoteEditorScreen extends StatefulWidget {
  const FiqhNoteEditorScreen({super.key, required this.issueId});

  final String issueId;

  @override
  State<FiqhNoteEditorScreen> createState() => _FiqhNoteEditorState();
}

class _FiqhNoteEditorState extends State<FiqhNoteEditorScreen> {
  String _kind = EditorialKind.analysis;
  final _body = TextEditingController();
  final _volume = TextEditingController();
  final _page = TextEditingController();
  String? _source;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _EditorPage(
      title: l10n.fiqhAddNote,
      fields: (c, refresh) => [
        Text(l10n.fiqhEditorialLabel),
        const SizedBox(height: AtharSpacing.sm),
        DropdownButtonFormField<String>(
          key: const Key('fiqh-note-kind'),
          isExpanded: true,
          initialValue: _kind,
          decoration: InputDecoration(labelText: l10n.fiqhNoteKind),
          items: [
            DropdownMenuItem(
              value: EditorialKind.analysis,
              child: Text(l10n.fiqhLayerAnalysis),
            ),
            DropdownMenuItem(
              value: EditorialKind.tarjih,
              child: Text(l10n.fiqhLayerTarjih),
            ),
          ],
          onChanged: (v) => setState(() => _kind = v ?? _kind),
        ),
        if (_kind == EditorialKind.tarjih)
          Padding(
            padding: const EdgeInsets.only(top: AtharSpacing.sm),
            child: Text(l10n.fiqhTarjihHidden),
          ),
        const SizedBox(height: AtharSpacing.sm),
        _field(
          c,
          _body,
          l10n.fiqhNoteBody,
          required: true,
          lines: 4,
          key: const Key('fiqh-note-body'),
        ),
        _CitationFields(
          sourceId: _source,
          onSource: (v) => setState(() => _source = v),
          volume: _volume,
          page: _page,
          required: false,
        ),
      ],
      save: (r) => _fiqh(r).addEditorialNote(
        issueId: widget.issueId,
        kind: _kind,
        body: _body.text,
        citation: _source == null
            ? null
            : Citation(_source!, volume: _t(_volume), page: _t(_page)),
      ),
    );
  }
}

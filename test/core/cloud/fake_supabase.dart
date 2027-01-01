import 'dart:convert';
import 'dart:io';

import 'package:athar/core/data/user_data.dart';

/// خادم HTTP محلي في الاختبار يحاكي ما يستعمله التطبيق من Supabase فقط:
/// GoTrue (signup، token بكلمة المرور والتجديد، logout) وPostgREST (upsert،
/// select بمؤشر server_updated_at، ودالة scholarly_withdrawn).
///
/// يحاكي RLS كما في المخطط: كل مستخدم يكتب صفوفه وحده، ويقرأ صفوفه والمحتوى
/// العلمي المعتمد. [stop] يغلق المنفذ فيرى العميل «لا اتصال» فعلًا.
class FakeSupabase {
  HttpServer? _server;
  int? _port;
  String get url => 'http://127.0.0.1:$_port';

  final users = <String, ({String id, String password})>{};
  final tables = <String, Map<String, Map<String, dynamic>>>{};
  final everApproved = <String>{};

  /// أدوار المراجعة لكل مستخدم (`user_roles`)، كما يمنحها الخادم.
  final roles = <String, Set<String>>{};

  /// جداول يرفضها «حارس» الخادم (لاختبار SyncRejected).
  final rejectTables = <String>{};
  bool confirmEmail = false;

  /// يرد كل طلب PostgREST بخطأ خادم 500 (لاختبار حالة الإخفاق المؤقت).
  bool failAll = false;
  int requests = 0;
  int _clock = 0;
  int _token = 0;

  Future<void> start() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, _port ?? 0);
    _port = _server!.port;
    _server!.listen(_handle);
  }

  Future<void> stop() async {
    await _server?.close(force: true);
    _server = null;
  }

  String _stamp() =>
      DateTime.utc(2030).add(Duration(seconds: ++_clock)).toIso8601String();

  Map<String, dynamic> _session(String uid, String email) {
    final t = 'tok-$uid-${++_token}';
    return {
      'access_token': t,
      'token_type': 'bearer',
      'expires_in': 3600,
      'expires_at': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600,
      'refresh_token': 'ref-$uid',
      'user': {
        'id': uid,
        'aud': 'authenticated',
        'email': email,
        'app_metadata': <String, dynamic>{},
        'user_metadata': <String, dynamic>{},
        'created_at': '2030-01-01T00:00:00Z',
      },
    };
  }

  /// يضع صفًا كما لو كتبه مستخدم آخر واعتُمد على الخادم.
  void seed(String table, Map<String, dynamic> row, {bool approved = false}) {
    tables.putIfAbsent(table, () => {})[row['id'] as String] = {
      ...row,
      'server_updated_at': _stamp(),
    };
    if (approved) everApproved.add(row['id'] as String);
  }

  void setStatus(String table, String id, String status) {
    final r = tables[table]![id]!;
    r['status'] = status;
    r['server_updated_at'] = _stamp();
    if (status == 'approved') everApproved.add(id);
  }

  Future<void> _handle(HttpRequest req) async {
    requests++;
    final body = await utf8.decoder.bind(req).join();
    final path = req.uri.path;
    final q = req.uri.queryParameters;
    final auth = req.headers.value('authorization') ?? '';
    final uid = auth.startsWith('Bearer tok-')
        ? auth.substring('Bearer tok-'.length, 'Bearer tok-'.length + 36)
        : null;
    Object? out;
    var status = 200;
    try {
      if (path == '/auth/v1/signup') {
        final b = jsonDecode(body) as Map<String, dynamic>;
        final email = b['email'] as String;
        if (users.containsKey(email)) {
          status = 422;
          out = {
            'code': 422,
            'error_code': 'user_already_exists',
            'msg': 'User already registered',
          };
        } else {
          final id = _uuid(users.length + 1);
          users[email] = (id: id, password: b['password'] as String);
          final s = _session(id, email);
          out = confirmEmail ? s['user'] : s;
        }
      } else if (path == '/auth/v1/token' && q['grant_type'] == 'password') {
        final b = jsonDecode(body) as Map<String, dynamic>;
        final u = users[b['email']];
        if (u == null || u.password != b['password'] || confirmEmail) {
          status = 400;
          out = {
            'error': 'invalid_grant',
            'error_description': 'Invalid login credentials',
          };
        } else {
          out = _session(u.id, b['email'] as String);
        }
      } else if (path == '/auth/v1/token' &&
          q['grant_type'] == 'refresh_token') {
        final b = jsonDecode(body) as Map<String, dynamic>;
        final id = (b['refresh_token'] as String).substring(4);
        final email = users.entries.firstWhere((e) => e.value.id == id).key;
        out = _session(id, email);
      } else if (path == '/auth/v1/logout') {
        status = 204;
      } else if (path == '/rest/v1/rpc/scholarly_withdrawn') {
        if (uid == null) {
          status = 401;
          out = {'code': '42501', 'message': 'permission denied'};
        } else {
          final since = (jsonDecode(body) as Map)['since'] as String;
          out = [
            for (final e in SyncEntity.scholarly.where(
              (e) => e != SyncEntity.scholarlyRevisions,
            ))
              for (final r in (tables[e] ?? {}).values)
                if (everApproved.contains(r['id']) &&
                    (r['status'] != 'approved' || r['deleted_at'] != null) &&
                    (r['server_updated_at'] as String).compareTo(since) >= 0)
                  {
                    'entity': e,
                    'id': r['id'],
                    'owner_id': r['owner_id'],
                    'status': r['status'],
                    'deleted': r['deleted_at'] != null,
                    'server_updated_at': r['server_updated_at'],
                  },
          ];
        }
      } else if (failAll && path.startsWith('/rest/v1/')) {
        status = 500;
        out = {'message': 'server unavailable'};
      } else if (path == '/rest/v1/user_roles') {
        // RLS: يقرأ المستخدم أدواره وحده.
        out = uid == null
            ? const []
            : [
                for (final r in roles[uid] ?? const <String>{})
                  {'user_id': uid, 'role': r},
              ];
      } else if (path.startsWith('/rest/v1/')) {
        final table = path.substring('/rest/v1/'.length);
        final rows = tables.putIfAbsent(table, () => {});
        if (uid == null) {
          status = 401;
          out = {'code': '42501', 'message': 'permission denied'};
        } else if (req.method == 'PATCH') {
          final r = _decide(table, rows, uid, q, jsonDecode(body) as Map);
          status = r.status;
          out = r.out;
        } else if (req.method == 'POST') {
          final decoded = jsonDecode(body);
          final list = decoded is List ? decoded : [decoded];
          if (rejectTables.contains(table)) {
            status = 400;
            out = {'code': 'P0001', 'message': 'guard: rejected'};
          } else if (list.any(
            (r) =>
                (r as Map)['owner_id'] != uid ||
                (rows[r['id']] != null && rows[r['id']]!['owner_id'] != uid),
          )) {
            status = 403;
            out = {
              'code': '42501',
              'message': 'new row violates row-level security policy',
            };
          } else {
            for (final r in list.cast<Map<String, dynamic>>()) {
              rows[r['id'] as String] = {
                ...?rows[r['id']],
                ...r,
                'server_updated_at': _stamp(),
              };
            }
            status = 201;
          }
        } else {
          final gt = q['server_updated_at']?.replaceFirst('gt.', '');
          final limit = int.parse(q['limit'] ?? '1000');
          final offset = int.parse(q['offset'] ?? '0');
          final visible =
              rows.values
                  .where((r) => _visible(table, r, uid))
                  .where((r) => _matches(r, q))
                  .where(
                    (r) =>
                        gt == null ||
                        (r['server_updated_at'] as String).compareTo(
                              _norm(gt),
                            ) >
                            0,
                  )
                  .toList()
                ..sort(
                  (a, b) => (a['server_updated_at'] as String).compareTo(
                    b['server_updated_at'] as String,
                  ),
                );
          final order = q['order'];
          if (order != null) visible.sort(_orderBy(order));
          out = visible.skip(offset).take(limit).toList();
        }
      } else {
        status = 404;
        out = {'message': 'not found: $path'};
      }
    } on Object catch (e) {
      status = 500;
      out = {'message': '$e'};
    }
    req.response.statusCode = status;
    req.response.headers.contentType = ContentType.json;
    if (out != null) req.response.write(jsonEncode(out));
    await req.response.close();
  }

  bool _reviewer(String uid) => (roles[uid] ?? const {}).any(
    (r) => r == 'sharia_reviewer' || r == 'sharia_approver',
  );

  bool _approver(String uid) =>
      (roles[uid] ?? const {}).contains('sharia_approver');

  /// RLS القراءة كما في المخطط: صفوف المستخدم، والمعتمد، وما في المراجعة
  /// للمراجع والمعتمد، وسجل المراجعات لصاحبه وللمراجع والمعتمد.
  bool _visible(String table, Map<String, dynamic> r, String uid) {
    if (r['owner_id'] == uid) return true;
    if (table == SyncEntity.scholarlyRevisions) return _reviewer(uid);
    if (!SyncEntity.scholarly.contains(table)) return false;
    if (r['status'] == 'approved' && r['deleted_at'] == null) return true;
    return _reviewer(uid) &&
        const {'in_review', 'approved', 'rejected'}.contains(r['status']);
  }

  static const _notFilters = {
    'select',
    'order',
    'limit',
    'offset',
    'on_conflict',
    'columns',
    'server_updated_at',
  };

  /// مرشحات PostgREST التي يستعملها التطبيق: eq وneq وis.null.
  static bool _matches(Map<String, dynamic> r, Map<String, String> q) {
    for (final e in q.entries) {
      if (_notFilters.contains(e.key)) continue;
      final v = r[e.key];
      final f = e.value;
      final ok = f == 'is.null'
          ? v == null
          : f.startsWith('eq.')
          ? '$v' == f.substring(3)
          : f.startsWith('neq.')
          ? '$v' != f.substring(4)
          : throw UnsupportedError('filter ${e.key}=$f');
      if (!ok) return false;
    }
    return true;
  }

  static int Function(Map<String, dynamic>, Map<String, dynamic>) _orderBy(
    String order,
  ) {
    final keys = [
      for (final part in order.split(','))
        (col: part.split('.')[0], desc: part.split('.').contains('desc')),
    ];
    return (a, b) {
      for (final k in keys) {
        final c = '${a[k.col] ?? ''}'.compareTo('${b[k.col] ?? ''}');
        if (c != 0) return k.desc ? -c : c;
      }
      return 0;
    };
  }

  /// تعديل الحالة بـ PATCH كما يحكم فيه `guard_scholarly()`: القرار للمعتمد
  /// وحده، لغير ما كتبه، على ما في المراجعة، دون تغيير المحتوى، ويُسجَّل.
  /// RLS تخفي الصف عمن لا يملك التعديل، فيُعاد صفر صفوف دون خطأ.
  ({int status, Object? out}) _decide(
    String table,
    Map<String, Map<String, dynamic>> rows,
    String uid,
    Map<String, String> q,
    Map body,
  ) {
    if (body.keys.any((k) => k != 'status')) {
      return (
        status: 400,
        out: {
          'code': '42501',
          'message': 'a decision does not change the record',
        },
      );
    }
    final next = body['status'] as String;
    final hit = rows.values
        .where((r) => _matches(r, q))
        .where(
          (r) =>
              r['owner_id'] == uid ||
              (_approver(uid) &&
                  const {'in_review', 'approved'}.contains(r['status'])),
        );
    final done = <Map<String, dynamic>>[];
    for (final r in hit.toList()) {
      final decision = next == 'approved' || next == 'rejected';
      if (decision && (!_approver(uid) || r['owner_id'] == uid)) {
        return (
          status: 403,
          out: {
            'code': '42501',
            'message': 'an approver does not decide on their own record',
          },
        );
      }
      if (next == 'approved' && r['status'] != 'in_review') {
        return (
          status: 403,
          out: {
            'code': '42501',
            'message': 'only records in review are approved',
          },
        );
      }
      setStatus(table, r['id'] as String, next);
      if (decision) {
        seed(SyncEntity.scholarlyRevisions, {
          'id': 'rev-${++_revision}',
          'owner_id': uid,
          'created_at': _stamp(),
          'entity': table,
          'row_id': r['id'],
          'action': next == 'approved' ? 'approve' : 'reject',
          'source_id': r['source_id'],
        });
      }
      done.add({'id': r['id']});
    }
    return (status: 200, out: done);
  }

  int _revision = 0;

  // مقارنة نصية صحيحة لصيغة ISO واحدة بالثواني.
  static String _norm(String iso) =>
      DateTime.parse(iso).toUtc().toIso8601String();

  static String _uuid(int n) =>
      '00000000-0000-4000-8000-${n.toRadixString(16).padLeft(12, '0')}';
}

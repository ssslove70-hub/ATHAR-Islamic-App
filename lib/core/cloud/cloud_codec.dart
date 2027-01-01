import 'dart:convert';

import '../data/user_data.dart';

/// تحويل السجل بين صيغته المحلية (Drift `toJson`: مفاتيح camelCase، والوقت
/// بالملي ثانية) وأعمدة الخادم (snake_case، وtimestamptz، وjsonb).
///
/// - أعمدة الوقت: كل مفتاح ينتهي بـ`At`.
/// - أعمدة JSON: تُحفظ محليًا نصًا، وعلى الخادم jsonb.
/// - `server_updated_at` عمود خادم فقط (مؤشر السحب)، لا يُرسل ولا يُحفظ.
abstract final class CloudCodec {
  static const serverStamp = 'server_updated_at';

  static const _jsonColumns = {
    SyncEntity.userPlans: {'payload'},
    SyncEntity.isnads: {'chain'},
  };

  static Map<String, dynamic> toServer(
    String entity,
    Map<String, dynamic> local,
  ) {
    final json = _jsonColumns[entity] ?? const <String>{};
    return {
      for (final e in local.entries)
        if (e.key != serverStamp)
          _snake(e.key): switch (e.value) {
            final int ms when e.key.endsWith('At') =>
              DateTime.fromMillisecondsSinceEpoch(
                ms,
                isUtc: true,
              ).toIso8601String(),
            final String s when json.contains(e.key) => jsonDecode(s),
            final v => v,
          },
    };
  }

  static Map<String, dynamic> fromServer(
    String entity,
    Map<String, dynamic> server,
  ) {
    final json = _jsonColumns[entity] ?? const <String>{};
    final out = <String, dynamic>{};
    for (final e in server.entries) {
      if (e.key == serverStamp) continue;
      final k = _camel(e.key);
      out[k] = switch (e.value) {
        final String s when k.endsWith('At') => DateTime.parse(
          s,
        ).toUtc().millisecondsSinceEpoch,
        final Object v when json.contains(k) => jsonEncode(v),
        final v => v,
      };
    }
    return out;
  }

  static String _snake(String k) =>
      k.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}');

  static String _camel(String k) =>
      k.replaceAllMapped(RegExp('_([a-z])'), (m) => m[1]!.toUpperCase());
}

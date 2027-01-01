import 'package:flutter/foundation.dart';

/// ما يُقارن عند التعارض: رقم الإصدار ثم وقت التعديل.
@immutable
class SyncStamp {
  const SyncStamp({required this.version, required this.updatedAt});

  final int version;
  final DateTime updatedAt;
}

enum SyncWinner { local, remote }

/// آخر كاتب يفوز (docs/ARCHITECTURE.md §8)، بترتيب ثابت لا يعتمد على
/// ترتيب الوصول:
/// 1. الإصدار الأعلى.
/// 2. عند التساوي، وقت التعديل الأحدث.
/// 3. عند التساوي التام، نسخة الخادم، كي تتفق كل الأجهزة على النتيجة.
SyncWinner resolveConflict({
  required SyncStamp local,
  required SyncStamp remote,
}) {
  if (local.version != remote.version) {
    return local.version > remote.version
        ? SyncWinner.local
        : SyncWinner.remote;
  }
  final c = local.updatedAt.compareTo(remote.updatedAt);
  if (c != 0) return c > 0 ? SyncWinner.local : SyncWinner.remote;
  return SyncWinner.remote;
}

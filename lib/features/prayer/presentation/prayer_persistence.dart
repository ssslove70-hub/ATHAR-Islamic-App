import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/prayer_settings_codec.dart';
import '../data/prayer_settings_store.dart';
import '../domain/prayer_settings.dart';

/// مخزن إعدادات الصلاة. null يعني لا حفظ (في الذاكرة فقط): هذا الافتراضي
/// في الاختبارات، و`main.dart` يستبدله بمخزن على قاعدة الجهاز.
final prayerSettingsStoreProvider = Provider<PrayerSettingsStore?>(
  (ref) => null,
);

/// نتيجة قراءة الإعدادات المحفوظة عند التشغيل.
@immutable
class PrayerStartupLoad {
  const PrayerStartupLoad({
    this.settings = const PrayerSettings(),
    this.issues = const {},
    this.readFailed = false,
  });

  final PrayerSettings settings;
  final Set<PrayerRestoreIssue> issues;

  /// تعذّرت القراءة كلها (خطأ في القاعدة أو انتهاء المهلة).
  final bool readFailed;
}

/// ما قُرئ عند التشغيل. `main.dart` يستبدله بالنتيجة الفعلية.
final initialPrayerLoadProvider = Provider<PrayerStartupLoad>(
  (ref) => const PrayerStartupLoad(),
);

/// يقرأ الإعدادات المحفوظة دون أن يعطّل التشغيل: عند الخطأ أو تجاوز
/// [timeout] يُرجع إعدادات فارغة مع `readFailed`، ولا يُكتب شيء فوق البيانات.
Future<PrayerStartupLoad> loadPrayerSettingsSafely(
  PrayerSettingsStore store, {
  Duration timeout = const Duration(seconds: 3),
}) async {
  try {
    final decoded = await store.load().timeout(timeout);
    return PrayerStartupLoad(
      settings: decoded.settings,
      issues: decoded.issues,
    );
  } catch (error, stack) {
    debugPrint('Prayer settings could not be read: $error\n$stack');
    return const PrayerStartupLoad(readFailed: true);
  }
}

enum PrayerSaveStatus {
  /// لا مخزن: الإعدادات في الذاكرة فقط.
  memoryOnly,

  /// تعذّرت قراءة المحفوظ عند التشغيل، ولم يُكتب شيء بعد: المعروض ليس
  /// ما في القاعدة. أول حفظ ناجح يجعلها [saved].
  notLoaded,
  saved,
  saving,

  /// فشلت آخر كتابة: الحالة في الذاكرة أحدث من المحفوظ.
  failed,
}

@immutable
class PrayerPersistenceState {
  const PrayerPersistenceState({
    required this.status,
    this.issues = const {},
    this.readFailed = false,
  });

  final PrayerSaveStatus status;

  /// ما أُسقط عند الاستعادة، يُعرض حتى يغلقه المستخدم.
  final Set<PrayerRestoreIssue> issues;
  final bool readFailed;

  PrayerPersistenceState copyWith({
    PrayerSaveStatus? status,
    Set<PrayerRestoreIssue>? issues,
    bool? readFailed,
  }) => PrayerPersistenceState(
    status: status ?? this.status,
    issues: issues ?? this.issues,
    readFailed: readFailed ?? this.readFailed,
  );
}

final prayerPersistenceProvider =
    NotifierProvider<PrayerPersistence, PrayerPersistenceState>(
      PrayerPersistence.new,
    );

/// يحفظ إعدادات الصلاة بعد كل تغيير. الكتابات متسلسلة، وإذا تغيّرت
/// الإعدادات أثناء كتابة تُكتب الأخيرة فقط بعدها.
class PrayerPersistence extends Notifier<PrayerPersistenceState> {
  PrayerSettings? _pending;
  PrayerSettings? _lastRequested;
  Future<void>? _writing;

  @override
  PrayerPersistenceState build() {
    final store = ref.watch(prayerSettingsStoreProvider);
    final load = ref.read(initialPrayerLoadProvider);
    return PrayerPersistenceState(
      status: store == null
          ? PrayerSaveStatus.memoryOnly
          : load.readFailed
          ? PrayerSaveStatus.notLoaded
          : PrayerSaveStatus.saved,
      issues: load.issues,
      readFailed: load.readFailed,
    );
  }

  /// يطلب حفظ [settings]. يكتمل الـ Future حين تُكتب آخر حالة مطلوبة.
  Future<void> save(PrayerSettings settings) {
    final store = ref.read(prayerSettingsStoreProvider);
    if (store == null) return Future.value();
    _pending = settings;
    _lastRequested = settings;
    state = state.copyWith(status: PrayerSaveStatus.saving);
    return _writing ??= _drain(store);
  }

  /// يعيد محاولة حفظ آخر حالة طُلب حفظها.
  Future<void> retry() {
    final last = _lastRequested;
    return last == null ? Future.value() : save(last);
  }

  /// يكتمل حين تنتهي كل الكتابات المعلّقة (للاختبارات ودورة حياة التطبيق).
  Future<void> flush() => _writing ?? Future.value();

  void dismissIssues() =>
      state = state.copyWith(issues: const {}, readFailed: false);

  Future<void> _drain(PrayerSettingsStore store) async {
    try {
      while (_pending != null) {
        final next = _pending!;
        _pending = null;
        try {
          await store.save(next);
          if (_pending == null && ref.mounted) {
            state = state.copyWith(status: PrayerSaveStatus.saved);
          }
        } catch (error, stack) {
          debugPrint('Prayer settings could not be saved: $error\n$stack');
          if (_pending == null && ref.mounted) {
            state = state.copyWith(status: PrayerSaveStatus.failed);
          }
        }
      }
    } finally {
      _writing = null;
    }
  }
}

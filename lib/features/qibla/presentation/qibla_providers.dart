import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../prayer/domain/prayer_location.dart';
import '../../settings/presentation/settings_controller.dart';
import '../domain/qibla_calculator.dart';

/// حالة شاشة القبلة. الموقع هو موقع الصلاة اليدوي نفسه، فلا موقع خاص بالقبلة.
sealed class QiblaView {
  const QiblaView();
}

/// لا موقع: لا زاوية ولا خط.
final class QiblaNoLocation extends QiblaView {
  const QiblaNoLocation();
}

sealed class QiblaWithLocation extends QiblaView {
  const QiblaWithLocation(this.location, this.geometry);

  final PrayerLocation location;
  final QiblaGeometry geometry;
}

/// أقل من كيلومتر من الكعبة: الاتجاه المحسوب لا يفيد.
final class QiblaAtKaaba extends QiblaWithLocation {
  const QiblaAtKaaba(super.location, super.geometry);
}

/// عند النقطة المقابلة للكعبة: لا اتجاه واحد.
final class QiblaNearAntipode extends QiblaWithLocation {
  const QiblaNearAntipode(super.location, super.geometry);
}

final class QiblaReady extends QiblaWithLocation {
  const QiblaReady(super.location, super.geometry);

  bool get isDirectionSensitive => geometry.isDirectionSensitive;
}

QiblaView qiblaViewFor(PrayerLocation? location) {
  if (location == null) return const QiblaNoLocation();
  final g = QiblaGeometry.of(location.latitude, location.longitude);
  if (g.isAtKaaba) return QiblaAtKaaba(location, g);
  if (g.isNearAntipode) return QiblaNearAntipode(location, g);
  return QiblaReady(location, g);
}

final qiblaViewProvider = Provider<QiblaView>(
  (ref) => qiblaViewFor(
    ref.watch(settingsProvider.select((s) => s.prayer.location)),
  ),
);

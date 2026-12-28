import 'dart:math';

final _random = Random.secure();

/// UUID الإصدار 4 (RFC 9562) من مولّد آمن، دون حزمة إضافية.
String newUuidV4() {
  final b = List<int>.generate(16, (_) => _random.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40; // الإصدار 4
  b[8] = (b[8] & 0x3f) | 0x80; // المتغير RFC
  final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
      '${h.substring(16, 20)}-${h.substring(20)}';
}

final _uuidPattern = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

bool isUuidV4(String s) => _uuidPattern.hasMatch(s);

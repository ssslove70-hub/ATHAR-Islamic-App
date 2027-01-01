import 'package:athar/features/review/data/review_gateway.dart';
import 'package:flutter_test/flutter_test.dart';

/// مصدر في الذاكرة مرتب كما يرتبه الخادم (updated_at ثم id)، يسجل الطلبات.
class _Source {
  _Source(int n)
    : rows =
          [
            for (var i = 0; i < n; i++)
              (
                updatedAt: DateTime.utc(
                  2027,
                  1,
                  1,
                ).add(Duration(minutes: i ~/ 3)),
                id: 'r${i.toString().padLeft(4, '0')}',
              ),
          ]..sort((a, b) {
            final c = a.updatedAt.compareTo(b.updatedAt);
            return c != 0 ? c : a.id.compareTo(b.id);
          });

  final List<({DateTime updatedAt, String id})> rows;
  final calls = <(int, int)>[];
  int? failAt;

  Future<List<String>> page(int from, int to) async {
    calls.add((from, to));
    if (failAt == from) throw StateError('server error at $from');
    if (from >= rows.length) return const [];
    final end = to + 1 > rows.length ? rows.length : to + 1;
    return [for (final r in rows.sublist(from, end)) r.id];
  }
}

void main() {
  test(
    '250 records over three pages: complete, in order, no repeats',
    () async {
      final s = _Source(250);
      final got = await fetchAllPages(s.page);
      expect(s.calls, [(0, 99), (100, 199), (200, 299)]);
      expect(got, hasLength(250));
      expect(got.toSet(), hasLength(250));
      expect(got, [for (final r in s.rows) r.id]);
    },
  );

  test('an exact multiple ends on an empty page', () async {
    final s = _Source(200);
    final got = await fetchAllPages(s.page);
    expect(s.calls, [(0, 99), (100, 199), (200, 299)]);
    expect(got, hasLength(200));
  });

  test('no records: one request', () async {
    final s = _Source(0);
    expect(await fetchAllPages(s.page), isEmpty);
    expect(s.calls, [(0, 99)]);
  });

  test('a short last page stops the loop', () async {
    final s = _Source(101);
    final got = await fetchAllPages(s.page);
    expect(s.calls, [(0, 99), (100, 199)]);
    expect(got.last, s.rows.last.id);
  });

  test(
    'an error on a later page is rethrown, with no partial result',
    () async {
      final s = _Source(250)..failAt = 100;
      await expectLater(fetchAllPages(s.page), throwsStateError);
      expect(s.calls, [(0, 99), (100, 199)]);
    },
  );
}

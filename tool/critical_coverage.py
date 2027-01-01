#!/usr/bin/env python3
"""Line coverage of ATHAR's critical code, from `flutter test --coverage`.

    flutter test --coverage
    python3 tool/critical_coverage.py [--min 80] [--files]

Critical modules are fixed here, not chosen per run. Only generated code is
left out (*.g.dart, l10n/generated); nothing is excluded to flatter a number.
Exits 1 when --min is given and the critical total is below it.
"""
import argparse
import sys
from collections import defaultdict

CRITICAL = {
    'sync': ['lib/core/sync/'],
    'cloud': ['lib/core/cloud/'],
    'auth': ['lib/core/auth/'],
    'user data': ['lib/core/data/'],
    'database': ['lib/core/database/'],
    'isnad data': ['lib/features/isnad/data/', 'lib/features/isnad/domain/'],
    'fiqh data': ['lib/features/fiqh/data/'],
    'library engine': ['lib/features/library/domain/', 'lib/features/library/connectors/'],
    'review': ['lib/features/review/data/', 'lib/features/review/presentation/review_providers.dart'],
    'quran text': ['lib/features/quran/data/'],
}
GENERATED = ('.g.dart', '.freezed.dart')


def read(path):
    files, cur = {}, None
    for line in open(path, encoding='utf-8'):
        line = line.strip()
        if line.startswith('SF:'):
            cur = line[3:]
            files[cur] = {}
        elif line.startswith('DA:') and cur:
            n, hits = line[3:].split(',')[:2]
            files[cur][int(n)] = files[cur].get(int(n), 0) + int(hits)
    return {f: (len(d), sum(1 for h in d.values() if h)) for f, d in files.items()
            if not f.endswith(GENERATED) and '/l10n/generated/' not in f}


def pct(found, hit):
    return 100.0 * hit / found if found else 100.0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--lcov', default='coverage/lcov.info')
    ap.add_argument('--min', type=float)
    ap.add_argument('--files', action='store_true', help='list critical files under 80%%')
    a = ap.parse_args()
    files = read(a.lcov)
    mods, low = defaultdict(lambda: [0, 0]), []
    for f, (found, hit) in files.items():
        for mod, prefixes in CRITICAL.items():
            if any(f.startswith(p) for p in prefixes):
                mods[mod][0] += found
                mods[mod][1] += hit
                if pct(found, hit) < 80:
                    low.append((pct(found, hit), found - hit, f))
                break
    cf = sum(v[0] for v in mods.values())
    ch = sum(v[1] for v in mods.values())
    af = sum(v[0] for v in files.values())
    ah = sum(v[1] for v in files.values())
    for mod in CRITICAL:
        found, hit = mods.get(mod, (0, 0))
        print(f'{mod:16} {pct(found, hit):6.1f}%  ({hit}/{found})')
    print(f'{"CRITICAL":16} {pct(cf, ch):6.1f}%  ({ch}/{cf})')
    print(f'{"ALL (non-gen)":16} {pct(af, ah):6.1f}%  ({ah}/{af})')
    if a.files:
        for p, miss, f in sorted(low):
            print(f'  {p:5.1f}%  -{miss:4}  {f}')
    if a.min is not None and pct(cf, ch) < a.min:
        sys.exit(1)


if __name__ == '__main__':
    main()

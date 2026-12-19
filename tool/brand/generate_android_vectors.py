#!/usr/bin/env python3
"""يولّد موارد Android المتجهة لأيقونة أثر وشاشته الافتتاحية.

يقرأ ثوابت الشكل من lib/core/widgets/athar_logo.dart (AtharLogoGeometry)
والألوان من lib/core/theme/app_colors.dart، فيبقى الشعار مصدرًا واحدًا.
التشغيل من جذر المشروع:  python3 tool/brand/generate_android_vectors.py
"""
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parents[2]
RES = ROOT / 'android/app/src/main/res'

logo_src = (ROOT / 'lib/core/widgets/athar_logo.dart').read_text()
geo_block = logo_src.split('abstract final class AtharLogoGeometry {')[1].split('}')[0]
G = {k: float(v) for k, v in re.findall(r'(\w+)\s*=\s*([0-9.]+)', geo_block)}

colors_src = (ROOT / 'lib/core/theme/app_colors.dart').read_text()
C = {k: '#' + v[2:] for k, v in re.findall(r'static const (\w+) = Color\(0x([0-9A-Fa-f]{8})\)', colors_src)}


def f(x):
    return f'{x:.2f}'.rstrip('0').rstrip('.')


def mark_paths(size, ox, oy, gold, ivory):
    """مسارات المحراب والنقاط لمربع شعار ضلعه size يبدأ عند (ox, oy)."""
    s = size
    X = lambda v: f(ox + v * s)
    Y = lambda v: f(oy + v * s)
    l, r = G['archLeft'], G['archRight']
    t, b, sh, d = G['archTop'], G['archBottom'], G['archShoulder'], G['archControlDrop']
    arch = (f'M{X(l)},{Y(b)} L{X(l)},{Y(sh)} Q{X(l)},{Y(t + d)} {X(0.5)},{Y(t)} '
            f'Q{X(r)},{Y(t + d)} {X(r)},{Y(sh)} L{X(r)},{Y(b)}')
    out = [
        f'    <path\n        android:pathData="{arch}"\n'
        f'        android:strokeColor="{gold}"\n'
        f'        android:strokeWidth="{f(G["strokeWidth"] * s)}"\n'
        f'        android:strokeLineCap="round"\n        android:strokeLineJoin="round" />'
    ]
    for i in range(3):
        cx = ox + G['dotX'] * s
        cy = oy + (G['dotBaseY'] - i * G['dotStepY']) * s
        rad = (G['dotBaseRadius'] - i * G['dotRadiusStep']) * s
        d_ = (f'M{f(cx - rad)},{f(cy)} a{f(rad)},{f(rad)} 0 1,0 {f(2 * rad)},0 '
              f'a{f(rad)},{f(rad)} 0 1,0 {f(-2 * rad)},0 Z')
        out.append(f'    <path\n        android:pathData="{d_}"\n        android:fillColor="{ivory}" />')
    return '\n'.join(out)


def gradient(x0, y0, x1, y1):
    return f'''        <aapt:attr name="android:fillColor">
            <gradient
                android:type="linear"
                android:startX="{f(x0)}" android:startY="{f(y0)}"
                android:endX="{f(x1)}" android:endY="{f(y1)}">
                <item android:offset="0" android:color="{C['emerald']}" />
                <item android:offset="0.5" android:color="{C['emeraldDeep']}" />
                <item android:offset="1" android:color="{C['navy']}" />
            </gradient>
        </aapt:attr>'''


HEADER = '<?xml version="1.0" encoding="utf-8"?>\n<!-- مولَّد بـ tool/brand/generate_android_vectors.py — لا يُعدَّل يدويًا. -->\n'


def vector(size_dp, viewport, body, aapt=False):
    ns = ' xmlns:aapt="http://schemas.android.com/aapt"' if aapt else ''
    return (HEADER + f'<vector xmlns:android="http://schemas.android.com/apk/res/android"{ns}\n'
            f'    android:width="{size_dp}dp" android:height="{size_dp}dp"\n'
            f'    android:viewportWidth="{viewport}" android:viewportHeight="{viewport}">\n{body}\n</vector>\n')


# طبقة الواجهة في الأيقونة التكيفية: لوحة 108، والمنطقة الآمنة دائرة قطرها 66.
# مربع الشعار 76 بحيث يقع مركز العلامة (0.5، 0.47) في مركز اللوحة.
S = 76.0
ox, oy = 54 - 0.5 * S, 54 - 0.47 * S
files = {
    'drawable/ic_launcher_foreground.xml': vector(108, 108, mark_paths(S, ox, oy, C['matteGold'], C['ivory'])),
    'drawable/ic_launcher_monochrome.xml': vector(108, 108, mark_paths(S, ox, oy, '#FFFFFFFF', '#FFFFFFFF')),
    'drawable/ic_launcher_background.xml': vector(
        108, 108,
        '    <path android:pathData="M0,0h108v108h-108z">\n' + gradient(0, 0, 108, 108) + '\n    </path>',
        aapt=True),
}

# شعار الشاشة الافتتاحية قبل Android 12: الشعار كاملًا بمربعه المدوّر.
V = 100.0
rr = G['cornerRadius'] * V
square = (f'M{f(rr)},0 H{f(V - rr)} A{f(rr)},{f(rr)} 0 0,1 {f(V)},{f(rr)} V{f(V - rr)} '
          f'A{f(rr)},{f(rr)} 0 0,1 {f(V - rr)},{f(V)} H{f(rr)} A{f(rr)},{f(rr)} 0 0,1 0,{f(V - rr)} '
          f'V{f(rr)} A{f(rr)},{f(rr)} 0 0,1 {f(rr)},0 Z')
files['drawable/splash_logo.xml'] = vector(
    112, 100,
    f'    <path android:pathData="{square}">\n' + gradient(0, 0, V, V) + '\n    </path>\n'
    + mark_paths(V, 0, 0, C['matteGold'], C['ivory']),
    aapt=True)

ADAPTIVE = HEADER + '''<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_launcher_background" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
    <monochrome android:drawable="@drawable/ic_launcher_monochrome" />
</adaptive-icon>
'''
files['mipmap-anydpi-v26/ic_launcher.xml'] = ADAPTIVE
files['mipmap-anydpi-v26/ic_launcher_round.xml'] = ADAPTIVE

for rel, text in files.items():
    path = RES / rel
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding='utf-8')
    print('wrote', path.relative_to(ROOT))

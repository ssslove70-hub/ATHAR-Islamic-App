"""يولّد geographiclib-qibla.json: اتجاه القبلة والمسافة على إهليلج WGS84.

المرجع: GeographicLib (C. F. F. Karney, "Algorithms for geodesics",
J. Geodesy 87, 43-55, 2013)، حلّ عكسي للخط الجيوديسي.
azi1 هو الاتجاه الابتدائي عند المستخدم نحو الكعبة، من الشمال الحقيقي مع عقارب الساعة.

التشغيل (خارج المشروع، لا يدخل pubspec):
  pip install --target <folder> geographiclib==2.1
  PYTHONPATH=<folder> python3 -P test/fixtures/qibla/generate_geographiclib.py > test/fixtures/qibla/geographiclib-qibla.json

إحداثيات المدن مدخلات للاختبار فقط: المحرك والمرجع يحسبان من النقطة نفسها.
"""
import json
import sys

import geographiclib
from geographiclib.geodesic import Geodesic

KAABA = (21.4225241, 39.8261818)  # القيمة نفسها في adhan-js وفي المحرك

CITIES = [
    ("Jeddah", 21.5433, 39.1728),
    ("Madinah", 24.4672, 39.6112),
    ("Riyadh", 24.7136, 46.6753),
    ("Cairo", 30.0444, 31.2357),
    ("Istanbul", 41.0082, 28.9784),
    ("Moscow", 55.7558, 37.6173),
    ("Reykjavik", 64.1466, -21.9426),
    ("Lagos", 6.5244, 3.3792),
    ("Johannesburg", -26.2041, 28.0473),
    ("Delhi", 28.6139, 77.2090),
    ("Dhaka", 23.8103, 90.4125),
    ("Beijing", 39.9042, 116.4074),
    ("Jakarta", -6.2088, 106.8456),
    ("Kuala Lumpur", 3.1390, 101.6869),
    ("Perth", -31.9505, 115.8605),
    ("Toronto", 43.6532, -79.3832),
    ("Mexico City", 19.4326, -99.1332),
    ("Buenos Aires", -34.6037, -58.3816),
    ("Santiago", -33.4489, -70.6693),
    ("Sao Paulo", -23.5505, -46.6333),
    ("Honolulu", 21.3069, -157.8583),
    ("Longyearbyen", 78.2232, 15.6267),
]


def main():
    rows = []
    for name, lat, lon in CITIES:
        g = Geodesic.WGS84.Inverse(lat, lon, KAABA[0], KAABA[1])
        rows.append({
            "name": name,
            "latitude": lat,
            "longitude": lon,
            "bearing": round(g["azi1"] % 360.0, 6),
            "distance_km": round(g["s12"] / 1000.0, 4),
        })
    json.dump({
        "source": "GeographicLib " + geographiclib.__version__
                  + " (Karney 2013), Geodesic.WGS84.Inverse",
        "ellipsoid": "WGS84",
        "kaaba": {"latitude": KAABA[0], "longitude": KAABA[1]},
        "cities": rows,
    }, sys.stdout, ensure_ascii=False, indent=2)
    sys.stdout.write("\n")


if __name__ == "__main__":
    main()

#!/usr/bin/env bash
# يشغّل مخطط Supabase واختبارات RLS على PostgreSQL محلي مؤقت، ثم يحذفه.
# لا يتصل بأي خدمة خارجية. يحتاج PostgreSQL 15 أو أحدث (initdb وpg_ctl وpsql).
#
#   supabase/tests/run_local.sh
#
# عند التشغيل بصلاحية root يُشغَّل الخادم بمستخدم postgres لأن PostgreSQL
# يرفض العمل بصلاحية root.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/.." && pwd)"
pgbin="${PG_BIN:-$(ls -d /usr/lib/postgresql/*/bin 2>/dev/null | sort -V | tail -1)}"
[ -x "$pgbin/initdb" ] || { echo "PostgreSQL not found; set PG_BIN" >&2; exit 2; }

work="$(mktemp -d)"
port="${PG_PORT:-54329}"
run() { if [ "$(id -u)" = 0 ]; then runuser -u postgres -- "$@"; else "$@"; fi; }
[ "$(id -u)" = 0 ] && chown postgres "$work"
cleanup() { run "$pgbin/pg_ctl" -D "$work/data" -m immediate stop >/dev/null 2>&1 || true; rm -rf "$work"; }
trap cleanup EXIT

run "$pgbin/initdb" -D "$work/data" -U postgres -A trust >/dev/null
run "$pgbin/pg_ctl" -D "$work/data" -o "-p $port -k $work -c listen_addresses=''" -l "$work/log" -w start >/dev/null

psql_() { run psql -h "$work" -p "$port" -U postgres -d postgres -v ON_ERROR_STOP=1 -q "$@"; }
# الملفات تُمرَّر عبر الإدخال كي لا يحتاج مستخدم postgres إلى قراءة المجلد.
psql_ < "$here/stub_auth.sql"
for f in "$root"/migrations/*.sql; do psql_ < "$f"; done
# نتائج الاستعلامات تُهمل؛ التأكيدات تظهر رسائل NOTICE وتوقف التشغيل عند الإخفاق.
psql_ -o /dev/null -v conn="host=$work port=$port user=postgres dbname=postgres" < "$here/rls_test.sql"

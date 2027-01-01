// منطق الوسيط دون تشغيل الخادم، ليُختبر وحده (relay_test.ts).
// المفاتيح من أسرار Supabase وحدها، ولا شيء منها في المستودع.

export type Env = (name: string) => string | undefined;
export type Fetch = typeof fetch;

export interface Hit {
  text: string;
  position?: string;
  type: "ayah" | "hadith" | "other";
  work: string;
  url?: string;
}

export class RelayError extends Error {
  constructor(readonly status: number, readonly code: string) {
    super(code);
  }
}

const MAX_QUERY = 200;

/// المزودون المسموح بهم فقط. مزود بلا نقاط نهاية موثقة لا يُضاف.
export const providers: Record<
  string,
  (query: string, env: Env, f: Fetch) => Promise<Hit[]>
> = {
  "quran-foundation": quranFoundation,
  // Sunnah.com: الواجهة تحتاج مفتاحًا، وصفحة المطورين خلف تحدٍّ للمتصفح فلم
  // تُقرأ نقاط نهايتها من هنا. لا تُكتب نقطة نهاية غير متحقق منها: يبقى
  // "needs_key" حتى يتحقق المالك من الوثائق ويضيف المفتاح.
  "sunnah-com": () => Promise.reject(new RelayError(503, "needs_key")),
};

// Quran Foundation (api-docs.quran.foundation، تُحقق منها 2027-01-01):
// رمز OAuth2 بـ client_credentials من {QF_AUTH_URL}/oauth2/token، ثم
// GET {QF_SEARCH_BASE_URL}/api/v1/search بترويستي x-auth-token وx-client-id.
// نطاق "search" يحتاج موافقة يدوية من Quran Foundation.
let cachedToken: { value: string; expires: number } | undefined;

async function qfToken(env: Env, f: Fetch): Promise<string> {
  const id = env("QF_CLIENT_ID"), secret = env("QF_CLIENT_SECRET");
  const auth = env("QF_AUTH_URL");
  if (!id || !secret || !auth) throw new RelayError(503, "needs_key");
  if (cachedToken && cachedToken.expires > Date.now() + 60_000) {
    return cachedToken.value;
  }
  const res = await f(`${auth}/oauth2/token`, {
    method: "POST",
    headers: {
      authorization: `Basic ${btoa(`${id}:${secret}`)}`,
      "content-type": "application/x-www-form-urlencoded",
    },
    body: "grant_type=client_credentials&scope=search",
  });
  if (!res.ok) throw new RelayError(502, "provider_auth_failed");
  const body = await res.json();
  if (typeof body.access_token !== "string") {
    throw new RelayError(502, "provider_auth_failed");
  }
  cachedToken = {
    value: body.access_token,
    expires: Date.now() + (Number(body.expires_in) || 3600) * 1000,
  };
  return cachedToken.value;
}

export function resetTokenCache() {
  cachedToken = undefined;
}

async function quranFoundation(query: string, env: Env, f: Fetch) {
  const base = env("QF_SEARCH_BASE_URL");
  if (!base) throw new RelayError(503, "needs_key");
  const token = await qfToken(env, f);
  const url = new URL(`${base}/api/v1/search`);
  url.searchParams.set("mode", "advanced");
  url.searchParams.set("query", query);
  url.searchParams.set("size", "20");
  url.searchParams.set("get_text", "1");
  url.searchParams.set("highlight", "0");
  const res = await f(url, {
    headers: { "x-auth-token": token, "x-client-id": env("QF_CLIENT_ID")! },
  });
  if (res.status === 401 || res.status === 403) {
    throw new RelayError(502, "provider_forbidden");
  }
  if (!res.ok) throw new RelayError(502, "provider_failed");
  const body = await res.json();
  const verses = body?.result?.verses;
  if (!Array.isArray(verses)) return [];
  const hits: Hit[] = [];
  for (const v of verses) {
    const text = typeof v.arabic === "string" && v.arabic
      ? v.arabic
      : v.isArabic && typeof v.name === "string"
      ? v.name
      : "";
    if (!text || v.result_type !== "ayah") continue;
    const key = String(v.key);
    hits.push({
      text,
      position: key,
      type: "ayah",
      work: "Quran Foundation",
      url: /^\d{1,3}:\d{1,3}$/.test(key)
        ? `https://quran.com/${key.replace(":", "/")}`
        : undefined,
    });
  }
  return hits;
}

/// يعالج طلبًا موثقًا (تحقق Supabase من JWT قبل الوصول إلى هنا).
export async function handle(
  body: unknown,
  env: Env,
  f: Fetch = fetch,
): Promise<{ hits: Hit[] }> {
  if (typeof body !== "object" || body === null) {
    throw new RelayError(400, "bad_request");
  }
  const { provider, query } = body as Record<string, unknown>;
  if (typeof provider !== "string" || !(provider in providers)) {
    throw new RelayError(400, "unknown_provider");
  }
  if (typeof query !== "string" || !query.trim() || query.length > MAX_QUERY) {
    throw new RelayError(400, "bad_query");
  }
  return { hits: await providers[provider](query.trim(), env, f) };
}

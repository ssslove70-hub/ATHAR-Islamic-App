// deno test supabase/functions/library-relay/relay_test.ts
import { handle, RelayError, resetTokenCache } from "./relay.ts";

function assert(c: unknown, m: string) {
  if (!c) throw new Error(m);
}

async function rejects(p: Promise<unknown>, status: number, code: string) {
  try {
    await p;
  } catch (e) {
    assert(e instanceof RelayError, `expected RelayError, got ${e}`);
    const r = e as RelayError;
    assert(r.status === status && r.code === code, `got ${r.status} ${r.code}`);
    return;
  }
  throw new Error("expected a rejection");
}

const env = (vars: Record<string, string>) => (n: string) => vars[n];
const full = env({
  QF_CLIENT_ID: "id",
  QF_CLIENT_SECRET: "secret",
  QF_AUTH_URL: "https://auth.test",
  QF_SEARCH_BASE_URL: "https://search.test",
});

Deno.test("unknown providers and bad queries are refused", async () => {
  await rejects(handle({ provider: "x", query: "a" }, full), 400, "unknown_provider");
  await rejects(handle({ provider: "quran-foundation", query: " " }, full), 400, "bad_query");
  await rejects(handle(null, full), 400, "bad_request");
});

Deno.test("no key on the server means needs_key, and no request is made", async () => {
  resetTokenCache();
  let calls = 0;
  const f = (() => { calls++; throw new Error("no"); }) as unknown as typeof fetch;
  await rejects(handle({ provider: "quran-foundation", query: "a" }, env({}), f), 503, "needs_key");
  assert(calls === 0, "made a request without a key");
});

Deno.test("token then search, verse text passed through unchanged", async () => {
  resetTokenCache();
  const seen: string[] = [];
  const f = (async (input: string | URL, init?: RequestInit) => {
    const url = String(input);
    seen.push(url);
    if (url === "https://auth.test/oauth2/token") {
      assert(init?.method === "POST", "token must be POST");
      assert(String(init?.body).includes("grant_type=client_credentials"), "grant");
      return Response.json({ access_token: "tok", expires_in: 3600 });
    }
    const h = new Headers(init?.headers);
    assert(h.get("x-auth-token") === "tok" && h.get("x-client-id") === "id", "headers");
    return Response.json({
      result: {
        navigation: [],
        verses: [
          { result_type: "ayah", key: "1:3", name: "ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ", isArabic: true },
          { result_type: "surah", key: 55, name: "Ar-Rahman", isArabic: false },
        ],
      },
    });
  }) as typeof fetch;
  const out = await handle({ provider: "quran-foundation", query: "الرحمن" }, full, f);
  assert(out.hits.length === 1, "one ayah hit");
  assert(out.hits[0].text === "ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ", "text unchanged");
  assert(out.hits[0].url === "https://quran.com/1/3", "quran.com link");
  assert(seen[1].startsWith("https://search.test/api/v1/search?"), "search url");
});

Deno.test("a forbidden search (scope not granted) is reported, not hidden", async () => {
  resetTokenCache();
  const f = (async (input: string | URL) =>
    String(input).endsWith("/oauth2/token")
      ? Response.json({ access_token: "tok" })
      : new Response("{}", { status: 403 })) as typeof fetch;
  await rejects(handle({ provider: "quran-foundation", query: "a" }, full, f), 502, "provider_forbidden");
});

Deno.test("Sunnah.com stays needs_key: no unverified endpoint is called", async () => {
  let calls = 0;
  const f = (() => { calls++; throw new Error("no"); }) as unknown as typeof fetch;
  await rejects(handle({ provider: "sunnah-com", query: "a" }, full, f), 503, "needs_key");
  assert(calls === 0, "no request for an unverified provider");
});

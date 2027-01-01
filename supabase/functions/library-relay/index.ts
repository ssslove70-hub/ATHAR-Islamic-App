// دالة Supabase Edge: وسيط المكتبات (docs/LIBRARY_INTEGRATIONS.md).
// تُنشر بـ `supabase functions deploy library-relay` (التحقق من JWT مفعّل
// افتراضيًا: لا يصل إليها إلا مستخدم مسجل). لا تحفظ شيئًا.
import { handle, RelayError } from "./relay.ts";

Deno.serve(async (req) => {
  if (req.method !== "POST") {
    return Response.json({ code: "method_not_allowed" }, { status: 405 });
  }
  try {
    const out = await handle(await req.json(), (n) => Deno.env.get(n));
    return Response.json(out);
  } catch (e) {
    if (e instanceof RelayError) {
      return Response.json({ code: e.code }, { status: e.status });
    }
    return Response.json({ code: "relay_failed" }, { status: 500 });
  }
});

// SiteAsk AI relay: a free Cloudflare Worker that keeps the AI keys secret
// and moves to the next free service when one is busy or out of quota.
//
// Secrets (set any you have; empty ones are skipped):
//   GEMINI_KEY      Google AI Studio key (free tier)
//   GROQ_KEY        Groq console key (free tier)
//   OPENROUTER_KEY  OpenRouter key (free models)
//   CEREBRAS_KEY    Cerebras key (free tier)
// Optional: the Workers AI binding "AI" is tried last.
// Models can be changed without code: set the variable MODELS to JSON like
// {"gemini":"gemini-flash-latest","groq":"openai/gpt-oss-120b"}.

const PROVIDERS = [
  { id: 'gemini', secret: 'GEMINI_KEY', base: 'https://generativelanguage.googleapis.com/v1beta/openai', model: 'gemini-flash-latest' },
  { id: 'groq', secret: 'GROQ_KEY', base: 'https://api.groq.com/openai/v1', model: 'openai/gpt-oss-120b' },
  { id: 'cerebras', secret: 'CEREBRAS_KEY', base: 'https://api.cerebras.ai/v1', model: 'gpt-oss-120b' },
  { id: 'openrouter', secret: 'OPENROUTER_KEY', base: 'https://openrouter.ai/api/v1', model: 'openrouter/free' },
];
const WORKERS_AI_MODEL = '@cf/zai-org/glm-4.7-flash';
const MAX_CHARS = 24000;

const CORS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, X-SiteAsk',
};

const json = (obj, status = 200) =>
  new Response(JSON.stringify(obj), { status, headers: { 'Content-Type': 'application/json', ...CORS } });

// Providers that failed recently are skipped for a while (per isolate).
const cooldown = new Map();

export default {
  async fetch(request, env) {
    if (request.method === 'OPTIONS') return new Response(null, { headers: CORS });
    const url = new URL(request.url);
    if (request.method === 'GET' && url.pathname === '/') return json({ ok: true, service: 'siteask-relay' });
    const report = url.pathname === '/v1/report';
    if (request.method !== 'POST' || !(report || url.pathname === '/v1/chat/completions')) return json({ error: 'not found' }, 404);
    if (request.headers.get('X-SiteAsk') !== '1') return json({ error: 'forbidden' }, 403);

    // Per-address limit through the free Rate Limiting binding, if set up.
    if (env.LIMITER) {
      const ip = request.headers.get('CF-Connecting-IP') || 'unknown';
      const { success } = await env.LIMITER.limit({ key: ip });
      if (!success) return json({ error: 'slow down' }, 429);
    }

    let body;
    try { body = await request.json(); } catch { return json({ error: 'bad request' }, 400); }

    // A person flagged an answer in the app. Kept for 90 days in the REPORTS
    // store (Cloudflare dashboard > Storage > KV). No address or account is saved.
    if (report) {
      const cut = (v, n) => (typeof v === 'string' ? v.slice(0, n) : '');
      const entry = { expert: cut(body.expert, 80), question: cut(body.question, 4000), answer: cut(body.answer, 12000), at: new Date().toISOString() };
      if (!entry.answer) return json({ error: 'bad request' }, 400);
      if (!env.REPORTS) return json({ error: 'not set up' }, 503);
      await env.REPORTS.put(`${entry.at}-${crypto.randomUUID().slice(0, 8)}`, JSON.stringify(entry), { expirationTtl: 90 * 86400 });
      return json({ ok: true });
    }

    const messages = Array.isArray(body.messages) ? body.messages : [];
    const clean = messages
      .filter((m) => m && ['system', 'user', 'assistant'].includes(m.role) && typeof m.content === 'string')
      .slice(-17);
    if (!clean.length || JSON.stringify(clean).length > MAX_CHARS) return json({ error: 'bad request' }, 400);
    const maxTokens = Math.min(Number(body.max_tokens) || 1200, 1500);
    const temperature = Math.min(Math.max(Number(body.temperature) || 0.4, 0), 1);

    let models = {};
    try { models = JSON.parse(env.MODELS || '{}'); } catch {}
    const now = Date.now();

    for (const p of PROVIDERS) {
      const key = env[p.secret];
      if (!key || (cooldown.get(p.id) || 0) > now) continue;
      try {
        const res = await fetch(`${p.base}/chat/completions`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${key}` },
          body: JSON.stringify({ model: models[p.id] || p.model, messages: clean, max_tokens: maxTokens, temperature }),
        });
        if (res.ok) {
          const data = await res.json();
          const text = data?.choices?.[0]?.message?.content;
          if (text) return json({ choices: [{ message: { role: 'assistant', content: text } }], provider: p.id });
        }
        // Out of quota or broken: rest this provider for a few minutes.
        cooldown.set(p.id, now + (res.status === 429 ? 60_000 : 300_000));
      } catch {
        cooldown.set(p.id, now + 60_000);
      }
    }

    if (env.AI) {
      try {
        const out = await env.AI.run(models.workers_ai || WORKERS_AI_MODEL, { messages: clean, max_tokens: maxTokens });
        const text = out?.response ?? out?.choices?.[0]?.message?.content;
        if (text) return json({ choices: [{ message: { role: 'assistant', content: text } }], provider: 'workers_ai' });
      } catch {}
    }
    return json({ error: 'all services busy' }, 503);
  },
};

# SiteAsk AI relay

A free Cloudflare Worker between the SiteAsk app and free AI services. It
keeps the AI keys secret, limits each address to about 12 messages a minute,
and moves to the next service when one is busy or out of free quota:
Gemini → Groq → Cerebras → OpenRouter → Cloudflare Workers AI.

## One-time setup (about 15 minutes, no card needed)

1. **AI keys** (create any you can; more keys = more free capacity):
   - Google Gemini: https://aistudio.google.com/apikey → "Create API key"
   - Groq: https://console.groq.com/keys
   - Cerebras: https://cloud.cerebras.ai → API keys
   - OpenRouter: https://openrouter.ai/keys
2. **Cloudflare**: sign up free at https://dash.cloudflare.com/sign-up.
   - Account ID: shown on the Workers & Pages overview page.
   - API token: My Profile → API Tokens → Create Token → template
     "Edit Cloudflare Workers" → Create.
3. **GitHub secrets**: repository → Settings → Secrets and variables →
   Actions → New repository secret. Add `CLOUDFLARE_API_TOKEN`,
   `CLOUDFLARE_ACCOUNT_ID`, and the keys you have as `GEMINI_KEY`,
   `GROQ_KEY`, `CEREBRAS_KEY`, `OPENROUTER_KEY`.
4. **Deploy**: Actions → "SiteAsk relay" → Run workflow. The log ends with the
   address, like `https://siteask.<your-name>.workers.dev`.
5. **Switch it on in the app**: put that address in `site/config/siteask.json`
   as `"relay"` and push to main. Every installed app picks it up on its next
   start; no new app version is needed.

## Keeping it running

- If a service stops its free tier, the relay skips it automatically. To
  change a model without code, add a Worker variable `MODELS`, for example
  `{"gemini":"gemini-flash-lite-latest"}`.
- Free daily messages, Pro limits, expert packs and sponsored cards are all in
  `site/config/siteask.json`.

# Third-party processor disclosure: DRAFT for counsel review

> **DRAFT. Not legal advice and not learner-facing.** This is an engineering inventory of the third parties the
> LangQuest code actually calls, what learner data each one receives on those code paths, and what each provider's
> own published policy says about region and retention. It is an input for counsel (traceability **R-11-11**:
> "counsel consulted before broad release") and for the learner-facing disclosure (R-11-05). Policy facts were read
> on **2026-10-20** from the URLs cited. "To confirm" means the fact could not be verified from an official source on
> that date. Nothing marked that way should be published as fact.
>
> **Still needed:** a learner-facing disclosure screen (or privacy-notice section) listing these processors, regions
> and retention. The mobile app is owned by another work session, so no screen was built here; see §6.

Written 2026-10-20 from the repository at that date. Requirement R-11-05: "Provider disclosure: third-party AI
processors, data regions and actual retention policies".

Added 2026-12-25: the Balade à Moscou game Worker (`apps/api/moscow-pilot`, deployed as `langquest-moscow-pilot`),
which this inventory did not cover: its conversation replies and spoken lines (§3.1), the model that writes the
replies (§3.2) and its Cloudflare Workers AI calls (§3.4). No policy page was read again on that date.

Updated 2026-12-26: every row of §2, every model of §3.2 and the code paths this inventory cites were checked again
against `master` at `0ec5a6c8` and the `docs/HANDOFF.md` of that commit. What had changed since 2026-10-20:

- the hosted database and Auth are a **self-hosted** Supabase on Infra Tayoo, not a Supabase cloud project (§2 row 3,
  §3.3, §5 item 7);
- the API Worker is configured and holds the OpenRouter key (§2 rows 1 and 4);
- the learner app is the Flutter web app (`apps/mobile_flutter`), which Infra Tayoo also builds and serves, with
  Cloudflare in front of it (§2 rows 3 and 4, §3.4);
- the models routed are not the same (§3.2).

Each change carries its date. An entry without a later date was not found to have changed. Policy pages read again
that day are cited where they are quoted (OpenRouter, OpenAI, Google, Cloudflare, Supabase); every other policy quote
keeps its 2026-10-20 reading. The OpenRouter pages were read through an automated page reader and, unlike the others,
their quotes were not compared with the page source. A web search of the same day confirmed the substance of the
passages on Zero Data Retention, stored prompts and in-region routing, and the date of the privacy policy, but not
every word; the two sentences quoted from that policy (transfers, retention) rest on the page reader alone. Check the
wording on the live pages before relying on it. No account, dashboard, ledger or secret was looked at and no model
was called. Where the answer lies in an account, the entry says "to confirm" and names the place that settles it.

## 1. Method

- **Code search**:
  - `packages/ai` (OpenRouter client, reasoner, speech adapters, voice registry, default model profiles);
  - `apps/api` (routes and services);
  - `apps/jobs`;
  - `packages/telemetry` (sinks);
  - `apps/mobile/package.json`;
  - every hard-coded external URL in `apps/*/src`, `packages/*/src` and `scripts/src`.
  - added 2026-12-26: the learner app now in use, `apps/mobile_flutter` (`pubspec.yaml`, `lib`, `web`,
    `deploy/Caddyfile`), and the root `Dockerfile` that builds it; the game Worker `apps/api/moscow-pilot`; the
    `wrangler.toml` of the three Workers (`apps/api`, `apps/api/moscow-pilot`, `apps/admin`); and, for what is
    recorded as provisioned, `docs/HANDOFF.md`, `docs/runbooks/{provisioning,database,studio-release}.md` and
    `infra/cloudflare/README.md`. `apps/mobile` (Expo) is still in the repository but is not the app that is served.
- **Models actually routed**:
  - `DEFAULT_PROFILES` in `packages/ai/src/profiles.ts`. All 12 `ai_model_profiles` rows on the local stack are
    `enabled = false`, so the package defaults are what runs.
  - The TTS voice registry in `packages/ai/src/speech/voices.ts`.
  - 2026-12-26: both files were read again at `0ec5a6c8`, with `packages/ai/src/capability/matrix.ts`, which sets
    the order of the speech-to-text models, and the whole list re-derived (§3.2). The migrations now seed 13
    `ai_model_profiles` rows, all `enabled = false` (`080_seed_catalog.sql`,
    `170_ai_task_pronunciation_feedback.sql`), and only enabled rows replace a default (`overlayProfiles`,
    `apps/api/src/services/ai.ts`). Staff can edit and enable a row from the Studio
    (`apps/api/src/routes/admin/models.ts`). The seeded rows name models the defaults do not. An enabled row would
    route to `openai/gpt-4o-transcribe` and `openai/whisper-large-v3-turbo` for speech recognition, or to
    `google/gemini-3.5-flash` as a text fallback. The speech-synthesis row names `elevenlabs/eleven-multilingual-v2`,
    but a synthesis row only picks a voice of the registry (`resolveVoiceWithAdminChoice`,
    `apps/api/src/routes/speech/speech.ts`), so enabling it brings in no other speech model. Whether a row is enabled
    on the hosted instance: **to confirm** (owner: the Studio's "AI models" page, or
    `select task, primary_model, fallback_models from ai_model_profiles where enabled` on the instance). The instance
    was not queried.
- **Upstream observed**: a read-only query of `ai_requests.redacted_log->>'provider'` on the local stack
  (2026-10-19/20). This is the provider OpenRouter selected for each text call.
  - 2026-12-26: no ledger was queried, local or hosted, so that column of §3.2 is no newer than the dates it shows.
    What was looked at from outside, without an account and without calling a model: `GET /healthz` of `langquest-api`
    (200, `"media":"none"`); `GET /health` of `langquest-moscow-pilot` (200); the response headers of
    `https://web-languest.tayoo.app/`, `/config.json` and `/admin`; and the DNS answers for the web host and the
    database host (§3.4). No request was sent to the database host or to the Infra Tayoo control plane.
- **Policies**: the providers' official pages, linked in each row with the date read.

## 2. Summary

| # | Processor | Role | Status today | Learner data received (code paths) | Data region (provider policy) | Retention (provider policy) |
|---|---|---|---|---|---|---|
| 1 | **OpenRouter, Inc.** | AI gateway for every LLM, STT and TTS call. Added 2026-12-26: that is the API Worker. The Balade à Moscou game Worker uses it for its replies and spoken lines and sends its speech-to-text to Cloudflare (§3.4) | **Updated 2026-12-26.** Active in production since 2026-11-11, when `OPENROUTER_API_KEY` was set as a secret of `langquest-api` at the owner's request (`docs/HANDOFF.md` §8, row "Worker secrets"). The game Worker reads an `OPENROUTER_API_KEY` of its own (§3.1); that it is set on `langquest-moscow-pilot` is not recorded there: **to confirm** (owner: that Worker's secrets). On 2026-10-20 this cell read: "Active (live key in local env; Worker secret not set in production)" | Learner speech audio, learner utterance text, conversation context, a pseudonymous learner id (§3.1). Added 2026-12-26: the learner's recordings also go to a listening model for the pronunciation report, and only the API's text calls carry the pseudonym (§3.1) | Personal data may be transferred to its US servers and to other countries outside the EEA/UK ([privacy policy](https://openrouter.ai/privacy), "Last Updated: August 31, 2026", read 2026-10-20). Optional EU or US in-region routing on Business/Enterprise plans ([privacy and logging](https://openrouter.ai/docs/features/privacy-and-logging)). Re-read 2026-12-26: the policy now shows "Last Updated: December 2, 2026" and says "your personal data may be transferred to our servers in the US, or to other countries outside the European Economic Area"; the second link now opens the page "Provider Logging", which says "On the Business and Enterprise plans, OpenRouter supports in-region routing in the EU and US", through the hosts `eu.openrouter.ai` and `us.openrouter.ai`. The code calls `https://openrouter.ai/api/v1` (`client.ts`, `apps/api/moscow-pilot`); `OPENROUTER_BASE_URL` could change that for the API and is not set in `apps/api/wrangler.toml` | "OpenRouter does not store your prompts or responses, unless you opt in"; request metadata (token counts, latency) is stored ([data collection](https://openrouter.ai/docs/guides/privacy/data-collection), read 2026-10-20). Fixed retention periods for account data and logs: to confirm (none stated). Re-read 2026-12-26: the sentence now ends "unless you opt in to one or both of the following, or content is flagged as potential CSAM" (the two opt-ins: "Private Input & Output Logging", "OpenRouter Use of Inputs/Outputs"). The privacy policy still gives no fixed period: it "will retain your information for as long as is reasonably necessary to comply with our business and legal obligations" |
| 2 | **Upstream model providers chosen by OpenRouter** | Inference | Active through #1 | Whatever OpenRouter forwards for the task (§3.2) | Per provider (§3.2) | Per provider (§3.2) |
| 3 | **The operator and the host of Infra Tayoo** (`ops.tayoo.app`), which runs a **self-hosted Supabase**: instance `languest`, `https://sb-languest.tayoo.app`. Who they are: **to confirm** (owner; §5 item 7). Row rewritten on 2026-12-26; until then it read "Supabase" | Postgres database, Auth and Storage (the public bucket `langquest-content`, published course files). Added 2026-12-26: Infra Tayoo also builds and serves the learner web app, `https://web-languest.tayoo.app` (its hosted app `languest`, from the root `Dockerfile`) | **Updated 2026-12-26.** Live: migrations applied and curriculum seeded on 2026-11-10 (`docs/HANDOFF.md` §2, row "Hosted"); §8 marks B-SUPABASE "Resolved by Infra Tayoo", and the API Worker and the Flutter web app use the instance. It is not a Supabase cloud project and none is to be created (`CLAUDE.md`). On 2026-10-20 this cell read: "Local Docker only; hosted project not created (B-SUPABASE)" | Everything the app stores about a learner (§3.3). For the web app: requests for its static files (client IP, user agent, paths). Its container serves files, proxies nothing and sets no access log (`apps/mobile_flutter/deploy/Caddyfile`); what Infra Tayoo's own front end logs is **to confirm** (owner). The app sends learner data to the API Worker, the game Worker and the database host, not to the web host | **To confirm** (owner): the country, the hosting provider and the data centre of the instance are not in the repository. What this cell said on 2026-10-20 about choosing a Supabase cloud region does not apply to a self-hosted instance. Both host names resolve to Cloudflare addresses (row 4, §3.4) | Retention is what LangQuest configures (§4). **To confirm** (owner): whether the instance is backed up, where and for how long, and what stays after a deletion (§5 item 7). Supabase, Inc. supplies the software and, by its documentation, receives nothing from the instance: "Self-hosted Supabase does not phone home or collect any telemetry", and "When you self-host, you are responsible for" a list that includes "Backups and disaster recovery" ([self-hosting](https://supabase.com/docs/guides/self-hosting), updated 2026-12-23, read 2026-12-26). On 2026-10-20 this cell cited Supabase's privacy notice, under which it acts "primarily as a processor" for customer data under its DPA. That notice speaks of content customers submit through Supabase's own "Service" ([privacy](https://supabase.com/privacy), read again 2026-12-26), which this instance does not use: counsel to confirm that neither the notice nor the DPA applies (§5 item 7) |
| 4 | **Cloudflare** | Workers (API runtime and logs); R2 (media), KV and Queues optional. Added 2026-12-26: the proxy in front of the learner web host and, by its DNS, of the database host; the Studio portal Worker; the R2 bucket of generated course audio; the Workers Cache API; and the game Worker with Workers AI, in this inventory since 2026-12-25 (§3.4) | **Updated 2026-12-26.** `langquest-api` is configured: its Supabase secrets were set on 2026-11-10 and its AI secrets on 2026-11-11 (`docs/HANDOFF.md` §8, "Worker secrets"), and `GET /healthz` answered 200 on 2026-12-26. `langquest-moscow-pilot` is deployed (`docs/HANDOFF.md` §2, "Conversation speed"; `GET /health` 200 that day). R2: the `wrangler.toml` of the API and of the game Worker both bind the bucket `langquest-course-audio` as `COURSE_AUDIO`, and `docs/runbooks/provisioning.md` records it as provisioned on 2026-12-14, while `docs/HANDOFF.md` still says "No R2" and lists B-R2 (enable R2, create the media buckets) as open. What exists on the account: **to confirm** (owner: R2 in the Cloudflare dashboard). The media store is not configured (`/healthz` reports `"media":"none"`). KV is not bound and Queues are unused (both commented out in `apps/api/wrangler.toml`). On 2026-10-20 this cell read: "Worker deployed but unconfigured; R2 not enabled (B-R2); KV not created; Queues unused" | All API traffic including client IP; structured logs with learner text redacted; opt-in learner recordings and TTS cache in R2 once enabled (§3.4). Updated 2026-12-26: no learner recording reaches R2 today, since the media store is not configured and the course-audio bucket holds no learner data (generated speech of authored text, and the Studio's batch plans). Through the proxy: every request to the learner web host and, if the database host is proxied as its DNS suggests, every Auth and database request, sign-in included. Through Workers AI: the learner's recorded take in Balade à Moscou, and the conversation when OpenRouter gives no reply (§3.4) | Workers run on Cloudflare's network. R2 bucket location is automatic or set by hint ("best effort") unless an `eu` or `us` jurisdiction is chosen at creation, which "guarantee[s] objects in a bucket are stored within a specific jurisdiction" ([R2 data location](https://developers.cloudflare.com/r2/reference/data-location/), read 2026-10-20). Added 2026-12-26: the jurisdiction and location of `langquest-course-audio` are **to confirm** (owner: the bucket's settings); the same page, modified 2026-12-08 and read again, says "Once an R2 bucket is created, the jurisdiction cannot be changed" and lists three jurisdictions (`eu`, `fedramp`, `us`). Cache API entries stay where they are written: "the contents of the cache do not replicate outside of the originating data center" ([Cache API](https://developers.cloudflare.com/workers/runtime-apis/cache/), modified 2026-12-04, read 2026-12-26). Where the proxy and Workers AI process a request: **to confirm** (Cloudflare's data localization documentation, not read; §3.4) | Workers Logs: 3 days (Free) and 7 days (Paid) ([Workers Logs](https://developers.cloudflare.com/workers/observability/logs/workers-logs/), read 2026-10-20). R2 objects persist until LangQuest deletes them. Cloudflare's own retention of request metadata: to confirm. Re-read 2026-12-26: the Workers Logs page, modified 2026-12-22, now gives one "Maximum log retention period" of "7 days" and no shorter period for the Free plan. Which plan the account is on, how long the proxy keeps request logs for the zone `tayoo.app`, and what Workers AI keeps of its inputs: **to confirm** (owner; §3.4) |
| 5 | **Microsoft Azure AI Speech** | Phoneme-level pronunciation assessment | **Not configured** (no `AZURE_SPEECH_KEY`, B-AZURE). Code path exists. | 16 kHz PCM WAV of the learner's attempt plus the reference text (§3.5) | The region of the Speech resource (`AZURE_SPEECH_REGION`; endpoint `https://<region>.stt.speech.microsoft.com`) | "When doing real-time speech to text, fast transcription, pronunciation assessment, and speech translation, Microsoft does not retain or store the data provided by customers" ([Speech to text data, privacy, and security](https://learn.microsoft.com/en-us/azure/ai-foundry/responsible-ai/speech-service/speech-to-text/data-privacy-security), ms.date 2026-03-31, read 2026-10-20) |

**Not processors today:** they are present in code or configuration, but no learner data reaches them.

| Service | Why it receives no learner data |
|---|---|
| Resend | `RESEND_API_KEY` is "not wired yet" (`.env.example`). The planned use is Supabase Auth SMTP, which would send the learner's e-mail address and auth e-mails. `createResendAlertTransport` exists for operator alerts but no app constructs it. Updated 2026-12-26: this still describes the code, but not necessarily the instance. Sign-up on the hosted instance needs an e-mail confirmation (`mailer_autoconfirm` off, `docs/HANDOFF.md` B-SUPABASE), so the instance has to hand each new learner's address to a mail service for the sign-up to complete. `docs/HANDOFF.md` adds "Not checked here: that SMTP actually sends". Whether a mail service is configured, and whether it is Resend, which `docs/runbooks/provisioning.md` names as an option, or another: **to confirm** (owner: the instance's Auth SMTP settings; §5 item 9). |
| PostHog | `PostHogSink` (default host `https://eu.i.posthog.com`) exists in `packages/telemetry/src/sinks.ts`, but no app constructs it. |
| Sentry | Listed in `.env.example`; no SDK is installed. |
| Supabase, Inc. (added 2026-12-26) | The database is a self-hosted Supabase, not a Supabase cloud project (§2 row 3). Supabase's documentation says "Self-hosted Supabase does not phone home or collect any telemetry" ([self-hosting](https://supabase.com/docs/guides/self-hosting), read 2026-12-26). The Supabase CLI, which the same page says "collects usage telemetry", is a developer tool used with the local stack, not with the hosted instance. |
| Google Fonts (added 2026-12-26) | The Flutter app bundles its fonts and turns off run-time fetching (`GoogleFonts.config.allowRuntimeFetching = false`, `apps/mobile_flutter/lib/main.dart`). A request log of 2026-11-10 showed "no external request" once the script fonts were bundled (`docs/evidence/flutter-offline-learner-2026-11-10.md`). The bundled subsets hold the characters of the course content. Whether a character outside them, in a generated reply or in typed text, makes the browser fetch a fallback font from `fonts.gstatic.com`, which would show the learner's IP address to Google: **to confirm** (network log of the deployed app during a free conversation). |
| Authoring-time services (added 2026-12-26) | `scripts/src` calls Google's Gemini API directly (`generativelanguage.googleapis.com`, `synthesize-bundle-audio.ts`) and downloads sentences and recordings from Tatoeba. Both are authoring scripts, run by hand over course text; the app ships the results as bundled files and calls neither host. |
| Expo push | `expo-notifications` is used only to request permission (`apps/mobile/src/app/account/notifications.tsx`). No push token is sent and no server calls Expo's push service. Updated 2026-12-26: that is the Expo app, which is not the one served. The Flutter app (`apps/mobile_flutter/pubspec.yaml`) has no push, analytics or crash-reporting package. |
| Expo EAS Build, App Store, Google Play | Build and distribution only. No API path sends learner data to them; store-side analytics are outside this inventory (to confirm with counsel). |
| Cloudflare API (`api.cloudflare.com`) | Used only by the optional Queues pull consumer (`apps/jobs/src/queue/cloudflare-queues.ts`), with job ids, no learner content. Not enabled. |

## 3. Detail per processor

### 3.1 OpenRouter (gateway)

**Code:**

- `packages/ai/src/openrouter/client.ts` (`https://openrouter.ai/api/v1`, endpoints `/chat/completions`,
  `/audio/transcriptions`, `/audio/speech`);
- `packages/ai/src/reasoner.ts`;
- `apps/api/src/services/ai.ts`;
- routes `apps/api/src/routes/speech/{speech,conversation}.ts` and `routes/learner/missions.ts` (meaning assessment);
- `apps/jobs` (transcription, content generation, metadata inference) and `scripts` (content factory).
- added 2026-12-26: `packages/ai/src/speech/pronunciation-judge.ts` (the listening model) and the routes
  `pronunciation-feedback`, `pronunciation-report` and `narrate` of `apps/api/src/routes/speech/speech.ts`.

**Learner data sent:**

| Code path | Sent to OpenRouter |
|---|---|
| `POST /v1/speech/transcribe`, conversation turns with audio | The learner's recorded audio clip (base64 JSON or multipart) and the target locale |
| Conversation turn: character agent (`packages/ai/src/prompts/builders.ts`, `character.turn`) | The learner's utterance text ("Learner just said"), the character's previous line, a running conversation summary, relationship memory, mission scene and objectives, target variety, source language and learner level. Since the level-aware partner (MASTER_SPEC §3.2): the wording of up to 22 published course lines this learner has already said (`learnerPhrases`; the app sends ids, the API reads the wording from the published course, so no text written by a learner travels this way); the `hint` help carries the same lines. The builder adds no learner name or e-mail. |
| Evaluator and summariser (`packages/ai/src/conversation/*`) | Learner turns for structured observations and the session summary |
| Mission evaluation / meaning assessment (`packages/ai/src/semantic/meaning.ts`) | The learner's answer text and the expected intent |
| `POST /v1/speech/synthesize`, character voice | Character text only (no learner content) |
| `POST /v1/speech/pronunciation-assess` (reference-comparison mode) | The learner's clip for STT against a published reference |
| Added 2026-12-26: `POST /v1/speech/pronunciation-report`, which the Flutter app calls at the end of a mission and for the Accent Lab's voice check, and `POST /v1/speech/pronunciation-feedback` for one take (`packages/ai/src/speech/pronunciation-judge.ts`) | The learner's recorded takes as audio (`input_audio`), each with the course phrase it attempts, plus the name of the course variety and the learner's instruction language (given as their first language), in one chat request to a listening model: `google/gemini-3.8-flash`, then `google/gemini-3.5-flash-lite` (§3.2). A take the app reports as silent (a peak level at or under the silence threshold) is not sent; the level is optional, so a take sent without one goes to the model. The request carries no `user` pseudonym |
| Added 2026-12-26: `POST /v1/speech/narrate` | The text the app submits for the narrator: an exercise's instruction or context, in the instruction language. The route accepts any text a signed-in client sends; only an exact match with an authored prompt is stored or shared between learners (`isCourseNarration`). No recording |
| Balade à Moscou, free conversation: `/chat` of the game Worker (`apps/api/moscow-pilot/worker.mjs`), which holds its own `OPENROUTER_API_KEY` | The learner's words (typed, or the transcript of their take), up to five previous lines of the exchange, the resident's role, the learner's level and the wording of up to 22 published course lines they have said (ids from the app, wording from the Worker's copy of the course). No `user` field, account id or device id. Asked of `openai/gpt-6-luna` first; when OpenRouter gives no reply in time, the same messages go to Cloudflare Workers AI (§3.4). The Worker deployed before this change sends them to Cloudflare only. Updated 2026-12-26: that last sentence no longer describes the live Worker. `docs/HANDOFF.md` (§2, row "Conversation speed") records `langquest-moscow-pilot` as deployed on 2026-12-26 from `master` (`98ec3473`), which asks OpenRouter first, and adds that a conversation in the game is still to be tried on it. This update did not check the live build: `GET /health` does not tell the two apart. |
| Balade à Moscou, spoken lines: `/turn-audio` of the game Worker (`apps/api/moscow-pilot/speech.mjs`) | The Russian reply or suggestion that `/chat` wrote (generated text, no learner recording). Since the voice switch deployed 2026-12-26: asked of `google/gemini-3.8-flash-lite-tts` first, then of `google/gemini-3.8-flash-tts` when the first fails (the same text, both through OpenRouter). Before it: asked of `google/gemini-3.8-flash-tts` only |

**Identifiers:** the reasoner sends `user: <pseudonym>`, where the pseudonym is
`pseudonymizeLearnerId(userId, LEARNER_PSEUDONYM_SALT)` (`apps/api/src/services/ai.ts`; `packages/telemetry/src/privacy.ts`).
This is an HMAC-derived pseudonym, never an e-mail. Log lines redact learner text (`redactChatRequest`).
Added 2026-12-26: only the reasoner's text calls carry it. The speech-to-text, speech-synthesis and listening-model
requests have no `user` field (`client.ts`, `speech/pronunciation-judge.ts`), and neither have the game Worker's.

**Zero data retention.** The client supports OpenRouter routing preferences (`provider`, for example
`{ zdr: true }`, `client.ts`), but **no caller sets them today**. OpenRouter documents that `zdr: true` routes "only
to endpoints that have a Zero Data Retention policy", and that the same can be enforced account-wide in privacy
settings ([ZDR](https://openrouter.ai/docs/guides/features/zdr), read 2026-10-20). Whether the LangQuest OpenRouter
account has ZDR or "no training" enabled: **to confirm** (owner dashboard).

Re-read 2026-12-26: the ZDR page has changed, and `zdr: true` now promises less than the sentence above says. The
page carries a notice headed "Planned update (October 27, 2026)" about screening every request, ZDR traffic included,
for child sexual abuse material, and it sets a "Safety Retention" tier beside ZDR:

- with `zdr: true` "the request will only be routed to ZDR endpoints, plus Safety Retention endpoints if your settings
  allow them";
- under Safety Retention "OpenRouter or a provider may retain prompts and responses from any request, whether flagged
  or not, only to detect, investigate, and prevent abuse";
- "If you haven't chosen, self-serve accounts allow Safety Retention and enterprise accounts use ZDR only."

For the providers LangQuest routes to (§3.2) the page says: "Starting October 18, 2026, Google requires Safety
Retention for Google models served through Vertex", such endpoints "don't meet a strict Zero Data Retention
requirement", and enforcing ZDR "Removes AI Studio endpoints" for Google, "Removes first-party OpenAI endpoints
(Azure remains available)" and "Removes first-party Anthropic endpoints (Bedrock and Vertex remain available)". Every
voice LangQuest synthesises is a Gemini model and its first dialogue model is an OpenAI one. What a ZDR setting would
leave available to them, and whether the account allows Safety Retention: **to confirm** before the setting is
chosen (owner: OpenRouter privacy settings and the endpoint list of each model).

### 3.2 Upstream model providers (selected by OpenRouter per request)

OpenRouter forwards the request to a provider hosting the requested model, and may fall back between providers. The
upstream is therefore decided per request, not by LangQuest. For text tasks the chosen upstream is recorded in
`ai_requests.redacted_log->>'provider'`. Speech calls do not record it.
Re-derived 2026-12-26 from `profiles.ts` and `voices.ts` at `0ec5a6c8`, and from
`packages/ai/src/capability/matrix.ts`, which sets the order of the speech-to-text models: Whisper, then Scribe, then
Gemini transcribe, except for Kinyarwanda (`rw`), where Scribe is asked first, then Gemini transcribe, then Whisper.
Since 2026-10-20: `openai/gpt-6-luna` became the first model for dialogue; DeepSeek is no longer a dialogue fallback;
a listening task (`pronunciation_feedback`) sends learner audio to a general-purpose Gemini model; and every voice of
the registry uses one Gemini speech model, so the ElevenLabs, Microsoft and Kokoro speech models are no longer routed
(last row). The profiles also hold routes scoped to eight varieties (`ary`, `arz`, `ar-levant`, `yue`, `ht`, `rw`,
`ln`, `sw`) for dialogue and learner evaluation: they put `anthropic/claude-sonnet-5.5` first and add no model. Once
an account's AI spend of the month reaches the economy threshold (5 USD by default, or the one saved in the Studio's
spending settings), those routes are dropped for it and the global route applies (`economise`,
`apps/api/src/lib/ai-budget.ts`). `realtime_conversation` names no model of its own and `pronunciation_assessment` is
Azure (§3.5). An enabled `ai_model_profiles` row replaces the route of a text task or of speech recognition and could
name other models; for speech synthesis it only picks a voice of the registry (§1).

| Model id (`packages/ai/src/profiles.ts`, `speech/voices.ts`) | Tasks | Upstream observed (local ledger 2026-10-19/20) | Upstream policy (region, retention) |
|---|---|---|---|
| `anthropic/claude-sonnet-5.5`, `anthropic/claude-haiku-5.5` | character dialogue, learner evaluation, scene planning, source explanation, meaning assessment, language-quality check, content generation. Updated 2026-12-26: for dialogue Sonnet is now the first fallback, and the first model only on the routes of the eight varieties above; the other tasks are as listed | **`Azure`** (5 rows with an upstream recorded; 6 earlier rows have none) | Anthropic itself, when it is the upstream: "we automatically delete inputs and outputs on our backend within 30 days of receipt or generation". Exceptions: longer-retention services, agreements, Usage Policy enforcement (flagged content "for up to 2 years") and law ([Anthropic privacy center](https://privacy.claude.com/en/articles/7996866-how-long-does-anthropic-store-my-organizations-data), updated 2026-07-01, read 2026-10-20). **When the upstream is Microsoft Azure, as observed: Azure's terms for hosted Claude models apply. Region and retention to confirm.** |
| `google/gemini-3.8-flash`, `google/gemini-3.5-flash-lite`, `google/gemini-3.5-transcribe`, `google/gemini-3.8-flash-lite-tts`, and added 2026-12-26 `google/gemini-3.8-flash-tts` | dialogue and evaluation fallbacks, meaning assessment, language-quality check, STT, TTS. Updated 2026-12-26: `gemini-3.8-flash` is first for meaning assessment and learner evaluation (behind Sonnet for evaluation on the routes of the eight varieties), a fallback for content generation, scene planning, dialogue and source explanation, and first for the listening task, where it receives **learner audio** (`gemini-3.5-flash-lite` behind it). `gemini-3.5-flash-lite` is first for the language-quality check. `gemini-3.5-transcribe` is the last STT fallback, and the second model asked for Kinyarwanda (learner audio). `gemini-3.8-flash-tts` (`COURSE_VOICE_MODEL`) is the model of every voice of the registry and of stored course audio; `gemini-3.8-flash-lite-tts` (`LIVE_VOICE_MODEL`) is asked first for a live line that is not shared course audio, in the six voices listed for it (`LIVE_PROVIDER_VOICES`), with the voice's own model behind it | `Google` (1 row) | Gemini API paid services: Google "doesn't use your prompts … or responses to improve our products"; it "logs prompts and responses for a limited period of time, solely for detecting and preventing violations"; data "may be stored transiently or cached in any country in which Google or its agents maintain facilities" ([Gemini API terms](https://ai.google.dev/gemini-api/terms), last modified 2026-04-28, read 2026-10-20). Whether OpenRouter's "Google" upstream is AI Studio or Vertex AI: to confirm. The length of the abuse-logging period: to confirm. Re-read 2026-12-26: the link now redirects to `https://aistudio.google.com/docs/terms`, which prints "Effective March 23, 2026"; the three sentences quoted are still there, and the page names no period. The same terms bar use in a service "that is directed towards or is likely to be accessed by individuals under the age of 18" (§5 item 3). For Google models served through Vertex AI, OpenRouter's ZDR page says that with Safety Retention Google "may retain prompts that its safety classifiers flag, for up to 90 days, for abuse monitoring" (§3.1, read 2026-12-26) |
| `openai/gpt-6-luna` | character dialogue (the default for calls since 2026-11-11, `docs/provider-matrix/dialogue-models-2026-11-11.md`); Balade à Moscou replies. 2026-12-26: first model of the dialogue route, and first fallback on the routes of the eight varieties above | `OpenAI` (all 9 answered requests of the 2026-12-25 speed test) | Read 2026-12-26, for OpenAI as the host, as observed: "As of March 1, 2023, data sent to the OpenAI API is not used to train or improve OpenAI models (unless you explicitly opt in to share data with us)"; "By default, abuse monitoring logs are generated for all API feature usage and retained for up to 30 days, unless longer retention is required by law, or is reasonably necessary to protect our services or any third party from harm"; its endpoint table gives `/v1/chat/completions` "30 days" of abuse-monitoring retention and, for application state, "None, see below for exceptions" ([Data controls in the OpenAI platform](https://developers.openai.com/api/docs/guides/your-data), no date shown). Region: **to confirm**. That page points to a separate data-residency guide for "regional storage and processing options, eligibility, setup instructions"; the guide was not read, and the requests reach OpenAI through OpenRouter's account, not one of LangQuest's. If OpenRouter routes the model to Azure instead, Azure's terms apply: to confirm |
| `deepseek/deepseek-v4.1-flash` | fallback for dialogue, evaluation, meaning, scene planning, explanation. Updated 2026-12-26: no longer a dialogue fallback (`CALL_FALLBACKS`). It is the last fallback for scene planning, source explanation and hints, meaning assessment and learner evaluation on the global route, which the eight varieties above also take once the economy threshold is reached | not observed | Depends on which host OpenRouter picks. If DeepSeek itself: its privacy policy says "we directly collect, process and store your Personal Data in People's Republic of China" and keeps inputs "for as long as you have an account" ([DeepSeek privacy policy](https://cdn.deepseek.com/policies/en-US/deepseek-privacy-policy.html), last updated 2026-02-10, read 2026-10-20). That is the consumer policy; the API terms are to confirm. **Counsel flag: possible transfer of learner text to the PRC on fallback.** |
| `openai/whisper-large-v3` | STT, transcription alignment | not recorded (speech) | Inference host chosen by OpenRouter: **to confirm**. OpenAI's API policy applies only if OpenAI is the host. |
| `elevenlabs/scribe-v2` | STT and alignment fallback: it receives learner audio when Whisper fails. Updated 2026-12-26: for Kinyarwanda (`rw`) it is the first STT model, so it receives every take of that course (`capability/matrix.ts`). The two ElevenLabs speech models listed here on 2026-10-20 are no longer routed (last row) | not recorded | ElevenLabs' privacy policy says personal information "will be transferred to the United States for storage". It does not cover data processed through business customers, whose contracts govern ([ElevenLabs privacy policy](https://elevenlabs.io/privacy-policy), updated 2026-10-09, read 2026-10-20). Through OpenRouter, the OpenRouter–ElevenLabs terms apply: to confirm. Training on API inputs under those terms: to confirm. |
| No longer routed (updated 2026-12-26): `elevenlabs/eleven-flash-v2.5`, `elevenlabs/eleven-v3`, `microsoft/mai-voice-2.1-flash`, `hexgrad/kokoro-82m` | None today. They were speech models of the voice registry until commit `9fbfdd10` (2026-12-16) moved every voice to `google/gemini-3.8-flash-tts`. They received text to speak, never a learner recording. Their ids remain only in the price table (`packages/ai/src/openrouter/pricing.ts`) | not recorded | Their hosts and retention were "to confirm" on 2026-10-20 and were not established |

**Learner audio crosses this boundary.** STT models receive learner speech. Added 2026-12-26: so does a listening
model, which is sent the learner's takes as audio for the pronunciation report (`google/gemini-3.8-flash`, then
`google/gemini-3.5-flash-lite`; §3.1): a general model, not a speech-to-text one. Voice recordings may be personal or
biometric data. Microsoft's Speech documentation explicitly assigns notice and consent duties for biometric data to
the customer. Counsel to advise.

### 3.3 Supabase (database and Auth), self-hosted on Infra Tayoo

**Updated 2026-12-26.** The hosted database is not a Supabase cloud project. It is a self-hosted Supabase on Infra
Tayoo (`https://ops.tayoo.app`), instance `languest`, reached at `https://sb-languest.tayoo.app` (`CLAUDE.md`;
`docs/HANDOFF.md` §8, B-SUPABASE; `docs/runbooks/database.md` §6). The processor that holds learner data is therefore
whoever operates Infra Tayoo and whoever hosts its machines. Neither is named in the repository: **to confirm**
(owner; §5 item 7). Supabase, Inc. supplies the software and, by its documentation, receives nothing from a
self-hosted instance (§2 row 3).

**Code:** `packages/db`, `apps/api` (RLS-forwarded JWT plus a service client), `apps/jobs`, `apps/admin`. Added
2026-12-26: the Flutter app also talks to the instance directly. It signs in, signs up, resets a password, refreshes
and ends a session there, and reads its own `mission_progress` rows
(`apps/mobile_flutter/lib/core/backend/auth_gateway.dart`). It reads published course files from the public Storage
bucket `langquest-content` (`apps/mobile_flutter/lib/core/content/content_source.dart`).

**Data held (by table; see `docs/reference/database-diagram.md`):**

- Auth: e-mail and password hash (`auth.users`).
- Account: profile, settings and locale (`profiles`, `account_settings`).
- Learning: enrollments, mastery, reviews, mission attempts and progress, XP, streaks, daily metrics, sync events.
- Conversations: `conversation_sessions` with summaries; `conversation_turns` with learner text, `expires_at` set from
  `speech_retention`.
- Evaluator observations (`learning_observations`).
- Audio: library progress, bookmarks, download manifests.
- `media_assets` rows for opt-in recordings; the bytes go to R2, not Supabase Storage.
- Feedback and moderation incidents.
- `ai_requests`: learner `user_id`, model, cost and a redacted log.
- `audit_logs`: `ip_hash`, a hash of the client key, never the raw IP (`apps/api/src/services/context.ts`).

Added 2026-12-26:

- Auth e-mails: a new sign-up must confirm its address (`mailer_autoconfirm` off, `docs/HANDOFF.md` B-SUPABASE), so
  the instance has to pass that address to a mail service. Whether one is configured, and which: **to confirm**
  (§5 item 9).
- Tester accounts: while the app opens on a passcode, `POST /v1/tester/unlock` creates an account under a generated
  address, `tester-<uuid>@testers.langquest.app`, so a tester gives no e-mail address
  (`apps/api/src/routes/learner/tester.ts`). Wrong passcodes are counted per hashed client IP in
  `tester_passcode_failures` (migration 171).
- `ai_requests.redacted_log` now also carries an installation tag with a platform label: a hash of the account id
  for a passcode-made tester account; otherwise of a random id the app generates; without one, of the account and
  its session, or of the account alone (`apps/api/src/lib/installation.ts`, `apps/api/src/services/telemetry.ts`).
  A device block set from the Studio is an `audit_logs` entry against that tag
  (`apps/api/src/lib/device-access.ts`).
- Storage: the bucket `langquest-content` holds published course files only (`scripts/src/publish-content.ts`, the
  Studio's lesson audio). No code path writes learner data to Supabase Storage.
- The control plane of Infra Tayoo can run SQL on the instance, read its service logs (`auth`, `rest`, `db`) and
  return its keys (`docs/runbooks/database.md` §6). So whoever operates it can reach every table. What those logs
  contain and how long they are kept: **to confirm** (owner).

**Region:** not chosen yet. The project has not been created. Choose it with counsel: Supabase recommends a
specific AWS region rather than a general region grouping when there are data-residency requirements
([regions](https://supabase.com/docs/guides/platform/regions)).
Updated 2026-12-26: that was the plan for a Supabase cloud project, which was dropped. The instance exists, and where
it runs is **to confirm** (owner: country, hosting provider, data centre; §5 item 7).

### 3.4 Cloudflare

Updated 2026-12-26: four rows were added to this table, for the proxy, the Studio portal Worker, the course-audio
bucket and the Cache API. The row "R2 (`MEDIA`, S3 credentials); not enabled" still holds: the deployed API reported
`"media":"none"` on `GET /healthz` that day, so `retainRecording` stores no learner recording. The KV and Queues
bindings are commented out in `apps/api/wrangler.toml`. What exists on the Cloudflare account was not looked at.

| Service | Learner data | Code |
|---|---|---|
| Workers (API) | Every request: the bearer token (verified, then forwarded to Supabase), bodies including learner audio clips, and the client IP. The app derives `clientKey = sha256(ip \| anon-key prefix)` for rate limiting; the raw IP is not stored by LangQuest. | `apps/api/src/app.ts` |
| Workers Logs (`[observability] enabled = true`) | Structured log lines with learner text redacted; invocation metadata | `apps/api/wrangler.toml`, `middleware/logging.ts` |
| Proxy in front of the Infra Tayoo hosts (added 2026-12-26) | Learner web host `web-languest.tayoo.app`: every request for the app's static files, with the client IP and user agent. Database and Auth host `sb-languest.tayoo.app`, **if it is proxied**: every Auth and database request of the app, the Studio and the API Worker, which carries sign-in e-mail addresses and passwords, session tokens and the rows read and written. Seen from outside on 2026-12-26: the web host answered with `server: cloudflare` and `via: 1.1 Caddy`, and both names resolved to the same two addresses, inside Cloudflare's published ranges ([IPv4 ranges](https://www.cloudflare.com/ips-v4), read 2026-12-26). No request was sent to the database host. Cloudflare says that for a proxied record "the record's HTTP/HTTPS traffic will route through Cloudflare on its way between the client and the origin server" ([How Cloudflare works](https://developers.cloudflare.com/fundamentals/concepts/how-cloudflare-works/), modified 2026-04-20, read 2026-12-26). **To confirm** (owner: DNS and SSL/TLS settings of the zone `tayoo.app`): that the database host is proxied, the TLS mode, which Cloudflare account holds the zone, and that no log export is set on it | `docs/runbooks/studio-release.md` ("The existing proxied DNS record for the learner host stays in place"), `apps/admin/wrangler.toml` (routes on the zone `tayoo.app`), the root `Dockerfile` ("The CDN lets browsers keep MP3s for four hours") |
| Workers (Studio portal `langquest-studio-portal`; added 2026-12-26) | Requests for `/admin` and `/admin/*` on the learner host. "The Worker serves only HTML, JavaScript and CSS" (`docs/runbooks/studio-release.md`); the Studio's data requests go from the staff member's browser to the API Worker and the database host. No learner request is routed to it. Its `wrangler.toml` has no `[observability]` block. On 2026-12-26 `/admin` answered 200 without the `via: 1.1 Caddy` header that `/` carries, as a Worker route in front of the origin would; `docs/HANDOFF.md` still says "admin not deployed" | `apps/admin/wrangler.toml`, `docs/runbooks/studio-release.md` |
| R2 (`COURSE_AUDIO`, bucket `langquest-course-audio`; added 2026-12-26) | No learner data. Generated speech of authored course text: approved lines and narration stored by the API (keys `clips/…`, with lock markers under `pending/…`) and the game Worker's course audio (keys `natural/v1/…`). Also the Studio's batch plans and attempt markers (`studio/…`, JSON; the Studio's lesson audio itself goes to the Supabase Storage bucket, §3.3). No learner recording or upload can reach it: "Private synthetic speech only. No user recording or upload API can address this bucket" (`apps/api/src/env.ts`). Bound in `apps/api/wrangler.toml` and `apps/api/moscow-pilot/wrangler.toml`; `docs/runbooks/provisioning.md` records the bucket as provisioned on 2026-12-14 and `docs/HANDOFF.md` still says "No R2". Whether it exists on the account, and its jurisdiction: **to confirm** (owner: R2 in the dashboard) | `apps/api/src/services/course-audio.ts`, `apps/api/src/services/studio-audio-run.ts`, `apps/api/moscow-pilot/speech.mjs`, `infra/cloudflare/README.md` |
| Workers Cache API (`caches.default`; added 2026-12-26) | Published manifests (courses and audio collections), course counts and approved synthesised speech, which hold no learner data. Also one entry per answer judged right with high confidence: its key is an HMAC digest over the learner's id, the course, the expected line, the learner's answer and the model settings; its value is a confidence number, kept 24 hours. The answer text is not stored. Entries stay in the data centre that wrote them (§2 row 4) | `apps/api/src/services/{cache,verified-answers,course-audio}.ts` |
| R2 (`MEDIA`, S3 credentials); not enabled | Opt-in learner recordings (`opt_in_30_days`, `opt_in_until_deleted`; `apps/api/src/routes/speech/speech.ts`), TTS cache, course media | `apps/api/src/services/r2.ts`, `apps/jobs/src/r2.ts` |
| Workers AI, from the game Worker (binding `AI`) | The learner's recorded take (mono WAV) for transcription (`@cf/openai/whisper-large-v3-turbo`, `/voice`). Conversation context (the same messages as the OpenRouter row in §3.1) for `@cf/meta/llama-3.3-70b-instruct-fp8-fast`, only when OpenRouter gave no reply or the Worker has no key. Region and retention of Workers AI inputs: **to confirm** | `apps/api/moscow-pilot/worker.mjs` |
| KV (`RATE_LIMIT`, `IDEMPOTENCY`); not created | Rate-limit buckets keyed by hashed client key or user id. **The idempotency cache stores replayed response bodies**, which can contain learner data, for its TTL. | `apps/api/src/middleware/{rate-limit,idempotency}.ts` |

### 3.5 Microsoft Azure AI Speech (not configured)

`packages/ai/src/speech/pronunciation.ts` refuses non-WAV input ("Azure scripted assessment requires 16 kHz PCM WAV
input"). It also refuses any locale whose variety differs from the target. When configured it receives the
learner's attempt audio and the reference text. It is enabled only when both `AZURE_SPEECH_KEY` and
`AZURE_SPEECH_REGION` are set (`apps/api/src/lib/course-capabilities.ts`).
Checked 2026-12-26: B-AZURE is still open in `docs/HANDOFF.md` §8, and no Azure secret is among the Worker secrets it
records as set. The Worker's secrets were not looked at.

## 4. LangQuest's own retention (what the code sets)

| Data | Rule in code | Enforced? |
|---|---|---|
| Conversation turns (text) | `expires_at` = 24 h by default, 30 days for `opt_in_30_days`, never for `opt_in_until_deleted` (trigger `set_conversation_turn_retention`, `070_rls.sql`) | `expires_at` is set. **No purge job deleting expired turns was found** in `apps/jobs` or the migrations (gap; to confirm). |
| Learner recordings | Kept only for `opt_in_30_days` or `opt_in_until_deleted` and only when media storage exists (`retainRecording`, `speech.ts`). `none` and `session` are never stored. | Storage gating yes; 30-day deletion job: **not found** (gap). Updated 2026-12-26: nothing is stored today. The deployed API has no media store (`"media":"none"`), and the Flutter app has no control that moves `store_speech_recordings` from its default `none` |
| `RETENTION_POLICY` constants (`packages/telemetry/src/privacy.ts`) | Telemetry events 90 days; daily metrics 730; `ai_requests` 180; learner audio 30; transcripts 365; crash reports 90; audit logs 1825 | Constants only. **No scheduled purge uses them** (gap) |
| Account deletion | `DELETE /v1/me` → `delete_account` RPC deletes the learner's rows and anonymises retained ledgers (cost, audit, safety); the auth user is deleted or banned and anonymised (`apps/api/src/routes/learner/account.ts`) | Yes |
| Export | `GET /v1/me/export` (profile, enrollments, progress, summaries; raw recordings referenced by id) | Yes |
| Database backups (added 2026-12-26) | None is defined in the repository. Whether the Infra Tayoo instance is backed up, where the copies are and how long they are kept decides how long deleted data survives | **To confirm** (owner; §5 item 7) |
| Verified-answer cache (added 2026-12-26) | A keyed digest and a confidence number per answer judged right, in the Workers Cache API for 24 hours (`apps/api/src/services/verified-answers.ts`) | Yes, by the cache entry's lifetime |
| Tester passcode failures (added 2026-12-26) | One row per wrong passcode with a hash of the client IP. A right passcode deletes that client's rows and every row older than eight hours (`apps/api/src/routes/learner/tester.ts`, migration 171) | Only when a passcode is accepted; nothing deletes the rows on a schedule |

Checked again 2026-12-26 at `0ec5a6c8`: the three gaps above stand. No purge job was found in `apps/jobs` or in the
migrations (000 to 173), and none of the three `wrangler.toml` files sets a cron trigger.

## 5. Open items for counsel (R-11-11)

1. **Cross-border transfers:** US (OpenRouter, ElevenLabs, likely Supabase and Cloudflare defaults), "any country"
   (Google), and the **PRC if the DeepSeek fallback is served by DeepSeek**. Decide whether to drop the DeepSeek
   fallback or to enforce ZDR/no-training routing (`provider: { zdr: true }` is supported by the client but unused).
2. **Voice data:** learner speech goes to STT upstreams through OpenRouter. Decide whether it is biometric data in the
   target jurisdictions, and what consent is needed.
3. **Children:** a search of `apps/mobile/src`, `apps/api/src` and `packages/contracts/src` found no age gate or
   date-of-birth field. `docs/runbooks/mobile-release.md` lists the age-rating and youth-account decision as open.
   Counsel to advise before broad release (R-11-11 names children's voices).
   Checked 2026-12-26 for the app now served: `apps/mobile_flutter/lib` and `apps/api/moscow-pilot` have no age gate
   or date-of-birth field either. Google's Gemini API terms require that the service not be one "that is directed
   towards or is likely to be accessed by individuals under the age of 18"
   ([terms](https://aistudio.google.com/docs/terms), effective 2026-03-23, read 2026-12-26), and every voice LangQuest
   synthesises is a Gemini model (§3.2). Whether that clause reaches LangQuest through OpenRouter, and what applies
   when Google serves the model through Vertex AI: counsel to advise.
4. **DPAs and sub-processor lists** to execute or review: OpenRouter, Supabase, Cloudflare, plus the upstreams that
   OpenRouter's terms make sub-processors.
5. **Retention promises vs. enforcement:** §4 lists constants with no purge job. Do not publish retention periods
   until the jobs exist.
6. **Account settings to confirm on the dashboards** (owner): OpenRouter privacy settings (prompt logging off,
   training opt-out, ZDR); Supabase region; R2 jurisdiction at bucket creation (immutable afterwards).
7. **Self-hosted database (added 2026-12-26).** The database moved from a planned Supabase cloud project to a
   self-hosted Supabase on Infra Tayoo, which also builds and serves the learner web app (§2 row 3, §3.3). "Supabase"
   in items 1, 4 and 6 now stands for the four questions below. The repository answers none of them: owner to supply
   the facts, counsel to draw the conclusions.
   - **Who the processor is.** Not Supabase, Inc., which supplies the software and says a self-hosted instance sends
     it nothing. It is whoever operates Infra Tayoo (`ops.tayoo.app`) and whoever supplies its machines. The control
     plane runs SQL on the instance, reads its service logs and gives out its service keys (§3.3), so its operator
     can reach everything the instance holds. Owner to name both parties; counsel to say which of them is a
     processor and which a sub-processor. If the owner operates Infra Tayoo personally, only the hosting provider is
     a third party: owner to say.
   - **Where it is hosted.** The country, the hosting provider and the data centre of the instance, and of anything
     it copies data to. This replaces the "Supabase region" of item 6 and the "likely Supabase" of item 1.
   - **Backups.** Whether the instance is backed up, where the copies are, for how long, who can read them, and
     whether a deleted account leaves them. Supabase's managed backups do not exist here: its documentation puts
     "Backups and disaster recovery" among the things "you are responsible for" when self-hosting. A deletion promise
     (`DELETE /v1/me`, §4) holds only as far as the backup retention allows.
   - **Which agreement covers it.** Supabase's privacy notice and DPA speak of data submitted through Supabase's own
     service, and a self-hosted instance sends Supabase nothing (§2 row 3). If counsel agrees that they do not apply,
     "Supabase" leaves the list of item 4. What has to be executed or reviewed in its place is the agreement between
     the owner and the operator of Infra Tayoo, with the hosting provider's data-processing terms under it. If there
     is none, counsel to say what is needed.
8. **Cloudflare in front of the instance (added 2026-12-26).** The learner web host is served through Cloudflare's
   proxy, and the database and Auth host resolves to Cloudflare addresses too (§3.4). If that host is proxied, every
   sign-in and every database request passes through Cloudflare, which the 2026-10-20 inventory did not count. Owner
   to confirm on the Cloudflare dashboard: the proxy status and TLS mode of both records, which account holds the
   zone `tayoo.app`, that no log export is set on it, and whether the bucket `langquest-course-audio` exists and in
   which jurisdiction. Counsel to read Cloudflare's terms for the proxy as well as for Workers (item 4).
9. **Who sends the Auth e-mails (added 2026-12-26).** A sign-up on the instance needs an e-mail confirmation, and a
   password reset is an e-mail too. Whichever mail service the instance uses receives the learner's address each
   time. The repository does not say which one, or that one is configured: `docs/HANDOFF.md` notes "Not checked here:
   that SMTP actually sends". Owner to name it from the instance's Auth SMTP settings. It then joins §2 as a
   processor.
10. **Voice sent to a listening model (added 2026-12-26; extends item 2).** For the pronunciation report the learner's
    recordings go to a general multimodal model (`google/gemini-3.8-flash`, §3.1 and §3.2), not only to
    speech-to-text models, and without the pseudonym that the text calls carry. The consent and biometric questions
    of item 2 apply to it; counsel to read the age clause of Google's terms (item 3) with it.
11. **Upstreams and OpenRouter settings (added 2026-12-26; extends items 1 and 6).** The first dialogue model is now
    `openai/gpt-6-luna`, observed served by OpenAI: add OpenAI to the transfers of item 1, region to confirm (§3.2).
    DeepSeek is no longer a dialogue fallback. It is still the last fallback of four text tasks, among them meaning
    assessment and learner evaluation, which carry the learner's words, so the PRC question of item 1 stands.
    OpenRouter's ZDR setting now comes with a Safety Retention choice (§3.1): owner to read it with the other privacy
    settings of item 6. Owner also to confirm that no `ai_model_profiles` row is enabled on the instance, since an
    enabled row replaces the route of its task in §3.2 (§1). OpenRouter's site lists a Data Processing Agreement
    "Last Updated: December 2, 2026", the date its privacy policy now shows (seen in a web search on 2026-12-26; the
    document was not read): counsel to take that version for item 4.
12. **A second web origin for the game (added 2026-12-26).** Besides the learner web host, the game Worker accepts
    browser requests from the origin set as `PILOT_ORIGIN` in `apps/api/moscow-pilot/wrangler.toml`, a preview site
    on a `chatgpt.site` host. Who serves that site is not in the repository. If guests still use it, its host
    receives their requests as Infra Tayoo does for the main app, and the game Worker their words and voice (§3.1,
    §3.4). Owner to confirm whether it is still in use, and to name its host or remove the origin.

## 6. Learner-facing disclosure: still to build

Not built in this change: `apps/mobile` is owned by another session, and learner-facing designs need owner approval
first (`docs/HANDOFF.md` §4). The screen or privacy-notice section needs:

- a plain list of the processors in §2 rows 1–5 (and the upstream families in §3.2), what each receives and why;
- regions and retention **only where §2 and §3 cite a verified source**; "to confirm" items stay out until confirmed;
- the learner's own controls: speech retention choice (`privacy_options.store_speech_recordings`: `none`, `session`,
  `opt_in_30_days`, `opt_in_until_deleted`), export (`GET /v1/me/export`) and deletion (`DELETE /v1/me`);
- the honesty rules: no numeric pronunciation score without an acoustic assessor (ADR-006); no paywall.

The store-listing prerequisites already call for "the §11 provider disclosure (third-party AI processors, regions,
retention)" (`docs/runbooks/mobile-release.md` §4).

Updated 2026-12-26: the learner app is now the Flutter app (`apps/mobile_flutter`), and it has no screen listing the
processors either. Its notices name LangQuest only: "Uses LangQuest’s AI. Your recordings aren’t kept." before a call,
and "Send these recordings together to LangQuest for AI feedback on each phrase." before the Accent Lab sends its
recordings (`apps/mobile_flutter/lib/l10n/app_en.arb`). The microphone notice of Balade à Moscou, in the mode that
talks to the game Worker, is the only one that names providers: Cloudflare for the transcription and Gemini through
OpenRouter for the spoken lines (`apps/mobile_flutter/lib/features/games/moscow/conversation.dart`). It does not say
that the learner's words go through OpenRouter to the model that writes the reply (§3.1). The account screen offers
the export and the deletion. The app has no control for the speech-retention choice: it only reads the setting, whose
default is `none`. In the list above, row 3 is now the operator and host of Infra Tayoo, not Supabase.

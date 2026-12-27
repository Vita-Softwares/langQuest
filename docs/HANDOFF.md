# LangQuest handoff

- **Date:** 2026-10-20 (first written 00:46; refreshed about 07:00 after the device QA pass and the owner-free backlog rounds)
- **Pinned to:** commit `c4c27f8` on `master`, clean working tree at the time of writing (the Device QA session may add commits; check `git log`)
- **Audience:** a new Claude Code session with no memory of earlier conversations
- **Rule for this file:** every fact here was checked against repo files or command output on 2026-10-20. Items marked **UNVERIFIED** were not. Cells marked **session output** come from 2026-10-20 command runs whose output is not saved in the repo.

---

## 1. Start here

Paste this into a new session:

```text
You are continuing work on LangQuest, at /Volumes/SSD-1tb/LangQuest. LangQuest is a free,
conversation-first, AI-native language-learning product. It is a pnpm/Turbo monorepo:
an Expo learner app, a Next.js admin "Studio", a Cloudflare Worker API, a Node jobs runner,
and Supabase Postgres. The spec is docs/MASTER_SPEC.md. Progress is tracked in
docs/requirements-traceability.md.

Read docs/HANDOFF.md first, then docs/CONVENTIONS.md (§8 especially).

Current state:
- The standing goal is the spec's primary directive (docs/MASTER_SPEC.md line 10): build the
  complete product, phases 0-12, with the traceability file as the progress record.
- 0b03e6e was the last design batch (Melo chameleon, C2 clay cast, Night Market applied). The
  Device QA session (id local_221a7079-824a-4337-bd0f-6b575648219b) then ran the first iOS
  simulator pass and committed 886e0e6 and bfc41fd. b9de208, 56bdc42 and c4c27f8 landed the
  owner-free backlog (admin writes through the Worker, speech honesty, server-authoritative
  mission credit, conversation guard, editorial integrity, benchmark jobs, skills seed, docs).
  Verified: 14/14 typecheck, 2,245 tests passed against the local stack, 0 failed.
- The QA session shares this checkout and branch and still runs Metro on :8081, wrangler dev on
  :8787 and the Docker stack. It is waiting for the owner to pick a learning-curve declination
  (design/explorations/learning/index.html). Read HANDOFF §3 before touching any of it.
- The owner's newest direction: lessons teach before they test, exercise screens fit the phone,
  Home stays minimal, and a Learn section comes before Missions/Parler. New flows go to the owner
  as declinations first.
- Hosted (sources in HANDOFF §2 and §8): the API Worker, configured for the Infra Tayoo instance
  languest (self-hosted Supabase), the Balade à Moscou game Worker and the learner web app are
  live. Read on 2026-12-27 with the owner's go-ahead (docs/evidence/hosted-state-2026-12-27.md):
  R2 is enabled and holds the private bucket for generated course audio, the media buckets are
  not created, and the instance has migrations 000-173 and its owner (super_admin) role. The
  runbooks record a live admin portal at /admin; that was not looked at. The media buckets
  (B-R2) and the full Studio CMS are still owner actions. The local stack is for development.
- The build sessions ran in "ultracode" mode: the Workflow tool for every substantive task, with
  adversarial verification. Runs cut off by usage limits were resumed with resumeFromRunId.
  Keep that mode unless the owner turns it off.

Hard rules:
- Never delete anything you did not create in this session without first warning and getting a
  clear yes. Never pause or delete the owner's other Supabase projects.
- Get explicit confirmation before anything that costs money: paid plans, new R2 buckets or
  storage (R2 itself is already enabled, read 2026-12-27; until then this rule said "enabling
  R2"), Azure, or OpenRouter spend (keep LANGQUEST_LIVE_TESTS unset). The local Worker on :8787
  uses the live OpenRouter key: conversation, voice and pronunciation calls through it cost money.
- Secrets never go into client bundles, chat output, logs or commits. Refer to env vars by NAME only.
  The root .env also holds live account credentials (SUPABASE_ACCESS_TOKEN, the Cloudflare Global
  key): use none of them without the owner's go-ahead.
- Do not follow the README "Quick start" or copy any .env.example: all four env files exist and
  hold live keys. Never recreate or overwrite them.
- The QA session shares this checkout: stage explicit paths only; never git add -A, commit -a,
  stash, restore, reset --hard or clean. Leave apps/mobile native, ports 8081/8787 and the
  Docker stack alone until it is finished.
- Commit locally only. There is no remote, and you must never push unless asked. End commit
  messages with a Co-Authored-By trailer for the Claude model you are.
- Visible means usable: no "coming soon" or "not available" UI. Hidden work goes in
  docs/UPCOMING_FEATURES.md, and course gaps are disclosed before enrollment.
- Pronunciation honesty (ADR-006): show a numeric score only from an acoustic assessor.
- Show new design directions to the owner as declinations for approval before building them.
- Use only the local test accounts (LOCAL_* in the root .env) in any browser or form.

If the owner has not named a next step, ask which item from docs/HANDOFF.md §9 to take.
```

---

## 2. Snapshot (what is done and verified)

| Area | State | Evidence |
|---|---|---|
| History | 25 commits, all on `master`, no remote (`git remote -v` is empty). HEAD `c4c27f8` (owner-free backlog rounds `b9de208`, `56bdc42`, `c4c27f8`, 2026-10-20). Device QA commits `886e0e6` and `bfc41fd`. `0b03e6e` was the last design batch | `git log --oneline` |
| Typecheck / lint | 14/14 packages typecheck. Lint 14/14, 1 known warning (`scripts/src/seed-curriculum.ts` `seedTitle` unused) | integration run before `c4de208` (commit message, traceability header) |
| Full test suite | **2,245 passed, 6 live-only skipped, 0 failed** (231 files) with `LANGQUEST_REQUIRE_LOCAL_STACK=1 LANGQUEST_REQUIRE_STACK=1 pnpm -r --workspace-concurrency=1 test`. pgTAP 6 files / 271 tests. Admin `next build` and mobile `export:web` pass. Earlier baselines 2,184, 2,076, 1,706 | `docs/evidence/test-run-2026-10-20.md` (all four 2026-10-20 runs, row counts, leftovers) |
| Traceability (763 rows, recount = header) | 440 implemented_tested, 248 in_progress, 57 blocked, 18 not_started | `docs/requirements-traceability.md`, awk recount in §9 |
| Admin | All Studio writes go through Worker `/v1/admin/*` routes. The only Next handlers left are `app/api/auth/signout` and `app/api/locale`. 57 direct reads remain under the staff JWT and RLS | `packages/contracts/src/api/admin-studio.ts`, `apps/api/src/routes/admin/{editorial,jobs,users,model-test}.ts`, `docs/runbooks/admin-manual.md` §0 |
| API docs | Generated OpenAPI 3.1: 92 paths, 108 operations. Regenerate with `pnpm --filter @langquest/scripts exec tsx src/generate-openapi.ts` (`--check` in CI style) | `docs/api/README.md`, `docs/api/openapi.json` |
| Speech honesty | STT results carry a speech-detection verdict (no_speech_prob, logprob, curated Whisper silence hallucinations). No-speech attempts are never graded "understood" and earn no XP or skill credit. Caller-supplied audio URLs are refused (422) on transcribe, pronunciation and conversation turns | `packages/ai/src/speech/*`, `apps/api/src/__tests__/unit/speech-honesty*.test.ts` |
| Conversation speed | Built 2026-12-25, deployed 2026-12-26 from `master` `58544aff` at the owner's request, then again that evening from `master` `98ec3473` with the lighter voice (end of this row). The API alone was deployed a third time that evening, from `master` `be2fdad7`, for the voice's recorded cost (next row). Live now: `langquest-api` version `9d17979e-acce-4054-a770-e2b15af6c041` (before it `d415ad9d-574f-4fcc-9dc3-64b794d2d031`, the lighter voice's deploy; before that `62fab2dc-8a98-4ef5-9244-141911351a5a`, the morning's deploy; before that `3f6a3531-5c49-4154-b922-6fd3c0b336c4`) and `langquest-moscow-pilot` version `e0d1243c-4f33-428b-9336-c904224dc6cf` (before it `44b997d7-c7a5-43f0-829d-dabb5a8269ff`; before that `764ed398-c070-4f02-8187-c3ec8d865191`); from `apps/api`, `npx wrangler rollback <version id> --env production` (the API) or `npx wrangler rollback <version id> --config moscow-pilot/wrangler.toml` (the game) returns a Worker to an earlier version, each on its own. The API's last two deploys were made from `apps/api` with `npx wrangler deploy --env production --minify --tag master-<short sha> --message "…"`: the live code is byte for byte that build of `master` (compared for `d415ad9d` and `9d17979e`), which a build without `--minify` is not. Call replies and hints ask for no hidden thinking where the model accepts it. A turn asked with `stream: true` is answered text first (what was heard, the line, the recorded turn, then its voice) and the Flutter app shows it that way; an older server still answers the JSON body. Balade à Moscou asks OpenRouter first, with Workers AI as the safety net. Measured without voice: the line is ready in about 0.5 s instead of 2.2 s. Seen in Chromium against a stand-in server. On the deployed Workers only free checks were run after each deploy (health, refusals without a sign-in, origin rules, same settings and secrets as before, no error counted, the live code is the build of `master`): a signed-in call and a conversation in the game are still to be tried there. Voice timed 2026-12-26 (24 requests, $0.012684). Four tries each of one short line: the current voice's clip is whole after 2.6–2.8 s, the lighter voice's after 1.0–1.2 s. One try of a reply of 171 characters: 4.3 s against 2.5 s. Transcription takes 0.4–0.9 s on either Whisper model. **The lighter voice for live replies is built and deployed (2026-12-26, on the owner's word after they received clips of both models)**: a call reply or opening line that no script holds, and a resident's reply in the game, ask `google/gemini-3.8-flash-lite-tts` first, once, with the current model as the safety net; every stored or shared clip keeps the current model. Five of the six voice names it can ask have answered on the lighter model (`Orus`, `Aoede`, `Puck` and `Charon` that day, `Kore` in October and November); `Sulafat` was not tried. Nobody has yet heard it in a real call or in the game on the deployed Workers | `docs/provider-matrix/reply-speed-2026-12-25.md`, `apps/api/src/__tests__/unit/conversation-stream.test.ts`, `apps/mobile_flutter/test/call_session_test.dart`, `apps/api/moscow-pilot/worker.test.mjs`, `packages/ai/src/speech/speech.test.ts` |
| Voice cost in the ledger | Built, merged and deployed 2026-12-26 on the owner's word (`master` `be2fdad7`, `langquest-api` version `9d17979e-acce-4054-a770-e2b15af6c041` at 21:12 UTC; the game's Worker does not use this code). A call's voice is written to `ai_requests` at what it is billed: the characters of its text plus its sound in whole audio tokens (Gemini speech, 25 a second), measured from the clip that came back. It was the text alone, about a twentieth of the bill. Checked against fourteen clips OpenRouter billed that day (recorded 0.4 to 3.7% above each), with no request sent. The per-learner monthly AI budget sums that ledger: with the before and after figures for a month of calls, the owner decided that the limits stay at $5 (economy route) and $10 (rest). Neither `AI_LEARNER_SOFT_USD` nor `AI_LEARNER_CAP_USD` is set on the deployed Worker, so those defaults are in force. On the deployed API only free checks were run (the same answers as before on health, on refusals without a sign-in and on origin rules, the same settings and secrets, no error counted, the live code is byte for byte the `--minify` build of `master`). No call was made between the deploy and these notes: a ledger row of a real call's voice at the new figure is still to be seen. Rows written before the deploy are not rewritten | `docs/provider-matrix/provider-setup-and-cost.md` §3.1, `packages/ai/src/openrouter/speech-cost.test.ts` |
| Moscow missions | Rewritten 2026-12-26 and published on the owner's word of 2026-12-27 with https://github.com/Vita-Softwares/langQuest/pull/66: the Moscow Worker is deployed first, then the pull request is merged, which puts the app live. Read on `master`, both are done. The owner found the missions of « Balade à Moscou » hard to follow. All 360 are now small stories told whole in one entry (`stories.dart` explains the parts): who needs what, listen and show it was understood, the player's own answer, what the resident makes of it. In between, 150 have a real errand on the street (48 of 72 in A1, 9 of 72 in C1) and 14 a word game of their own; 196 are a conversation only. The stock mini-games (`scenes.dart`) and the old texts are gone from the tree and stay in the Git history. Numbers, residents, rewards and saves are unchanged. **The 3D street had been broken since #57**: entering Étangs propres, where the game starts, stopped it on an error and the flat drawing took over for the rest of the visit, without a word. It is repaired, says so in the console, and `city.test.js` builds every district in the CI. **A mission line that the Moscow Worker does not know is silent**: after any change to `city.json`, deploy it on the owner's word, before the merge when no line is removed (from `apps/api`, `pnpm exec wrangler deploy --minify --keep-vars --config moscow-pilot/wrangler.toml`). To check it for free, ask `/course-audio` for a new line without signing in, with the live app's origin: 200 (already voiced) or 401 means known, 403 unknown. This time 952 lines are new and none is gone; each is voiced once, on first listen, under $0.50 in all. The version before them is `e0d1243c-4f33-428b-9336-c904224dc6cf`. The new Russian was written by the AI and reread in full by three separate AI reviewers, not by a native speaker. Played in a browser with a stand-in server, one mission of each kind; not on the live site, nor on a real phone | `apps/mobile_flutter/tool/moscow/README.md` › Missions, `test/moscow_stories_test.dart`, `test/moscow_playthrough_test.dart` |
| Design | M3 Melo (17 states), C2 cast (97 characters), U2 Night Market tokens, calm density, app icon. Home is minimal and lesson steps fit the screen (`bfc41fd`) | commits `46feda5`, `0b03e6e`, `bfc41fd` |
| Locales | en and fr complete (1,571 keys). es and ru partial (12.22%) | `packages/locales/src/catalogs/coverage.json` |
| Local DB | 30 course_tracks, 97 characters, 203 missions (21 published), 62 skills (en/fr names), 2 auth users (`LOCAL_*`), one `super_admin`, the learner's arabic-moroccan/fr enrollment. `seed-curriculum -- --apply` was re-run 2026-10-20 | read-only psql after the integration run |
| Content | 4 flagship draft chapters published with disclosure (Darija fr/en, es-ES en, ja en, en fr/ru). Nothing is native-reviewed | `scripts/src/seed-curriculum.ts` |
| Device | First iOS simulator pass done on iPhone 17 / iOS 27.0 (dev client, local stack, real Nadia conversation for $0.037). Android, a physical iPhone, background/lock-screen audio and Maestro flows are not run | `docs/evidence/device-qa-2026-10-19.md`, `docs/provider-matrix/mobile-audio-qa.md`, `device-ios-*` screenshots |
| Hosted | Worker `langquest-api.langquest-nsh.workers.dev` is configured for the Infra Tayoo instance (`/healthz` 200 on 2026-11-10; AI secrets set 2026-11-11, §8 Worker secrets). Hosted Supabase is self-hosted on Infra Tayoo, instance `languest` (https://sb-languest.tayoo.app): migrations 000–161 applied and curriculum seeded 2026-11-10 (4 published flagship drafts), no `super_admin` on 2026-11-10 (`database.md` §6) and 0 `user_roles` rows on 2026-11-11 (§8 B-ADMIN). **Read 2026-12-27 with the owner's go-ahead: migrations 000–173 applied (all 21 of the repository) and one `super_admin`, granted 2026-12-13 at 23:22 UTC, the only row of `user_roles`** (`docs/evidence/hosted-state-2026-12-27.md`). No EAS build. **R2 and the admin as the repository records them on 2026-12-26. That note was written from the repository alone; what was read on the account and the instance the day after is in bold at the end of this cell.** (From 2026-10-20 until that day this row said that there was no R2 and "admin not deployed".) Course audio: the provisioning runbook records the private R2 bucket `langquest-course-audio` as provisioned on 2026-12-14 for generated course clips. `langquest-api` and `langquest-moscow-pilot` bind it as `COURSE_AUDIO`, the only bucket either binds, and were both deployed on 2026-12-26 from `master`, which carries those bindings (row "Conversation speed"). Added 2026-12-27, on merging `master`: the game Worker has been deployed again since, for the Moscow missions (row "Moscow missions"), and `apps/api/moscow-pilot/wrangler.toml` has not changed since 2026-12-16. The checks after the deploys of 2026-12-26 are recorded in the rows "Conversation speed" and "Voice cost in the ledger" without a word on R2 or the portal. Outside the files, the description of https://github.com/Vita-Softwares/langQuest/pull/65 gives the API's bindings as they were read that day, before and after the deploy of `be2fdad7`: 13, "six plain variables with the same values, the audio bucket, six secrets". It names neither the bucket nor the secrets; `apps/api/wrangler.toml` declares six variables and that one bucket for production. The bucket takes no learner upload. Media: no file records the buckets `langquest-media` and `langquest-public` as created or an `R2_*` secret as set on the Worker (§8 Worker secrets names none), and the `MEDIA` binding is still commented out, so uploads, playback URLs and offline downloads stay behind B-R2 (§8). Admin portal: the Studio release runbook (added by commit `e6dc10be`, 2026-12-14 04:30 UTC; it carries no date of its own) describes a "live admin portal" at https://web-languest.tayoo.app/admin, served by the Worker `langquest-studio-portal` on that host's `/admin` routes. No file records when it was deployed or which version is live. The full editorial CMS is a separate Next.js build that no file records as deployed (§8 Admin deploy). The same runbook says "The live project already has an owner", which is later than both dates above. **Read 2026-12-27 with the owner's go-ahead (same note): R2 is enabled; the account's bucket list holds `langquest-course-audio` (created 2026-12-14 at 02:36 UTC) and one other bucket that no file of this repository names, and neither `langquest-media` nor `langquest-public`; the owner's role is in place (above).** Not looked at, so still for the owner to confirm: the portal's Worker and its routes, the Auth return URL the portal needs (§8 Admin deploy), any `R2_*` secret on the deployed Worker, and what the buckets hold. Until 2026-12-27 this cell ended by asking the owner to confirm the bucket and the owner's role | `docs/evidence/hosted-state-2026-12-27.md` (what was read on 2026-12-27); §8; `docs/runbooks/provisioning.md` (row "Cloudflare R2", deploy order step 3); `docs/runbooks/studio-release.md`; `apps/api/wrangler.toml`, `apps/api/moscow-pilot/wrangler.toml`, `apps/admin/wrangler.toml`; the description of https://github.com/Vita-Softwares/langQuest/pull/65 |
| CI | `.github/workflows/ci.yml` runs on every PR and on pushes to `master`: verify (typecheck, lint, unit tests at turbo `--concurrency=2`), database (local Supabase stack; stack-bound suites must run, `LANGQUEST_REQUIRE_LOCAL_STACK=1`), flutter, web-image, secret scan. First runs: 2026-11-10 on alexHonore/langQuest#1 (verify, database and secret scan green at `cd1ebbc`) | §11 |

---

## 3. In-flight work

**Device QA session** ("Device QA: iOS Simulator dev build of the mobile app", id `local_221a7079-824a-4337-bd0f-6b575648219b`). It shares **this checkout and branch**.
- **Done:** `886e0e6` (iOS 27 UIScene config plugin, so the app launches) and `bfc41fd` (fit-to-screen lessons, minimal Home, Hermes Intl polyfills, a settings data-loss fix in contracts `patchOf`, a11y fixes, focus refetch, evidence doc and screenshots).
- **Waiting on the owner:** its last question was "Which learning-curve options should I build?". The declinations are in `design/explorations/learning/index.html` (L1-L3 lesson flows × N1-N3 navigation, including the Learn section). It suggested **L1 + L3 inside N2**. Nothing is built yet. The owner answers in that session; do not build any of it elsewhere without the owner's pick.
- **Still running (as of 2026-10-20 ~07:00):** its Metro (`expo start --dev-client`, :8081), `wrangler dev` (:8787, restarted by that session at 06:02), the simulator log stream, and the Docker stack. Leave them alone; do not stop, restart or kill them.
- It proposed a separate session for the Whisper "understood on silence" defect. The server side of that is now fixed (`b9de208`, `56bdc42`). Only the mobile half remains (send `recording.peakLevelDb`, §9).

**Owner direction from the device walkthrough** (memory note `feedback-teach-before-test`, 2026-10-20):
- Lessons teach before they test: an immersive moment comes first (animation, the character speaking, a short audio mini-lesson), then practice, on a real learning curve.
- Lesson and exercise screens fit the phone with no scrolling or overflow (done in `bfc41fd`).
- Home is minimal: no greeting heading, no coverage chip, no quick-speak (done in `bfc41fd`).
- A **Learn** section (audio, text, lessons, mini-games) comes before Missions and Parler, which stay. This is the pending declination choice above.

**Before you touch mobile, the local stack, :8081 or :8787:**
1. Read the QA session's latest result (desktop session tools such as `get_session`/`list_events` with the id above, if your session has them) or ask the owner. Never stop, archive, clear or message the QA session, and never kill its processes.
2. Run read-only checks:
   ```bash
   git -C /Volumes/SSD-1tb/LangQuest status --short
   git -C /Volumes/SSD-1tb/LangQuest log --oneline -5
   ps aux | grep -E 'expo (run:ios|start)|xcodebuild|wrangler|workerd|pod install|simctl' | grep -v grep
   lsof -nP -iTCP -sTCP:LISTEN | grep -E ':(8081|8787|54321|54322)\b'
   ```
3. The shared `wrangler dev` hot-reloads `apps/api` **and the packages it imports** on every save. A half-written edit in `packages/contracts` crashed it once on 2026-10-20 ("UuidSchema is not defined"). Write complete files, register routes last, and typecheck right after each change.
4. While its processes run, do not run expo, pod, xcodebuild, simctl, `supabase start/stop/reset`, a Docker restart or screenshot captures. Stack-bound suites and seeds were run on 2026-10-20 while that session was idle; they clean up their users, but see §11 for the rows they leave.
5. `apps/mobile/ios/` is generated (CNG) and gitignored: never hand-edit or commit it. The `ios`/`android` scripts now run `expo run:*` (Expo CLI rewrote them, committed in `886e0e6`); whether to keep that is the owner's call.

---

## 4. Hard rules (the owner's standing rules)

| Rule | What it means in practice |
|---|---|
| No deletes without warning | Do not delete anything you did not create in the same session (files, rows, projects, workflows) until you have warned and got a clear yes. **Never pause or delete the Supabase projects "MAA" or "Tayoo's Project".** Freeing a slot is the owner's call. |
| Confirm before any cost | Get explicit confirmation before Supabase Pro ($25/mo), anything that adds R2 cost (creating the media buckets or storing media in them: R2 is billed past its free allowance; R2 itself is already enabled on the account, read 2026-12-27, `docs/evidence/hosted-state-2026-12-27.md`, and until then this item read "enabling R2 (needs a payment method)"), Workers Paid/Queues ($5/mo), Azure Speech, or any OpenRouter spend (content factory, fixture suites, benchmarks, `LANGQUEST_LIVE_TESTS=1`). The OpenRouter key has a $50/month budget (`docs/provider-matrix/provider-setup-and-cost.md`). **The local Worker on :8787 is not a sandbox**: `apps/api/.dev.vars` carries the live `OPENROUTER_API_KEY`, so every conversation session, voice turn or pronunciation check sent through it (simulator, web app, curl or a capture script) is a real call. The 2026-10-19 journey made 4 calls for $0.0317 (`docs/evidence/conversation-journey-2026-10-19.md`). Get the owner's OK before driving those flows and record the spend from `ai_requests` in the evidence file. API unit tests use a fake reasoner (`apps/api/src/__tests__/harness.ts:234`) and spend nothing. |
| Secrets | Secrets go only in the gitignored env files. Browser and mobile bundles get only the Supabase URL, the anon key and the API base (CONVENTIONS §1). Never print values in chat or logs. Never commit them. CI greps for `sk-or-v1-`, `sbp_`, `AKIA`, `re_`. |
| Local commits only | There is no remote. Never push unless asked. Commit messages end with `Co-Authored-By: <Claude model> <noreply@anthropic.com>`. The build sessions committed each finished, verified batch locally as part of the owner's "build the spec" request. Commit with an explicit pathspec (`git commit -m … -- <paths>`) so nothing another session staged rides along. |
| Shared checkout | The QA session uses this same checkout and branch. Stage only the paths you changed (`git add <path>…`). Never run `git add -A`/`git add .`, `git commit -a`, `git stash`, `git checkout -- …`/`git restore`, `git reset --hard` or `git clean`: they would sweep in, hide or delete the QA session's uncommitted fixes, its screenshots and the untracked `docs/HANDOFF.md`. Run `git status --short` before every commit and leave files you did not change alone. |
| Visible means usable (CONVENTIONS §8) | No "not available", "coming soon" or disabled placeholders. Hidden features are listed in `docs/UPCOMING_FEATURES.md` with their unlock condition. Course gaps are disclosed in the enrollment-wizard disclaimer, then hidden (mobile tabs use `href: null`). |
| Pronunciation honesty (ADR-006) | Only `acoustic-assessor` mode may carry `numericScore`. Every other mode goes through `referenceComparisonAssessment()` (score `null`, confidence `limited`). Never put an LLM in charge of a score. Never fall back across a variety boundary (no ary->arb, yue->cmn, ht->fr). |
| Design declinations first | The approved direction is M3/C2/U2 (2026-10-19), but the owner said UI/UX may still change. Show any new learner-facing design or direction as declinations and get approval before building it. |
| Test accounts only | In browsers and forms use only `LOCAL_ADMIN_*` / `LOCAL_LEARNER_*` (root `.env`). Lesson learned: a browser sign-up once autofilled the owner's real email into the local DB, and it had to be removed. |
| Free to learners | No paywalls, credits or usage meters (CONVENTIONS §6). Rate limits are abuse guards for operators only. |

---

## 5. Run it locally

**Do NOT follow the README "Quick start" or the `docs/runbooks/developer-setup.md` §2 copy block in this checkout.**
- `cp .env.example .env` and `cp apps/api/.dev.vars.example apps/api/.dev.vars` overwrite the live gitignored env files. The root `.env` holds the owner's provider keys and the repo's only copy of the `LOCAL_*` test credentials (they appear in no other repo file), and `.dev.vars` feeds the running wrangler dev.
- `pnpm supabase db reset` wipes the local DB the QA session is using, and `pnpm test` (turbo, parallel) writes to it.
- All four env files already exist: never recreate or overwrite them. If one is damaged, stop and ask the owner (per the earlier sessions' memory note, the root `.env` mirrors the owner's own credentials file outside the repo; do not go looking for it).
- The commands below are for a fresh machine. While §3's probe shows the QA session's processes, skip `pnpm install`, `local:start`, `seed-* -- --apply`, `pnpm dev:api` and `mobile web`.

**Toolchain:** Node >=22 (local v24.12.0), pnpm 10.26.1 (`packageManager`), Docker Desktop, ffmpeg/ffprobe, bzip2. The Supabase CLI is **not global**: always use `pnpm supabase …` (pinned 2.121.0). Maestro is not installed.

```bash
pnpm install                                   # CI uses --frozen-lockfile
pnpm --filter @langquest/db local:start        # supabase start -x realtime,storage-api,imgproxy,edge-runtime,logflare,vector,supavisor
pnpm --filter @langquest/scripts seed-languages
pnpm --filter @langquest/scripts seed-curriculum -- --dry-run   # then -- --apply (writes the local DB)
pnpm dev:api                                   # wrangler dev -> http://localhost:8787 (GET /healthz)
pnpm dev:admin                                 # next dev -> http://localhost:3000
pnpm --filter @langquest/mobile web            # expo start --web (launch.json "mobile-web" uses --port 8081)
pnpm --filter @langquest/mobile export:web     # static web build -> apps/mobile/dist
```

Native dev build: `cd apps/mobile && npx expo run:ios`. Do not run it while the QA session is active (§3): it regenerates `apps/mobile/ios`. Native work needs `expo-dev-client` and bundle id `org.langquest.app`. Use `npx expo install` to add dependencies and `npx eas-cli@latest` for EAS.

Jobs: `pnpm dev:jobs`. It does **not** auto-detect the stack: `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` must be exported in the shell, and they are empty in the root `.env`.

| Port | Service |
|---|---|
| 54321 | Supabase API (Kong) |
| 54322 | Postgres (local default credentials, `docs/runbooks/database.md`) |
| 54323 | Studio (enabled in `supabase/config.toml` and not in the `-x` list, but not running in the current stack) |
| 54324 | Mailpit/inbucket |
| 8787 | API Worker (`wrangler dev`); held by the QA session while it runs |
| 3000 / 3100 / 3011 | admin dev / admin Playwright / admin prod build for captures |
| 8081 | Metro. Held by the QA session's `expo start --dev-client --port 8081` while it runs (observed 2026-10-20), so do not start Expo web on 8081 then (use `--port 8082`) |
| 8911 | design gallery (`.claude/launch.json` "gallery") |
| 8921 / 8922 | SPA capture server (after / baseline) |

**Env files (gitignored, names only):**

| File | Read by | Key names |
|---|---|---|
| `.env` (root) | jobs, scripts, db seed | `OPENROUTER_API_KEY` (live, so never set `LANGQUEST_LIVE_TESTS`), `LOCAL_ADMIN_EMAIL/PASSWORD`, `LOCAL_LEARNER_EMAIL/PASSWORD`. `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY`, `SUPABASE_PROJECT_REF` and the `R2_*` keys are empty. Unused provider keys: Gemini, AWS, Twilio, Hostinger, Resend. **Live account credentials:** `SUPABASE_ACCESS_TOKEN` (set) is a management token for the owner's Supabase org (the one holding "MAA" and "Tayoo's Project"); the CLI accepts it in place of `supabase login` (`database.md` §6), so `pnpm supabase projects …`, `pnpm supabase link` and `pnpm --filter @langquest/db migrate` (`supabase db push`) would act on real projects. `CLOUDFLARE_API_KEY` + `CLOUDFLARE_EMAIL` + `CLOUDFLARE_ACCOUNT_ID` form the account's Global API key, which can `wrangler deploy` over the live Worker. Without the owner's explicit go-ahead use none of them, and no hosted Supabase/Cloudflare/Vercel connector either. The repo is not linked (`supabase/.temp` has no `project-ref`): keep it that way. |
| `apps/api/.dev.vars` | wrangler dev | `SUPABASE_URL` (local), `SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY`, `SUPABASE_JWT_SECRET`, `OPENROUTER_API_KEY` (live), `AI_SESSION_TICKET_SECRET`, `CORS_ALLOWED_ORIGINS`, `JOBS_BACKEND=postgres`, `LOG_LEVEL`, `API_ENV=development` |
| `apps/admin/.env.local` | Next admin | `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_ANON_KEY`, `NEXT_PUBLIC_API_BASE_URL`, `ADMIN_E2E_*` (those users do **not** exist in local `auth.users`) |
| `apps/mobile/.env` | Expo | `EXPO_PUBLIC_SUPABASE_URL` (127.0.0.1:54321), `EXPO_PUBLIC_SUPABASE_ANON_KEY`, `EXPO_PUBLIC_API_BASE_URL` (localhost:8787). Optional flags: `EXPO_PUBLIC_MASCOT_RIVE`, `EXPO_PUBLIC_OAUTH_PROVIDERS`, `EXPO_PUBLIC_APP_VERSION` |

**Accounts** (read-only psql, 2026-10-20 01:05):
- `LOCAL_ADMIN_*` holds the only `super_admin` row in `public.user_roles`.
- `LOCAL_LEARNER_*` has one active enrollment, `arabic-moroccan` with source `fr`. Both local profiles have `ui_locale` `fr-CA`, so the app opens in French (`device-ios-02b-home-fr-light.png`).
- Sign-up is on and email confirmation is off (`supabase/config.toml`).
- Test-suite users are `tests-<label>-<uuid>@langquest.test` (`tests/src/harness/users.ts:30`) and are purged by id with `purge_test_user` (migration 100). The `LOCAL_*` and `ADMIN_E2E_*` accounts share the `@langquest.test` domain, so never purge by domain.
- To re-check without writing: `PGPASSWORD=postgres psql -h 127.0.0.1 -p 54322 -U postgres -At -c "begin read only; select count(*) from auth.users; select role, count(*) from public.user_roles group by 1; rollback;"`

---

## 6. Repo map

| Path | Package | Purpose | Start reading at |
|---|---|---|---|
| `apps/api` | `@langquest/api` | Cloudflare Worker (Hono), `/v1/*`, JWT forwarded so RLS applies, fail-closed 503 on bad config | `src/index.ts`, `src/app.ts`, `wrangler.toml` |
| `apps/admin` | `@langquest/admin` | Next.js 16 Studio CMS (uploads, chapters, rights, AI models, jobs, setup). Since `e6dc10be` (2026-12-14 UTC) also the admin portal: a second build, served by a Worker on the learner host's `/admin` routes (`docs/runbooks/studio-release.md`) | `proxy.ts`, `app/(studio)/layout.tsx`, `src/lib/setup/status.ts`; portal: `portal/main.tsx`, `wrangler.toml` |
| `apps/mobile` | `@langquest/mobile` | Expo SDK 57 / Expo Router learner app (iOS, Android, web). `plugins/` holds the iOS scene-lifecycle config plugin | `src/app/_layout.tsx`, `src/app/(tabs)/_layout.tsx`, `src/lib/api/client.ts` |
| `apps/mobile_flutter` | — | Flutter rewrite of the learner app (on `master` since 2026-11-10). Offline: teaches the bundled draft curriculum (generated by `scripts export-flutter-content`), progress on the device, en/fr UI; optional account (Supabase sign-in, sign-up confirmation and password-reset links, export, deletion; courses and mission completion synced through the Worker). With an account on a course the server's AI covers: spoken takes checked for meaning (understood / not quite, never a score), live phone calls with the mission's character (Talk stop) or any of the course's characters (Speak tab) — clay portraits from the art roster, lip-synced, subtitles, hints, the server's evaluation on hang-up — and the server's AI voice where the device has none (Darija). Audio lessons made from each mission (Audio tab). Web only so far for recording and calls; offline after one visit (`web/sw.js`). Settings › Display (theme incl. the device's, text size 90–180 %, reduce motion, hide Melo); every screen tested at 200 % text and against Flutter's tap-target guidelines. Flutter 3.47.7. Web: the root `Dockerfile` (phone-sized, Caddy), checked in CI by a browser smoke test of the image (`tool/web_smoke.cjs`) | `README.md`, `lib/main.dart`, `lib/features/learn/learn_content.dart`, `lib/features/call/`, `lib/features/audio/` |
| `apps/jobs` | `@langquest/jobs` | Node job runner (ffmpeg, transcription, imports, content generation). Postgres queue by default | `src/main.ts`, `src/handlers/index.ts` |
| `packages/contracts` | `@langquest/contracts` | Zod v4 schemas. Single source of truth for types and the catalog | `src/catalog.ts`, `src/enums.ts`, `src/api/*` |
| `packages/db` | `@langquest/db` | Supabase clients, repositories, generated types, seed generators | `src/client.ts`, `src/seed/*`, `src/local-stack.ts` |
| `packages/curriculum` | `@langquest/curriculum` | Skills, intents, missions, casting, FSRS scheduler, draft content | `src/missions/{blueprint,casting,story}.ts`, `src/content/*` |
| `packages/ai` | `@langquest/ai` | OpenRouter reasoner, STT/TTS/pronunciation, capability registry, prompts | `src/reasoner.ts`, `src/capability/*`, `src/profiles.ts` |
| `packages/locales` | `@langquest/locales` | ICU catalogs en/fr/es/ru, coverage, RTL | `src/catalogs/*` |
| `packages/ui` | `@langquest/ui` | Tokens, theme, art (mascot, cast, covers, scenes), RN components | `src/tokens/*`, `src/theme/*`, `src/art/*` |
| `packages/media`, `packages/telemetry` | — | R2 keys, manifests, rights gating / typed events, cost, redaction | `src/*.ts` |
| `supabase/` | — | 21 migrations (000 to 173; 160 is the conversation session guard, 161 the atomic mission credit; 170 the pronunciation-feedback AI task, 171 the tester passcode failures, 172 the monthly AI spend, 173 the AI usage totals; until 2026-12-27 this row counted 17, up to 161), pgTAP tests, `config.toml`, `seed/000_local_dev.sql` | `migrations/` |
| `scripts/` | `@langquest/scripts` | Importers, seed-languages, seed-curriculum, content-factory, coverage validator | `scripts/README.md` |
| `tests/` | `@langquest/tests` | Cross-cutting Vitest projects (integration, security, locales, audio, load); 6 Maestro flows plus 3 shared sub-flows | `tests/README.md`, `tests/e2e/README.md`, `src/harness/*` |
| `design/explorations/` | — | Declinations gallery (M1-M5, C1-C4, U1-U4). Approved: `mascots/M3`, `characters/C2`, `ui/U2` | `index.html` |
| `assets/` | — | Generated art: `mascot/`, `characters/` (97), `covers/` (30), `scenes/`, `icons/`, `art-manifest.json` | regenerated by `export-art` |
| `docs/`, `infra/cloudflare/`, `data/`, `.github/workflows/ci.yml` | — | Spec and docs, infra notes, datasets (`raw/` gitignored), CI | §12 |

Libraries have no build step. Each package exports its TS source and is consumed as `workspace:*`.

---

## 7. Design system

The approved direction (2026-10-19) is **M3 Melo** chameleon, **C2** clay cast and **U2 "Night Market"** (dark first, glass cards, per-course lantern glow, calm text density). The Flutter learner app moved on from U2 in 2026-12 (owner direction after the product assessment): one brand purple on a light surface, dark only for calls and by choice, five tabs, and Melo, the places and the lesson characters drawn in code so they move and answer a touch; the Expo app and `packages/ui` still carry U2. Screens read only `useTheme()`, so a swap is a token or art edit. The full guide is `docs/design/design-system.md` (§8 is the swap table).

| Change | Edit |
|---|---|
| Palette (dark/light/high contrast) | `packages/ui/src/tokens/color.ts` (keep the token names), `contrast.ts` |
| Dark-first default, density default | `packages/ui/src/theme/resolve.ts` |
| Glass, glow, motion, text budget | `packages/ui/src/tokens/layout.ts` |
| Lanterns | `packages/ui/src/components/Lanterns.tsx` (`BLOBS`) |
| Course and lesson tint | `packages/ui/src/tokens/accent.ts` (`courseAccent`, `LESSON_ACCENTS`) + `src/art/covers.ts` (`COVER_RECIPES`) |
| Mascot tint per state and course family | `packages/ui/src/art/mascot/tint.ts` |
| Type | `packages/ui/src/tokens/typography.ts` |
| Cast, roles, scenes, covers | `packages/ui/src/art/characters/{roster/*,situations.ts}`, `packages/curriculum/src/missions/casting.ts`, `src/art/**` |
| Mobile wiring | `apps/mobile/src/components/{Melo,CourseAccentScope}.tsx` |
| Flutter learner app (its own look since 2026-12) | `apps/mobile_flutter/lib/core/theme/` (one brand purple, light by default, tactile controls), art drawn in code: `lib/features/{mascot,scenes,characters}/` — see the app's `README.md` › *Look and artwork* |
| Admin (CSS variables, defaults to **light**) | `apps/admin/src/lib/visual/theme.ts` -> `app/globals.css` |

To regenerate art:
```bash
pnpm --filter @langquest/ui export-art          # assets/* + art-manifest.json (-- --only mascot,icons)
pnpm --filter @langquest/ui lottie              # mascot Lottie clips
pnpm --filter @langquest/db seed:characters-sql # cast SQL: regenerates migration 140 in place, then seed-curriculum -- --apply
```

`seed:characters-sql` rewrites `supabase/migrations/20261019180000_140_seed_cast_v2.sql` by default (`packages/db/src/seed/write-characters-sql.ts`), and `characters-sql.test.ts` requires 140 to match the generator. A DB that already applied 140 (local after first boot, hosted after `db push`) will not re-run it. To ship a roster change there, also write the same SQL as a new migration: `pnpm --filter @langquest/db seed:characters-sql ../../supabase/migrations/<timestamp>_150_seed_cast_v3.sql` (the path is relative to `packages/db`; the SQL is an idempotent upsert on `character_key`). Locally, `local:reset` also works, but ask first (§11).

To check a swap: run `pnpm --filter @langquest/ui test`, then `pnpm --filter @langquest/ui typecheck`, then capture dark/light screens (§10) and update the doc.

Other design facts:
- The Rive rig `melo.riv` is **not committed** (`docs/design/mascot-rive-spec.md`). Static SVG and Lottie are what ships.
- The gallery is also published as the private artifact "LangQuest Art Direction Review" (https://claude.ai/artifact/S9HT7ykuL9PFqJSYoQAitZ).

---

## 8. Owner-gated blockers

Row counts are from `docs/requirements-traceability.md` (status column + Blocker column, recounted 2026-10-20).

| Key | Exact owner action | What it unlocks | Cost |
|---|---|---|---|
| B-SUPABASE | **Resolved by Infra Tayoo**: the self-hosted instance `languest` runs the same migrations as the repo (21, 000 to 173, read 2026-12-27, `docs/evidence/hosted-state-2026-12-27.md`; 17, up to 161, on 2026-11-10) and the seeded curriculum; the API Worker and the Flutter web app use it. Test learner on that instance: the hosted app's `LOCAL_LEARNER_EMAIL` / `LOCAL_LEARNER_PASSWORD` variables (confirmed, no email needed). New sign-ups need email confirmation (`mailer_autoconfirm` off). The owner set the auth redirect to the web app on 2026-11-11: an email link now comes back to `https://web-languest.tayoo.app` (probed with an invalid token: 303 to that address; it used to be `http://localhost:3000`). Not checked here: that SMTP actually sends (no mailbox to read on the instance) | Hosted DB | Infra Tayoo |
| Worker secrets | **Done 2026-11-10** for the Infra Tayoo instance `languest` (`https://sb-languest.tayoo.app`): `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY` set on `langquest-api`, redeployed from `master` (`/healthz` 200; CORS allows `https://web-languest.tayoo.app`). **AI enabled 2026-11-11 at the owner's request:** `OPENROUTER_API_KEY` (the hosted app's) and a generated `AI_SESSION_TICKET_SECRET` set as Worker secrets (values piped from tool to tool, never printed or committed). Speech checks, synthesis and live conversations run on the instance; spend is in `ai_requests.estimated_cost_usd` (the 2026-11-11 development and live tests: 93 calls, about $0.09) | AI routes, credited missions | OpenRouter usage (the key's $50/month budget) |
| B-CF-TOKEN | Create a scoped `CLOUDFLARE_API_TOKEN` (Workers Scripts:Edit, R2:Edit, Queues:Edit). The root `.env` holds only the Global key | Safer deploys | none |
| B-R2 | **The media buckets: not created (read 2026-12-27 with the owner's go-ahead, `docs/evidence/hosted-state-2026-12-27.md`).** The account's bucket list holds neither `langquest-media` nor `langquest-public`. The `MEDIA` binding is commented out in `apps/api/wrangler.toml`, no file records an `R2_*` secret as set on the Worker (the deployed Worker's secrets were not read), and `infra/cloudflare/README.md` says "Uploads and presigned URLs still need their separate media configuration". Create buckets `langquest-media` (private) and `langquest-public` plus an API token. Set the `R2_*` Worker secrets, and set CORS to expose `ETag`. Creating them needs the owner's confirmation (§4). The step that came first, Dashboard -> R2 -> Enable (needs a payment method), is done: R2 is enabled, where on 2026-10-14 it was "Not enabled" (`10042 Please enable R2 through the Cloudflare Dashboard`, blocker table of `docs/requirements-traceability.md`). **Not part of B-R2:** the course-audio bucket `langquest-course-audio` (binding `COURSE_AUDIO`; generated course audio, no learner upload), which `docs/runbooks/provisioning.md` records as provisioned on 2026-12-14, which is on the account's bucket list (created 2026-12-14 at 02:36 UTC) and which `docs/runbooks/studio-release.md` describes under "Permanent lesson audio". It is not the media store this row waits for. On 2026-12-26 this row gave the same split from the repository alone and left the account for the owner to confirm | 21 blocked rows cite B-R2 (18 as the primary blocker), plus 28 in_progress rows (recounted 2026-12-27; 29 until then). Uploads, playback URLs, offline downloads. The row that left the count is R-12.1-01 ("Static voice/course content generated and reviewed once, stored in R2, shared/cached per course"), re-assessed on 2026-12-27: its evidence now describes the course-audio store and the six tests that pass on it, it no longer cites B-R2, and it stays in_progress (a clip made at first listen is shared without review, nothing was checked against the real bucket, and no optimized rendition is made). The other 28 were not re-assessed; R-0.2-05, R-1.3-12 and R-9.5-05 cite B-R2 for reference or expression audio and predate the course-audio store too | free up to 10 GB-month, then $0.015/GB-month |
| Learner web app (Flutter) | Nothing to set up: live at https://web-languest.tayoo.app. The `languest` hosted app builds `master` from the root `Dockerfile` (Caddy on 0.0.0.0:8080, the port its health check uses; no variables). It rebuilds from `master` by itself after a merge (seen 2026-12-11: live about five minutes after the merge); `infra-tayoo deploy` forces a rebuild. **The repository moved to the owner's organization on 2026-12-26, https://github.com/Vita-Softwares/langQuest** (GitHub redirects the old address), and the owner switched the source in the Infra Tayoo portal the same evening: `infra-tayoo status` gives `Vita-Softwares/langQuest (master)`, and the deployment started there (`dpl_7oiwbnzr5b`, ready at 23:28 UTC) serves the head of `master`. A merge that publishes by itself is still to be seen since the move: look at the `list_deployments` tool of the infra-tayoo MCP server after the next one. **While testing it opens on a passcode** (Worker secret `TESTER_PASSCODE`, never in the repo; `apps/mobile_flutter/README.md` › Tester passcode): the owner shares it with testers | The phone-sized learner app on the instance domain | none |
| Admin deploy | Two builds since commit `e6dc10be` (2026-12-14 UTC), both in `docs/runbooks/studio-release.md`. **Portal:** nothing to deploy if it is as the runbook describes it, a "live admin portal" at https://web-languest.tayoo.app/admin served by the Worker `langquest-studio-portal` (`apps/admin/wrangler.toml`; release, checks and rollback in the runbook). No file records its deploy date or version, nor that Supabase Auth accepts the return URL `https://web-languest.tayoo.app/admin/`, which the runbook asks of the instance (B-SUPABASE above records the site root only, 2026-11-11). The other thing it asks of the instance, migration 173, is applied (read 2026-12-27, `docs/evidence/hosted-state-2026-12-27.md`; on 2026-12-26 this row had it as unrecorded). What was read on 2026-12-27 is the R2 bucket list, the applied migrations and the role counts: the portal's Worker, its routes and the Auth settings were not looked at and stay for the owner to confirm. **Full editorial CMS:** no file records it as deployed. `pnpm --filter @langquest/admin build:studio` on Linux with the 3 `NEXT_PUBLIC_*` vars, then `apps/admin/.next/standalone` on a Node host (the runbook's "Standalone CMS and first owner"; until 2026-12-26 this row gave `cd apps/admin && vercel deploy`, as `provisioning.md` did until `e6dc10be`). Update `CORS_ALLOWED_ORIGINS` if the domain differs | Portal: Spending, Devices, Analytics, AI models, Settings and Lesson audio. Full CMS: the content tools and the role editor | host-dependent |
| B-ADMIN | **First admin: done (read 2026-12-27 with the owner's go-ahead, `docs/evidence/hosted-state-2026-12-27.md`).** `public.user_roles` on the instance holds one `super_admin`, granted 2026-12-13 at 23:22 UTC and in force, and no other row (0 rows on 2026-11-11). That agrees with `docs/runbooks/studio-release.md` (added by `e6dc10be`, 2026-12-14 UTC): "The live project already has an owner". Nobody inserts a role by hand: later roles go through the CMS role editor, and `infra/bootstrap-studio-owner.sql` is for a new project. Who holds the role was not read. Until 2026-12-27 this row asked to sign up the owner account and insert the first `super_admin` with the service role. **Still to do when the curriculum changes:** re-run `LANGQUEST_DB_TARGET=hosted … seed-curriculum -- --apply`, which needs an Infra Tayoo key with the `keys:secret` right | Staff actions on the hosted instance (Studio, editorial and review routes) | none |
| Mobile build | `npx eas-cli@latest init` (there is no `projectId` in `app.json`), then `eas build` with the 3 `EXPO_PUBLIC_*` vars | Store and internal builds | EAS plan |
| B-NATIVE / B-LICENSE / B-RIGHTS | Contract native reviewers, supply licensed recordings, obtain dataset permissions | 28 of the 57 blocked rows and 73 in_progress rows | contracts |
| B-AZURE | Provide `AZURE_SPEECH_KEY`/`REGION` (re-verify the 33-locale list first) | Numeric pronunciation scores (9 rows: 2 blocked, 7 in_progress) | pay-per-use |
| B-QUEUES | Workers Paid | Optional Queues backend (R-4.1-07) | $5/mo |
| Resend SMTP, Sentry, PostHog | Wire SMTP in `supabase/config.toml` (needs hosted Supabase). Provide a Sentry DSN | Auth email, error tracking | free tiers |
| Decisions | Age policy (R-11-06), counsel (R-11-11), approval of any new learner-facing design, keep or revert the `package.json` script change | — | — |

**What learners see is computed per course × instruction language** by the API (`CourseCapabilities`, `docs/UPCOMING_FEATURES.md`), not globally.
- Owner-gated: audio library and offline downloads (B-R2 / B-LICENSE), numeric score (B-AZURE), es/ru UI (catalog completeness). Missions and live conversation appear wherever content is published and the API has its keys.
- On the local stack, the learner's course (arabic-moroccan from fr) shows missions, live conversation with voice, and reference-comparison pronunciation feedback (never a numeric score for Darija). It hides the Audio tab and mini player (no published collection with instruction language fr), offline downloads (no R2) and the numeric score (`docs/evidence/capabilities-2026-10-19.md`; the device Home shows Accueil/Missions/Parler/Progrès tabs in `device-ios-02b-home-fr-light.png`).
- A missing Audio tab on the device is correct behaviour, not a bug: never add a placeholder, and never seed an unlicensed collection to make it appear.
- On the hosted side, B-SUPABASE and the Worker secrets are done (rows above, 2026-11-10 and 2026-11-11), so the first bullet applies there as it does locally. Until 2026-12-26 this line said that everything stayed unreachable until those two. On the R2 side what still waits for the owner is the media buckets (B-R2), not the course-audio bucket.

---

## 9. Next steps a session can do without the owner (prioritized)

Done on 2026-10-20 in four verified rounds: `b9de208` (admin writes through the Worker, route tests, speech honesty, editorial integrity, benchmark jobs, skills seed, docs rows), `56bdc42` (server-authoritative mission credit, test network guard, strict query flags, learner-only analytics, realtime no-speech, skill-key registry, restorable revisions, diversity publish gate), `c4c27f8` (conversation session guard, atomic mission credit and progress, publish override in the contract, conditional suggestion decisions, test leftovers). Run record: `docs/evidence/test-run-2026-10-20.md` (its "Known leftovers after round 4" list is the detailed backlog).

| # | Task | Main files | Done when |
|---|---|---|---|
| 1 | ~~Suggestion approval races~~ **Done 2026-11-10** (`apps/api/src/routes/admin/suggestions.ts`): one conditional `decide(..., { suggestion })` carries the override with the decision, decide-then-apply (also with `expectedRevision`; a lesson that moves between the check and the apply now leaves the decision recorded with `applied: false`), and a matching concurrent decision is a replay (same status and, for an approval, the same payload) | `apps/api/src/__tests__/unit/editorial-leftovers.test.ts`, `snapshots-publish.test.ts`, the real-Postgres race in `packages/db/src/__tests__/app-gaps.test.ts` | Done: 6 route tests fail on the old route and pass now; the race test runs in CI's database job |
| 2 | Conversation edge cases: a service-role line can land milliseconds after the finish; retained inline recordings are never linked to their turn (append-only); a replayed `/end` shows `xpAwarded: 0`; a background evaluator run that lands before the finish records observations twice | `apps/api/src/routes/speech/conversation.ts`, `apps/api/src/lib/conversation.ts`, migrations if needed | Each case has a test and an honest outcome |
| 3 | Mission credit leftovers: `scheduleReviews` can hit 23505 (500 after the decision settled); `mission_attempts.xp_awarded` and the mastery recompute are read-then-write; a DB-side variety check in `complete_mission_attempt`; `mission_evidence_claims` in contracts `DB_TABLES` | `apps/api/src/lib/{xp-credit,learning}.ts`, `apps/api/src/routes/learner/missions.ts` | Tests for each, no 500 on a settled decision |
| 4 | Editorial leftovers: missions cannot pass `nativeReviewed`; visual-asset rollback restores only `alt_text_key` and `focal_point`; slot assignments only partly restorable; content-factory CLI verdict-sheet ingestion and mission rows on `--apply` | `apps/api/src/routes/admin/*`, `scripts/src/lib/content-factory.ts` | Tests; rows in `docs/requirements-traceability.md` updated |
| 5 | Analytics: per-panel aggregate SQL functions (exact totals without paging); a stack test for `analytics/quality`; check the Studio analytics screen in a browser | `apps/api/src/routes/admin/analytics.ts`, a new migration, `apps/admin/app/(studio)/analytics/*` | Exact totals at any volume; screenshot of the screen |
| 6 | Older items: reviews-due window vs the 7-day calendar; localized course names; move `admin.ui` keys out of `apps/admin/src/lib/i18n/extra.ts`; cross-package cleanup (`loc<T>()` casts, admin `@art/*` alias); stack journeys (A09, R-2.1-09, R-2.1-07, T-int-07); load run (T-perf-03) | `docs/reference/cross-package-gaps.md`, the traceability rows | Rows move to implemented_tested with evidence |

**Mobile-owned leftovers** (the QA session's files; give them to that session or do them after it is finished). The server already serves these rules on :8787:
- `apps/mobile/src/features/lesson/machine.ts` should read `r.outcome ?? speechObservationOutcome(r)` (and update `machine.test.ts`).
- Show "I didn't hear you, try again" when `speech.speechDetected === false`.
- Send `recording.peakLevelDb` with attempts, so near-silent clips are caught on the server.
- Choice steps are never credited now (the player sends the answer key); crediting them needs opaque server-shuffled option ids in contracts and mobile.
- Show skill names instead of `descriptor`/raw keys (`apps/mobile/src/app/(tabs)/progress.tsx`, `review/index.tsx`, mission chips).
- 182 of the 203 seeded missions have no target expression, so they complete without paying XP. That is honest, but visible on the device.

**Owner decisions waiting** (list them, do not decide):
- The learning-curve declination (QA session's question, §3).
- Reviewer write scope: the Worker follows the role table in `docs/content-rights/native-review-process.md` (reviewers approve/reject drafts, save reviewed transcript revisions, record `quality_review_status`), which is wider than the editors-only RLS. Each route moves to editors-only with a one-word role change in `apps/api/src/routes/admin/editorial.ts`.
- Whether learner-inserted conversation turns should count toward conversation XP (migration 070 `owner_insert`).
- Whether an admin Retry of a failed `benchmark_model` job may spend again (contracts still map it to no runner, so Retry is refused with 412).
- Whether hiding a published lesson should invalidate its offline packs.
- Test leftovers in the local DB (16 older test assets with their provenance, 7 `auth` `ai_requests` rows, 10 `test:*` jobs, 15 feedback rows, 3 mastery rows with invented skill keys plus their observations and 2 review cards): delete or keep. A migration letting `purge_test_user` remove a test-owned asset would also stop the one `removed` provenance event per run.
- The Playwright browser download (`pnpm exec playwright install chromium`) for the admin e2e tests.
- Conversation speed (2026-12-25, `docs/provider-matrix/reply-speed-2026-12-25.md`; both Workers deployed 2026-12-26): the game's shared limits (96 chat attempts a day, 16 a minute, for all learners together), now that a reply is asked of OpenRouter first; moving hints to GPT 6 Luna after a few more tries; keeping the lighter voice for live replies, deployed 2026-12-26 on the owner's word after they received clips of both models: one character now speaks scripted lines with the current model and free replies with the lighter one, so the owner's ear in a real call and in the game is the check still to come (the row "Conversation speed" has the versions to roll back to); its clips from one of the two hosts are louder, three of the four touching full scale; `Sulafat`, one French voice and the Haitian Creole female voice of calls, is still untried on it (a refusal is healed by the safety net); a lighter model that hangs is not healed; note that the registry's Gemini voices used this lighter model until the commit of 2026-12-16 moved every voice to the current one, for a reason that is not written down.

Traceability recount (prints 440 / 248 / 57 / 18, total 763 at `c4c27f8`):
```bash
awk -F'|' 'NF>=7 && $2 ~ /^ *(R-|A[0-9]|T-|N[0-9]|F[0-9]|E[0-9])/ {s=$5; gsub(/ /,"",s); c[s]++; n++} END {for (k in c) print k, c[k]; print "total", n}' docs/requirements-traceability.md
```

---

## 10. Verification checklist

Run these before declaring work done:

```bash
pnpm run typecheck                                          # expect 14/14
pnpm lint                                                   # expect exit 0 (1 known warning in scripts)
pnpm --filter @langquest/mobile lint                        # expo lint
# while another session uses the stack: unit tests only
LANGQUEST_SKIP_LOCAL_STACK=1 pnpm --filter <pkg> exec vitest run
# only when the stack is free (LANGQUEST_LIVE_TESTS unset): a missing stack fails instead of skipping
LANGQUEST_REQUIRE_LOCAL_STACK=1 LANGQUEST_REQUIRE_STACK=1 pnpm -r --workspace-concurrency=1 test   # baseline 2,245 passed / 6 skipped
# only when the stack is free: pgTAP (6 files, 271 tests); starts a pg_prove container (wedge risk, database.md §8)
pnpm supabase test db
# always
pnpm --filter @langquest/mobile export:web                  # web export still builds
pnpm --filter @langquest/admin build                        # admin still builds
git status --short                                          # nothing unexpected; no secrets, no ios/
```

All recorded full runs used `pnpm -r test`. Whether `pnpm test` (turbo, running packages in parallel) is stable against one shared Postgres is **UNVERIFIED**.

**Re-capture screenshot evidence** (procedure in `docs/evidence/polish-2026-10-19.md` §2 and §7.4; tools in `docs/evidence/tools/polish-capture/`). Captures need the stack and :8787, so run them only after the QA session is finished: its device is signed in as the same `LOCAL_LEARNER`.
1. Export the web build: `pnpm --filter @langquest/mobile export:web`. This bakes in `apps/mobile/.env`.
2. Serve it: `python3 docs/evidence/tools/polish-capture/spa_server.py apps/mobile/dist 8921`.
3. In a scratch dir `$S` (never the repo), mint sessions with the password grant `POST http://127.0.0.1:54321/auth/v1/token?grant_type=password` (anon `apikey`) for `LOCAL_LEARNER_*` and `LOCAL_ADMIN_*`. Save them as `$S/session-LEARNER.json` and `$S/session-ADMIN.json`. **Both are required.** The exact JSON shape is inferred from `make-config.py` (**UNVERIFIED**), so read that file first.
4. Optional, for admin captures: run `pnpm --filter @langquest/admin build`, then `next start -p 3011` (127.0.0.1:3011 is hard-coded).
5. Generate the configs: `python3 docs/evidence/tools/polish-capture/make-config.py "$S" 8921 docs/evidence/screenshots polish- <1|0> [en|fr]`. Before a locale phase, PATCH `/v1/me/settings {"uiLocale":"en"}` yourself with the learner token: neither `make-config.py` (lines 3-6) nor `cdp-shots.mjs` does it. Afterwards PATCH `{"uiLocale":"fr-CA"}` back and confirm with `GET /v1/me`. The review-calendar captures in polish §7.4 also inserted 3 `user_expression_reviews` rows tagged `polish-capture-seed` and deleted them afterwards; delete only rows you inserted.
6. Shoot: `node docs/evidence/tools/polish-capture/cdp-shots.mjs "$S/config-polish-mobile.json"`. It needs Node 22+ and Chrome at the default macOS path, and renders 430x932 @2x in dark and light.
7. Record the commands and results in a dated `docs/evidence/*.md`.

---

## 11. Gotchas

- **Stack writes from tests.** Stack suites auto-detect a running Docker stack (`supabase status`) and write to it. They clean up after themselves, but use `LANGQUEST_SKIP_LOCAL_STACK=1` while another session owns the stack.
- **`supabase db reset` wipes local state.** It drops the LOCAL_* auth users, the super_admin row, the learner enrollment and all seeded content (the characters come back from migrations 130 and 140). It is never part of a recovery unless the owner says so. If a reset does happen, rebuild in this order:
  1. `seed-languages`, then `seed-curriculum -- --apply`.
  2. Sign up both `LOCAL_*` accounts via `POST http://127.0.0.1:54321/auth/v1/signup` (confirmation is off).
  3. With the service role, insert `public.user_roles (user_id, role) values (<admin uid>, 'super_admin')`.
  4. As the learner, `POST /v1/me/enrollments {"courseTrackId":"arabic-moroccan","sourceLanguageCode":"fr"}` (`docs/evidence/capabilities-2026-10-19.md`), then `PATCH /v1/me/settings {"uiLocale":"fr-CA"}` for each account.
- `supabase start` applies migrations only on first boot. After editing a migration you need `local:reset`, so ask first if another session is active. Migrations 080, 130 and 140 are **generated**, so never hand-edit them (§7 for 140).
- **Docker Desktop wedge** (containers stuck in `Created`): `docker desktop restart` is not enough. The full recovery is in `docs/runbooks/database.md` §8. It kills Docker and its block ends with `pnpm supabase db reset`: stop before that last line. A Docker restart keeps the stack's data volume: the 2 local users, the super_admin row and the enrollment were still there at 01:05 on 2026-10-20, after the QA session's Docker and stack restart. Never run the recovery while another session uses the stack, and ask the owner first.
- **Ignore rules can swallow source.** The root `.gitignore` rule `coverage/` once hid an admin route file from git. That route now lives in the Worker, but after adding any folder named `coverage`, `build` or `dist`, run `git check-ignore -v <file>`.
- **Stack suites leave some rows.** Each full run adds about 99 `audit_logs` and 1 `ai_requests` row (append-only by design) and 1 `asset_provenance_events` row; `processing_jobs` and `media_assets` no longer grow, and users are purged. A network guard fails any stack test that reaches a non-local host. Do not delete leftovers without the owner's OK (§9 owner decisions).
- `apps/admin/.env.example` exists locally but is gitignored (`apps/admin/.gitignore:34` `.env*`), yet `developer-setup.md` §2 (line 52) says to copy it, so a fresh clone lacks it. There is no `apps/mobile/.env.example`.
- **CI gaps.**
  - CI triggers on `main`, but the branch is `master`.
  - The database job lacks `LANGQUEST_REQUIRE_LOCAL_STACK=1`, so it could pass by skipping.
  - `pnpm/action-setup` `version: 10` might conflict with the `packageManager` pin (**UNVERIFIED**).
- `unauthenticated` with a valid local token means `.dev.vars` `SUPABASE_JWT_SECRET` does not match the stack's JWT secret. `capability_unsupported` on media URLs is expected while the media store is not set up (B-R2, §8): they need the `R2_*` secrets or the `MEDIA` binding (`apps/api/src/services/r2.ts`), and the course-audio bucket is neither.
- **Seeding bypasses the publish gate on purpose.** `seed-curriculum` publishes draft chapters (`reviewed=false`, coverage `partial`). Do not "fix" this into unpublishing without the owner.
- **Two locale code paths.** Mobile device-locale negotiation can pick es/ru (partial catalogs, falling back to en per key). The Account picker offers only en and fr.
- Android emulator hosts are `10.0.2.2:8787` and `10.0.2.2:54321`.
- `pnpm --filter @langquest/jobs handlers|status` is documented but has no matching script. Use `pnpm --filter @langquest/jobs exec tsx src/main.ts status` (**UNVERIFIED**, not run).
- **Stale docs.**
  - `CONVENTIONS.md` §6 and `MASTER_SPEC.md` §10.2A still describe the old "orbit-creature" mascot.
  - `mobile-release.md` §4 and `developer-setup.md` §7 say there is no `eas.json` (it is committed).
  - `developer-setup.md` lists migrations up to 090 (there are 21, up to 173; until 2026-12-27 this bullet said 15, up to 140).
  - `coverage-report.md` (10-15) is stale.
  - The license item count differs: 1,220 in the inventory vs 1,160 in `data/derived/license-report.md`.
  - The memory note cites `docs/design-system.md`; the real path is `docs/design/design-system.md`.
  - R2 and the first admin: brought in line on 2026-12-27 with what was read that day (`docs/evidence/hosted-state-2026-12-27.md`). The search of 2026-12-26 had listed, and left as they were, the files that still said R2 was not enabled or made things wait until it was, and those that still asked for the first `super_admin`. Each now tells the course-audio bucket from the media buckets, or gives the first-admin state, with that date: `README.md` › External blockers; row B-R2 of the blocker table and row R-12.1-01 in `docs/requirements-traceability.md`; `developer-setup.md` §8, §11, §12 and §13; `incidents.md` §7 (and a new §7.5); `mobile-release.md` §6; `admin-manual.md` §3 and §21; `jobs.md` §2; the secrets table of `infra/cloudflare/README.md`; `provisioning.md` (rows "Cloudflare R2" and "Supabase", deploy order step 1); `database.md` §6; `provider-setup-and-cost.md` §2.2. Dated statements were kept as written, each with an addition dated 2026-12-27: the opening of `incidents.md` (2026-10-20), `provider-setup-and-cost.md` §1, §2.4 and §4 (account state of 2026-10-14) and the state of 2026-11-10 in `database.md` §6.
  - R2 and migrations, left as they are on 2026-12-27. Dated: the `README.md` status table (2026-10-20: "17 migrations"); the evidence cells of the rows of `docs/requirements-traceability.md`, where "no R2" describes the media store on the day the row was written, and the other rows of its blocker table, headed "verified 2026-10-14; still true on 2026-10-19" (its row B-SUPABASE still has the refused Supabase cloud project, resolved since by Infra Tayoo, §8); `docs/reference/cross-package-gaps.md` (2026-10-15), `docs/provider-matrix/mobile-audio-qa.md` (2026-10-20) and the evidence notes of 2026-10-19. `docs/reference/processor-disclosure-draft.md` (written 2026-10-20) still has "R2 not enabled (B-R2)" in its summary and "R2 (`MEDIA`, S3 credentials); not enabled" in §3.4: https://github.com/Vita-Softwares/langQuest/pull/67, open on 2026-12-27, rewrites that row and adds one for the course-audio bucket, so the file was left to it. Code, which a docs-only change does not touch: the message `R2_UNAVAILABLE_MESSAGE` ("Enable R2 in the Cloudflare dashboard, create the buckets…") and the comments that make things wait for R2 to be enabled in `apps/api/src/services/r2.ts`, `apps/api/src/env.ts`, `apps/api/src/routes/audio/index.ts` and `apps/api/.dev.vars.example`; they mean the media store.
- **Usage-limit interruptions.** Long Workflow runs were resumed with `resumeFromRunId` (see the working-mode note in §1).

---

## 12. Doc index

| Doc | Use it for |
|---|---|
| `docs/MASTER_SPEC.md` | The product spec (phases 0-12, 1,528 lines; primary directive at line 10). The source of every requirement ID |
| `docs/CONVENTIONS.md` | Cross-package rules: ids, API envelope, DB/RLS, AI, §8 visible-means-usable |
| `docs/requirements-traceability.md` | 763 requirement rows with status, evidence and blocker key. Stale header (§2) |
| `docs/UPCOMING_FEATURES.md` | Hidden learner and admin features, each with its unlock condition |
| `docs/decisions/ADR-001..006` | Audio runtime, voice pipeline, data access, manifests, job queue, pronunciation honesty |
| `docs/runbooks/developer-setup.md` | Full local setup, env files, CI, troubleshooting (do not run its §2 copy block here, §5) |
| `docs/runbooks/database.md` | Migrations, seeds, types, pgTAP, hosted project, Docker wedge (§8) |
| `docs/runbooks/provisioning.md` | Hosted deploy order, account state, cost notes |
| `docs/runbooks/studio-release.md` | The admin portal at `/admin` (sign-in, release, checks, rollback), spending and model settings, permanent lesson audio in the course-audio bucket, the standalone CMS and the first owner. Added by `e6dc10be` (2026-12-14 UTC); it carries no date of its own |
| `docs/runbooks/{admin-manual,jobs,mobile-release}.md` | Studio usage, jobs runner, EAS/store release |
| `docs/design/design-system.md` | Tokens, theme, density, and the swap table in §8 |
| `docs/design/{character-casting,mascot-rive-spec,mobile-screens}.md`, `docs/mascot-style-guide.md` | Cast rules, Melo Rive state machine, screen inventory, Melo style |
| `docs/evidence/hosted-state-2026-12-27.md` | What was read, with the owner's go-ahead, on the Cloudflare account (R2 bucket list) and on the instance `languest` (applied migrations, role counts) on 2026-12-27, and what was not looked at |
| `docs/evidence/flutter-offline-learner-2026-11-10.md` | Flutter app on the real curriculum: defects fixed, test/web-walkthrough results, screenshots `flutter-v2-*` |
| `docs/evidence/polish-2026-10-19.md` | Latest verified run (§7.1), capture procedure (§2, §7.4), open items (§7.6) |
| `docs/evidence/test-run-2026-10-19.md`, `ux-observations-2026-10-19.md`, `capabilities-…`, `conversation-journey-…` | Earlier runs, UX log, capability snapshot, live conversation proof and spend |
| `docs/evidence/screenshots/device-ios-*` | First iOS simulator captures (QA session, 2026-10-20) |
| `docs/provider-matrix/*` | AI capability matrix, provider setup and cost, Azure locales, mobile audio QA (11 device rows, all pending), call dialogue models (2026-11-11), reply speed (2026-12-25) |
| `docs/content-rights/*` | Dataset attribution inventory and native review process |
| `docs/reference/cross-package-gaps.md` | Integration gaps (10-15, partly stale) |
| `infra/cloudflare/README.md` | Worker secrets, R2, KV and Queues bindings. Its state section dated 10-14 became undated deployment notes in `e6dc10be` (2026-12-14 UTC), which name the `COURSE_AUDIO` binding |
| `tests/README.md`, `tests/e2e/README.md` | Test harness, stack flags, Maestro flows and env |

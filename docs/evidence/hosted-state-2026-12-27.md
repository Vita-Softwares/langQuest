# Hosted state: R2 buckets, migrations and the owner role (2026-12-27)

Three read-only lookups made on 2026-12-27, with the owner's go-ahead given that day, to settle what the repository
did not record about the Cloudflare account and the Infra Tayoo instance `languest` (`docs/HANDOFF.md` §2 "Hosted",
§8 B-R2 and B-ADMIN as they stood on 2026-12-26). Nothing was created, changed or deleted. No secret was read or
printed, and no paid call was made. §5 records the checks run in the repository for the documents changed that day.

## 1. Cloudflare account: R2 buckets (05:53 UTC)

One listing of the account's R2 buckets through the Cloudflare API (`GET /accounts/<account id>/r2/buckets`; the
account is the one in `docs/runbooks/provisioning.md`). Answer: `success: true`, 2 buckets.

| Bucket | Created (UTC) | What it is |
|---|---|---|
| `langquest-course-audio` | 2026-12-14 02:36 | The bucket that `apps/api/wrangler.toml` and `apps/api/moscow-pilot/wrangler.toml` bind as `COURSE_AUDIO` |
| one other bucket | 2026-11-02 03:02 | No file of this repository names it, so no Worker configured here binds it. Its name is left out of this note, and what it holds was not looked at |

What follows from it:

- **R2 is enabled on the account.** On 2026-10-14 the account answered `10042 Please enable R2 through the Cloudflare
  Dashboard` (blocker table of `docs/requirements-traceability.md`). The older bucket puts the enabling on 2026-11-02
  at the latest.
- **The course-audio bucket exists**, created on the day `docs/runbooks/provisioning.md` gives (2026-12-14).
- **The media buckets are not created**: neither `langquest-media` nor `langquest-public` is on the list. They are
  what blocker B-R2 still waits for.

Not looked at: what the buckets hold, their settings (public access, lifecycle rules, CORS, location), the Workers as
deployed (routes, bindings, secrets), the admin portal's Worker, billing.

## 2. Instance `languest`: applied migrations (05:54 UTC)

`infra-tayoo migration list` (CLI 1.1.0), run from the repository root: the files of `supabase/migrations` next to
what the instance has applied.

```text
LOCAL           INSTANCE        NAME
20261014100000  20261014100000  000_extensions
20261014100100  20261014100100  010_identity
20261014100200  20261014100200  020_curriculum
20261014100300  20261014100300  030_audio_library
20261014100400  20261014100400  040_ai_tracking
20261014100500  20261014100500  050_visual
20261014100600  20261014100600  060_functions
20261014100700  20261014100700  070_rls
20261014100800  20261014100800  080_seed_catalog
20261014100900  20261014100900  090_enrollment_script_mode
20261015090000  20261015090000  100_app_gaps
20261019100000  20261019100000  110_audio_progress_resolution
20261019110000  20261019110000  120_admin_structure
20261019150000  20261019150000  130_seed_characters
20261019180000  20261019180000  140_seed_cast_v2
20261020160000  20261020160000  160_conversation_session_guard
20261020161000  20261020161000  161_mission_progress_atomic
20261111210000  20261111210000  170_ai_task_pronunciation_feedback
20261211132243  20261211132243  171_tester_passcode_failures
20261211150000  20261211150000  172_ai_monthly_spend
20261213160000  20261213160000  173_ai_usage_totals

0 to apply (infra-tayoo db push) · 0 on the instance only (infra-tayoo migration pull) · folder supabase/migrations
```

What follows from it:

- **All 21 migrations of the repository are applied, 000 to 173.** Above 161 that is 170, 171, 172 and 173. None is
  waiting, and the instance has none that the repository lacks.
- Until this lookup the repository recorded 000–161, for 2026-11-10 (`docs/runbooks/database.md` §6). The
  description of pull request 54 reports an `infra-tayoo db push` for 172 on 2026-12-11. Nothing recorded 173, which
  `docs/runbooks/studio-release.md` asks for.

## 3. Instance `languest`: staff roles (05:54 UTC)

One read-only query through `infra-tayoo sql`. It counts rows per role and selects no user id, e-mail or name:

```sql
select role::text as role, count(*) as role_rows,
       count(*) filter (where expires_at is null or expires_at > now()) as in_force,
       to_char(min(created_at) at time zone 'UTC', 'YYYY-MM-DD HH24:MI') as first_granted_utc,
       to_char(max(created_at) at time zone 'UTC', 'YYYY-MM-DD HH24:MI') as last_granted_utc
from public.user_roles group by role order by role
```

| role | rows | in force | first granted (UTC) | last granted (UTC) |
|---|---|---|---|---|
| `super_admin` | 1 | 1 | 2026-12-13 23:22 | 2026-12-13 23:22 |

What follows from it:

- **The instance has its owner role**: one `super_admin`, in force (`expires_at` empty or in the future), on a row
  created on 2026-12-13 at 23:22 UTC. It is the only row of `public.user_roles`: no other staff role is granted.
- The table had 0 rows on 2026-11-11 (`docs/HANDOFF.md` §8 B-ADMIN). The grant is about five hours older than commit
  `e6dc10be` (2026-12-14 04:30 UTC), whose `docs/runbooks/studio-release.md` says "The live project already has an
  owner".

Not looked at: who holds the role, the audit log, the Auth settings (among them the return URL the admin portal
needs), any other table.

## 4. How the instance was read

From a Claude Code cloud session, where the Infra Tayoo key is a network secret of the session and not a variable:
the CLI ran with `NODE_USE_ENV_PROXY=1` and `INFRA_TAYOO_URL` set to the instance (`CLAUDE.md`, `docs/runbooks/database.md`
§6). Both commands only read: `migration list` asks the instance for its applied migrations, and `sql` runs one
read-only query.

## 5. Checks run in the repository the same day

For row R-12.1-01 of `docs/requirements-traceability.md`, re-assessed with the course-audio store in view. All four
runs use an in-memory bucket and a fake provider: no request left the machine and nothing was spent
(`LANGQUEST_LIVE_TESTS` unset, `LANGQUEST_SKIP_LOCAL_STACK=1`).

| Command | Result (06:14 UTC) |
|---|---|
| `pnpm --filter @langquest/api exec vitest run src/__tests__/unit/course-audio.test.ts src/__tests__/unit/studio-audio.test.ts` | 2 files, 12 tests passed (6 and 6) |
| `node --test apps/api/moscow-pilot/speech.test.mjs` | 8 tests passed |
| `pnpm --filter @langquest/ai exec vitest run src/speech/speech.test.ts` | 42 tests passed |

The row stays `in_progress`: these tests cover "generated once, stored, shared", not "reviewed once", and nothing was
checked against the real bucket. It no longer cites B-R2.

Counts after the change, with the recount command of `docs/HANDOFF.md` §9 and the same command restricted to the rows
whose Blocker column names B-R2:

| | implemented_tested | in_progress | blocked_by_external_dependency | not_started | total |
|---|---|---|---|---|---|
| All rows | 440 | 248 | 57 | 18 | 763 |
| Rows citing B-R2 | 4 | 28 | 21 (18 name it first) | 1 | 54 |

No status changed. The second line had 29 `in_progress` rows until R-12.1-01 left it.

```bash
awk -F'|' 'NF>=7 && $2 ~ /^ *(R-|A[0-9]|T-|N[0-9]|F[0-9]|E[0-9])/ {s=$5; gsub(/ /,"",s); b=$(NF-1); if (b ~ /B-R2/) {c[s]++; if (b ~ /^ *B-R2/) p[s]++}} END {for (k in c) print k, c[k], "(B-R2 named first: " p[k]+0 ")"}' docs/requirements-traceability.md
```

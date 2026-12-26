# Reply speed in conversations (2026-12-25)

Question from the owner: a reply through OpenRouter took about 3.4 s. Find the fastest path that keeps the Russian
excellent, and build it.

## Method

- The prompts the app really sends (the level-aware partner: a call with Masha, a hint in that call, four residents
  of Balade à Moscou), each sent once per set-up to the live API and read as a stream. Three moments are timed: the
  first token, the Russian line complete (from then on its voice can start), the whole answer.
- 25 requests sent, 21 answered, $0.002847 in all. Sent from a cloud session between 21:16 and 21:25 UTC, not from a
  learner's network. One to four requests per set-up: read differences under a few hundred milliseconds as noise.
- Every reply was read and judged by hand against the learner's level and phrases. All 16 game answers were accepted
  by the game Worker's own checks at the first try; all 5 call answers passed the call route's schema and guard.
- **Voice was not measured that day.** The four voice requests (two voices, two transcriptions) were refused before
  reaching a model (HTTP 402, account credit), so no figure in Results includes text-to-speech or speech-to-text.
  They were sent the next day: see "Voice (2026-12-26)".

## Results

| What | Set-up | Requests | Russian line ready | Whole answer | Cost per answer |
| --- | --- | --- | --- | --- | --- |
| Call reply | GPT 6 Luna, default (thinks first) | 1 | 2.25 s | 2.59 s | $0.000303 |
| Call reply | GPT 6 Luna, thinking off | 1 | 0.52 s | 1.15 s | $0.000191 |
| Hint in a call | Claude Haiku 5.5, thinking off | 2 | 1.58–2.54 s | 2.20–2.75 s | $0.000221–$0.000224 |
| Hint in a call | GPT 6 Luna, thinking off | 1 | 0.60 s | 0.87 s | $0.000117 |
| Game reply | GPT 6 Luna, default (thinks first) | 1 | 1.36 s | 1.49 s | $0.000174 |
| Game reply | GPT 6 Luna, thinking off | 4 | 0.51–0.79 s | 0.82–1.17 s | $0.000108–$0.000129 |
| Game reply | GPT 6 Luna, thinking off, priority lane (double price) | 1 | 0.52 s | 1.21 s | $0.000224 |
| Game reply | Gemma 4 26B, fastest host on OpenRouter | 4 | 0.34–0.76 s | 0.65–1.76 s | $0.000049–$0.000090 |
| Game reply | Gemma 4 31B, fastest host on OpenRouter | 4 | 0.66–0.68 s | 0.90–1.15 s | $0.000103–$0.000108 |
| Game reply | Gemma 4 26B hosted by Cloudflare, through OpenRouter | 2 | 0.68–1.16 s | 1.69–2.25 s | $0.000086–$0.000094 |

For comparison, from the two prompt-test rounds of the same week: the game's model until now
(`@cf/meta/llama-3.3-70b-instruct-fp8-fast` on Workers AI) took 2.19 s for a whole reply at the median (1.30 to
6.79 s, 24 replies).

## What the figures say

- **The wait was hidden thinking.** GPT 6 Luna and Claude Haiku 5.5 think before they answer unless told not to
  (121 to 226 hidden tokens in these requests). With `reasoning: { effort: 'none' }` the call reply's line was
  complete at 0.52 s instead of 2.25 s, and the reply was the same line.
- **Quality held with thinking off** in this sample: 4 of 4 game replies good, the call reply good. One difference:
  the call reply marked one goal too many as probably done (`introduce`, before the learner gave a name). That is
  the soft tick on screen; the result of a call still comes from the separate evaluation. Watch it over more turns.
- **Gemma 4 was not chosen.** The 26B model on the fastest hosts was the quickest and cheapest, but 2 of its 4
  replies were weak (one only echoed the learner's question, one garbled the directions); hosted by Cloudflare it
  was slower (1.7–2.3 s) and one reply was above a beginner's level. The 31B model wrote 4 good replies of 4 at
  Luna's speed and price, from a single host. Luna was kept because it is already the calls' model (compared over
  three languages in `dialogue-models-2026-11-11.md`): calls and game share one model, one provider and one request
  shape. Gemma 4 31B is the one to try again if cost comes to matter more.
- **The priority lane bought nothing** here at twice the price.
- **Text and voice need not wait for each other.** The line is complete about 0.6 s before the rest of the JSON
  (reading, translation, goals): the voice can start then, and the text can be shown before the voice exists.

## What was built from it

- Call replies and the hint ask for no hidden thinking (`CALL_REASONING_EFFORT`), sent only to models that accept the
  value (`packages/ai/src/openrouter/reasoning.ts`: GPT 6 Luna, Claude Haiku 5.5). Claude Sonnet 5.5 and Gemini 3.8
  Flash refuse `none`, so the dialect courses, where Sonnet answers first, keep their wait.
- The character agent reads its reply while it is written; the voice of the line starts on the draft (at most two
  early voices a turn: one that the guard then rejects is paid for and thrown away).
- `POST /v1/ai/conversation/session/:id/turn` with `stream: true` answers as server-sent events: what was heard,
  the line, the recorded turn, then its voice. The Flutter app shows the line, then the whole reply, and says the
  voice when it arrives. `voice: false` (the Translate help) makes no voice at all.
- Balade à Moscou asks OpenRouter first (`openai/gpt-6-luna`, thinking off, strict schema, 4.5 s of patience), with
  the Workers AI model as the safety net (`apps/mobile_flutter/tool/moscow/README.md`). A key or a credit that
  OpenRouter refuses is left alone for ten minutes, so an empty account costs the game neither time nor records.

## Voice (2026-12-26)

The four requests refused on the 25th, then a second round, both at the owner's request once the account had
credit: 16 requests sent, 16 answered, $0.005647 in all (each cost as OpenRouter reported it). Sent from a cloud
session at 05:49 and 06:19 UTC. The first round began with the current voice, the second with the lighter one. A
third round the same day tried the other voices and a longer line (below).

| Voice of one game line | Tries | First sound received | Whole clip received | Length of the clip | Cost per clip |
| --- | --- | --- | --- | --- | --- |
| `google/gemini-3.8-flash-tts` (calls and game today) | 4 | 2.54–2.75 s | 2.58–2.80 s, median 2.70 s | 2.91–3.56 s | $0.00067–$0.00081 |
| `google/gemini-3.8-flash-lite-tts` | 4 | 0.40–0.50 s | 0.96–1.22 s, median 1.06 s | 3.60–4.32 s | $0.00055–$0.00066 |

| Transcription of a 3 to 4 s clip | Request | Tries | Text received | Cost |
| --- | --- | --- | --- | --- |
| `openai/whisper-large-v3` (calls today) | as the call server sends it | 3 | 0.50–0.88 s, median 0.63 s | $0.000022–$0.000028 |
| `openai/whisper-large-v3-turbo` | as the call server sends it | 3 | 0.43–0.84 s, median 0.73 s | $0.000010–$0.000111 |
| `openai/whisper-large-v3` | plain JSON body | 1 | 1.11 s | $0.000025 |
| `openai/whisper-large-v3-turbo`, `provider: { sort: 'latency' }` | plain JSON body | 1 | 0.48 s | $0.000011 |

- The voice request is the game's own (`apps/api/moscow-pilot/speech.mjs`): the line «Это будет стоить триста
  рублей. Хотите что-нибудь съесть?», voice `Orus`, `response_format: 'pcm'`, the Moscow delivery instruction.
- **The lighter voice was about 1.6 s faster in every try, in both orders.** Its slowest clip (1.22 s) was whole
  long before the current voice's fastest (2.58 s). The current voice sent nothing for 2.5 to 2.8 s, then the whole
  clip within 0.05 s, each time (OpenRouter's own record: 2.35 to 2.62 s to the first byte). The lighter voice sent
  sound from 0.40 to 0.50 s on, about six times faster than it plays. Both servers hand a clip over once it is
  whole, so today's wait is the "whole clip" column. A voice played while it arrives could start near 0.5 s; nothing
  is built for that.
- **Cost.** Audio out is listed at $9 per million tokens for the current voice and $6 for the lighter one (text in:
  $0.50 for both). The lighter voice's clips of the same line were longer, so a clip cost 20% less on average
  ($0.00060 against $0.00075), not a third less.
- **The clips were measured, not heard.** By a simple loudness measure both voices speak the line at about the same
  pace (2.6 to 3.0 s of speech for the current voice, 2.7 to 3.2 s for the lighter one); the lighter voice's clips
  are longer through pauses and silence. Seven clips of the eight peak between −1.0 and −1.8 dBFS and start within
  0.04 s. The eighth, the one clip of the lighter voice that the host "Google" served instead of "Google AI Studio",
  touched full scale on 7 samples and began with 0.38 s of silence. Whether the lighter voice sounds as natural, as
  clear and like the same person is for a person to judge: the owner received a clip of each voice on 2026-12-26.
- **Both voices say the line.** The first-round clip of each was transcribed by both models: every word right, with
  «триста» written `300`.
- **Transcription: no faster model.** Sent as the call server sends it (`packages/ai/src/speech/stt.ts`: multipart,
  `verbose_json`, segment and word timings, `language: 'ru'`), on the two voice clips and on the course's own
  recording of «Конечно! А сколько вы обычно пробегаете?»
  (`apps/mobile_flutter/assets/audio/lines/russian-orus-b9ebb350a30bd324.mp3`, as 16 kHz WAV, 3.37 s). Both models
  took 0.4 to 0.9 s, returned every word and the word timings, and neither was reliably faster (the turbo model on
  two clips of three, by 0.14 and 0.20 s; `whisper-large-v3` on the third, by 0.34 s). The first round's gap
  (1.11 s against 0.48 s) was one plain request each and did not repeat. The turbo model was once billed ten
  seconds for a 3.4 s clip by a dearer host: $0.000111, against about $0.00001 on its other tries and $0.000025
  for `whisper-large-v3`. All three clips are clean generated voices sent as WAV, not a learner's recording. The
  game transcribes on Workers AI, not measured here.
- **Where it leaves a spoken call turn**, adding medians taken separately (providers' time only: not the Worker's
  own work, not the learner's network): transcription 0.6 s, line 0.5 s, voice 2.7 s, so about 3.9 s to the voice
  today, the voice being over two thirds of it. About 2.2 s with the lighter voice. The line is on screen a little
  over a second after the learner's recording arrives, in both cases.

### Third round: the voices not yet tried, and a longer line

At the owner's request ("Run voice check", capped at 8 requests and 2 cents), after the switch below was built:
8 requests sent at 18:17 UTC, 8 answered, $0.007037 (each cost as OpenRouter reported it). With the two rounds
above: 24 requests, $0.012684. One try of each, so these are single figures, not ranges.

| Voice, line, request | Model | First sound received | Whole clip received | Length of the clip | Cost |
| --- | --- | --- | --- | --- | --- |
| `Aoede`, the game line of the rounds above (57 characters), the game's request | lighter | 0.50 s | 1.05 s | 3.68 s | $0.00056 |
| the same | current | 2.73 s | 2.78 s | 3.85 s | $0.00088 |
| `Aoede`, a reply of four sentences (171 characters), the call server's request | lighter | 0.58 s | 2.46 s | 11.80 s | $0.00180 |
| the same | current | 4.04 s | 4.27 s | 11.40 s | $0.00259 |
| `Puck`, a suggested answer (41 characters), the game's request | lighter | 0.57 s | 1.27 s | 4.28 s | $0.00066 |
| `Charon`, a Spanish line (40 characters), the call server's request | lighter | 0.56 s | 1.06 s | 2.76 s | $0.00043 |

- **The three voices tried answer on the lighter model**, with the product's own request: `Aoede` (the Russian
  female voice of calls and of 25 of the game's 45 residents), `Puck` (the game's suggested answer) and `Charon`
  (the male voice of other courses' calls), after `Orus` above and `Kore` in October and November. That is every
  voice of the Russian course and of the game. One voice of other courses is still untried: `Sulafat`. All six
  clips came as `audio/pcm;rate=24000;channels=1`. Each recorded clip was then given to the product's own code,
  with nothing sent (the game's `privateClip` and `generate`, the call server's client and synthesizer): both
  built the very request that had been sent, and took the clip, the lighter model's without asking a second model.
- **The gain holds for a longer line.** The lighter model's clip was whole 1.7 s sooner for the short line and 1.8 s
  sooner for the long one. Both models take longer for a longer line: the current one sent nothing for 4.0 s, the
  lighter one sent sound from 0.6 s on, about six times faster than it plays. The game cuts a reply at 300
  characters; nothing longer than 171 was tried.
- **The words are right.** The two lighter clips a learner depends on most were read back by
  `openai/whisper-large-v3`, asked as the call server asks it: the suggested answer (8 words) and the long reply
  (31 words) came back word for word.
- **Cost.** The lighter clip cost 36% less for the short line and 30% less for the long one in these single tries
  (20% less on average in the rounds above, where its clips were longer).
- **Louder on one host.** OpenRouter served the lighter model from two hosts. The clip from "Google AI Studio"
  peaks at −3.3 dBFS, like the current model's (−2.2 and −1.7). The three from "Google" peak at −0.4 dBFS or at
  full scale: the suggested answer touches it on 18 samples (3 in a row at most), the long reply on 2. The one
  clip of that host in the second round did too. Whether that is heard is for the ear.
- **Measured, not heard.** The owner received the six clips on 2026-12-26: the same line by both models in the
  female voice (short and long), the suggested answer and the Spanish line on the lighter model.

## The lighter voice for live replies (built and deployed 2026-12-26)

Built at the owner's request after the first two voice rounds. Three more of the voices it can ask were then tried
on the lighter model with the product's own requests (third round above), which makes five of the six (bullet
"Voices" below), and the owner received the clips. On their word it was merged (`master` `98ec3473`) and deployed
the same day: `langquest-api` version `d415ad9d-574f-4fcc-9dc3-64b794d2d031` at 19:40 UTC, then
`langquest-moscow-pilot` version `e0d1243c-4f33-428b-9336-c904224dc6cf` at 19:41 UTC. The versions to roll back
to are in `docs/HANDOFF.md`, row "Conversation speed". The switch itself is checked by unit tests. On the deployed
Workers only free checks were run: the same answers as before on health, on refusals without a sign-in and on
origin rules, the same settings and secrets, no error counted, and the live code is byte for byte the build of
`master`. No paid request was sent through them, so nobody has yet heard the switch in a real call or in the game.

- **What moves.** A line a learner is waiting on and that is never stored. In a call: a reply or an opening line
  that no script holds, and a character's own line asked again through `POST /v1/speech/synthesize`. In Balade à
  Moscou: a resident's reply and the suggested answer (`/turn-audio`). These ask `google/gemini-3.8-flash-lite-tts`
  (`LIVE_VOICE_MODEL` in `packages/ai/src/speech/voices.ts`, `live` in `apps/api/moscow-pilot/speech.mjs`) with the
  same named voice and the same delivery instruction.
- **What stays.** Everything stored and heard again keeps `google/gemini-3.8-flash-tts`: the course's recordings, a
  call's scripted and prepared lines (shared approved clips, whose cache key holds the model), the narrator, and
  the game's scripted lines, words and narration in R2. No stored clip and no cache key changes. So in one call,
  or with one resident, a scripted line and a free reply are spoken by two models. Whether that is heard is for
  the owner's ear.
- **Safety net.** The lighter model is asked once. When it refuses the request or the voice, is busy or fails,
  sends something that is not usable sound (nothing, under a tenth of a second, a page that is not sound; in the
  game also silence), or sends a clip that is cut while it arrives, the current model speaks the line, with its
  usual retries in calls. Not when the key or the balance is refused, nor when the request is too large or ran out
  of time. In the game the second attempt is authorized and charged on its own, within the same place of the day,
  and the Worker's log says why (the kind of failure, never the line).
- **A clip is read inside its request.** The current model sends a clip at once; the lighter one sends its sound
  while it is made (first sound after 0.4 to 0.5 s, the rest over the next half second or more). The call client's
  time limit used to stop at the first bytes of an answer, so a clip that stalled midway had no limit at all and
  one that broke was an unnamed error. The limit, the caller's signal and the retries now cover the whole clip
  (`audio.speech` in `packages/ai/src/openrouter/client.ts`), for every voice request, the Studio's included. The
  game's own limit (35 s) already covered the clip; a cut clip is now named `transport` there instead of
  `unavailable` (or `storage` for a stored clip).
- **Only while somebody waits.** A second model is a second paid request, so it is asked only for a voice that
  will be heard. In a call: not once the call was hung up or the route ran out of time, not for a voice started
  on a draft of the line that was then written again, not for a turn the learner spoke over (the synthesizer is
  given the request's signal and each line's own; an independent review found these cases, which also wrote a
  ledger row for a request that never left). In the game: the two attempts share the 35 s one voice had, under the
  42 s the app waits. The safety net gets what is left, and is neither asked nor charged with less than 10 s left.
- **Not healed: a lighter model that hangs.** The request runs out of time as it does today (30 s in calls, 35 s
  in the game) and the reply stays without a voice. A shorter patience for the lighter model, with the current one
  behind it, is not built: its clip of 171 characters was whole after 2.5 s in one try, and a few more tries of
  long lines would say where to set it.
- **What the server says about a voice** (`capability.notes`, returned beside a clip) names both models: `model`,
  which the evidence is about, and `live_model` where the voice has one. A character's line asked again through
  `POST /v1/speech/synthesize` is a new clip each time, by the lighter model first: not always the model that
  spoke it in the call (the safety net may have, and a line of a mission's own script is spoken there by the model
  of the course's recordings).
- **Voices.** The six standard names the registry uses (`Aoede`, `Charon`, `Kore`, `Orus`, `Puck`, `Sulafat`) are
  in OpenRouter's catalog for both models, which list the same thirty. Five have answered on the lighter model:
  `Orus`, `Aoede`, `Puck` and `Charon` on 2026-12-26 (the rounds above), `Kore` on 2026-10-14 and 2026-11-11
  (`ai-capability-matrix.md`). `Sulafat` was never asked of it. It is the voice of `fr-fr-f-3` (French) and
  `ht-f-1` (Haitian Creole) in calls, so a free reply of those two would ask it there; a refusal is healed by the
  safety net, later than today's voice. (It also reads narration, which is stored and keeps the current model.)
  The three regional names (`en-gb-tutor-1`, `en-gb-tutor-14`, `fr-ca-tutor-1`) are in the catalog for neither
  model: they keep the current one until one of them has answered on the lighter one.
- **In the Russian course** the two voices are `Orus` (male) and `Aoede` (female), and the game's suggested answer
  is read by `Puck`. All three answered on the lighter model. How they sound beside the recorded lines of the same
  character is for the owner's ear.
- **History.** Until 2026-12-16 the registry's Gemini voices (`Kore`, `Charon`, `Aoede`) used this lighter model,
  and Russian was on another provider's voices. That day's commit `9fbfdd10` moved every voice to
  `google/gemini-3.8-flash-tts`; its reason is not written down.
- **Cost records.** The game's budget prices a live reply as the lighter model (`route: 'live'`) and the safety net
  as the current one. An API deployed without this change prices both as the current model, so the two Workers can
  be deployed, and rolled back, in either order. The API went first.

## Verified request shapes

Sent to the live API and answered on 2026-12-25, each as a stream:

- `openai/gpt-6-luna` and `anthropic/claude-haiku-5.5` with `reasoning: { effort: 'none' }` and a strict
  `response_format` JSON schema.
- `anthropic/claude-sonnet-5.5` and `google/gemini-3.8-flash` reject `effort: 'none'` (OpenRouter's catalog marks
  their thinking as mandatory).
- A streamed answer carries its `usage` (tokens and `cost`) in its last event without being asked for it: all 21
  answers of the test did, so a reply read as a stream is recorded with its real cost.

## Open

- The voices: the switch for live replies is deployed (section above). Still to come: the owner's ear in a real
  call and in a conversation of the game on the deployed Workers, where one character now speaks scripted lines
  with the current model and free replies with the lighter one, and where a clip of the host "Google" can be
  louder. Still untried on the lighter model: `Sulafat` (one French voice and the Haitian Creole female voice of
  calls). Not healed: a lighter model that hangs.
- Transcription: nothing to change on these figures. A learner's own recording (compressed, with room noise) is
  still unmeasured.
- Hints on GPT 6 Luna (0.87 s in one try, against 2.2–2.75 s on Haiku): a few more tries before changing the route.
- The language guard: 8 of 12 ordinary Russian lines were "inconclusive" for its heuristic, so most call replies also
  pay for the verifier model. It now runs beside the rest of the reply, not before it; its own latency is unmeasured.
- Busy hours, a learner's own network, and the Workers AI model called directly from the game Worker.

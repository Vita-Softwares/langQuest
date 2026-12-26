/**
 * What a spoken line is recorded to cost. Gemini speech bills the sound it returns (25 audio tokens a second), which
 * is nearly all of a clip's price; counting the text alone recorded a reply at a twentieth of its bill.
 *
 * The billed figures are those of 2026-12-26: one game line of 57 characters with a delivery instruction of 79,
 * four clips per model, then six clips of a third round (other voices, lines of 40 to 171 characters), each cost as
 * OpenRouter reported it (`docs/provider-matrix/provider-setup-and-cost.md` §3.1). No request leaves this file.
 */
import { describe, expect, it } from 'vitest';
import type { AiRequestRecord, AiRequestSink } from '../reasoner';
import { OpenRouterSpeechSynthesizer } from '../speech/tts';
import { mockFetch } from '../test-support/fakes';
import { OpenRouterClient, type SpeechRequest } from './client';
import { guessSpeechSeconds, PricingTable, speechTokensPerSecond } from './pricing';

const VOICE = 'google/gemini-3.8-flash-tts';
const LIGHTER = 'google/gemini-3.8-flash-lite-tts';
const LINE = 'Это будет стоить триста рублей. Хотите что-нибудь съесть?';
const DELIVERY = 'Native Russian from Moscow. Speak warmly, with a natural conversational rhythm.';
const PCM_24K = 'audio/pcm;rate=24000;channels=1';

/**
 * The record gives ranges: the current voice's clips ran 2.91 to 3.56 s and were billed $0.00067 to $0.00081, the
 * lighter voice's 3.60 to 4.32 s and $0.00055 to $0.00066. The sound is nearly all of a clip's price, so the
 * shortest clip is set beside the lowest bill and the longest beside the highest.
 */
const BILLED = [
  { model: VOICE, seconds: 2.91, usd: 0.00067 },
  { model: VOICE, seconds: 3.56, usd: 0.00081 },
  { model: LIGHTER, seconds: 3.6, usd: 0.00055 },
  { model: LIGHTER, seconds: 4.32, usd: 0.00066 },
] as const;

/**
 * The third round of that day, one try each: the characters of the line, the length of the clip, its cost. The
 * same game line on both models, a reply of four sentences on both, a suggested answer and a Spanish line.
 */
const THIRD_ROUND = [
  { model: LIGHTER, characters: 57, seconds: 3.68, usd: 0.00056 },
  { model: VOICE, characters: 57, seconds: 3.85, usd: 0.00088 },
  { model: LIGHTER, characters: 171, seconds: 11.8, usd: 0.0018 },
  { model: VOICE, characters: 171, seconds: 11.4, usd: 0.00259 },
  { model: LIGHTER, characters: 41, seconds: 4.28, usd: 0.00066 },
  { model: LIGHTER, characters: 40, seconds: 2.76, usd: 0.00043 },
] as const;

/** A clip of 16-bit PCM of that length. */
const sound = (seconds: number, rate = 24_000, channels = 1): Uint8Array => new Uint8Array(Math.round(seconds * rate) * channels * 2);

/** A client whose voice request is answered with `body`. */
const answering = (body: Uint8Array | string, contentType: string | null, pricing?: PricingTable) => {
  const { fetchImpl, calls } = mockFetch([{ match: (url) => url.endsWith('/audio/speech'), respond: () => new Response(body as BodyInit, { headers: contentType ? { 'content-type': contentType } : {} }) }]);
  return { client: new OpenRouterClient({ apiKey: 'sk-or-test', fetch: fetchImpl, sleep: async () => {}, ...(pricing ? { pricing } : {}) }), calls };
};

const cost = async (req: SpeechRequest, body: Uint8Array | string, contentType: string | null = PCM_24K, pricing?: PricingTable): Promise<number | null> =>
  (await answering(body, contentType, pricing).client.audio.speech(req)).estimatedCostUsd;

describe('what a spoken line is recorded to cost', () => {
  it('lands on the bill of each clip measured on 2026-12-26: at it or up to 5% above, never below', async () => {
    expect(LINE).toHaveLength(57);
    expect(DELIVERY).toHaveLength(79);
    for (const clip of BILLED) {
      const usd = await cost({ model: clip.model, input: LINE, voice: 'Orus', responseFormat: 'pcm', instructions: DELIVERY }, sound(clip.seconds));
      // A billed figure is written with two digits: it may stand for half a unit of the last one more.
      expect(usd, `${clip.model} ${clip.seconds} s`).toBeGreaterThanOrEqual(clip.usd + 0.000005);
      expect(usd, `${clip.model} ${clip.seconds} s`).toBeLessThanOrEqual(clip.usd * 1.05);
    }
  });

  it('holds for other lines and voices, a reply of four sentences included: at the figure billed or up to 5% above', async () => {
    for (const clip of THIRD_ROUND) {
      const usd = await cost({ model: clip.model, input: 'я'.repeat(clip.characters), responseFormat: 'pcm' }, sound(clip.seconds));
      const label = `${clip.model} ${clip.characters} characters ${clip.seconds} s`;
      // A figure is written with two digits and may stand for half a unit of the last one more: for two of these
      // clips the record could then be under the bill, by less than half a percent.
      expect(usd, label).toBeGreaterThanOrEqual(clip.usd);
      expect(usd, label).toBeLessThanOrEqual(clip.usd * 1.05);
    }
    // The longest clip, 11.80 s: 295 audio tokens and 171 characters.
    expect(await cost({ model: LIGHTER, input: 'я'.repeat(171), responseFormat: 'pcm' }, sound(11.8))).toBeCloseTo(171 * 0.0000005 + 295 * 0.000006, 10);
  });

  it('was a twentieth of that while only the text was counted', () => {
    const textOnly = new PricingTable().estimateSpeech(VOICE, LINE.length);
    expect(textOnly).toBeCloseTo(0.0000285, 10);
    for (const clip of BILLED) expect(clip.usd / textOnly!).toBeGreaterThan(19);
  });

  it('counts the sound in whole audio tokens, 25 a second, rounded up', async () => {
    const ask = { model: VOICE, input: 'Да.', responseFormat: 'pcm' } as const;
    const text = 3 * 0.0000005;
    // 0.28 s is 7 tokens exactly; 0.1 s is 2.5, billed as 3; one sample is one token.
    expect(await cost(ask, sound(0.28))).toBeCloseTo(text + 7 * 0.000009, 10);
    expect(await cost(ask, sound(0.1))).toBeCloseTo(text + 3 * 0.000009, 10);
    expect(await cost(ask, new Uint8Array(2))).toBeCloseTo(text + 0.000009, 10);
    // An answer with no sound in it is the text alone.
    expect(await cost(ask, new Uint8Array(0))).toBeCloseTo(text, 10);
  });

  it('measures the clip at the rate and channels its content type states, 24 kHz mono without them', async () => {
    const ask = { model: LIGHTER, input: LINE, responseFormat: 'pcm' } as const;
    const twoSeconds = LINE.length * 0.0000005 + 50 * 0.000006;
    expect(await cost(ask, sound(2))).toBeCloseTo(twoSeconds, 10);
    expect(await cost(ask, sound(2, 48_000, 2), 'audio/pcm;rate=48000;channels=2')).toBeCloseTo(twoSeconds, 10);
    expect(await cost(ask, sound(2, 16_000), 'audio/L16;rate=16000')).toBeCloseTo(twoSeconds, 10);
    for (const contentType of ['audio/pcm', 'application/octet-stream', null]) expect(await cost(ask, sound(2), contentType), String(contentType)).toBeCloseTo(twoSeconds, 10);
  });

  it('does not count the delivery instruction: the bill leaves less for the input than the text alone counts', async () => {
    const clip = sound(2.91);
    const plain = await cost({ model: VOICE, input: LINE, responseFormat: 'pcm' }, clip);
    const directed = await cost({ model: VOICE, input: LINE, responseFormat: 'pcm', instructions: DELIVERY }, clip);
    expect(directed).toBe(plain);
    // Sound of the 2.91 s clip: 73 tokens. Billed $0.00067: about $0.000013 is left for text and instruction together.
    const left = 0.00067 - 73 * 0.000009;
    expect(left).toBeLessThan(LINE.length * 0.0000005);
    // Counting the instruction's characters as well would pass the bill by 8%.
    expect((plain! + DELIVERY.length * 0.0000005) / 0.00067).toBeGreaterThan(1.08);
  });

  it('guesses the length from the text when the answer is not raw sound (errs on the dear side)', async () => {
    const ask = { model: VOICE, input: LINE, responseFormat: 'mp3' } as const;
    expect(guessSpeechSeconds(LINE)).toBeCloseTo(57 / 13 + 0.45, 10);
    const guessed = LINE.length * 0.0000005 + Math.ceil((57 / 13 + 0.45) * 25) * 0.000009;
    expect(await cost(ask, new Uint8Array(9_000), 'audio/mpeg')).toBeCloseTo(guessed, 10);
    // The size of a compressed clip says nothing: a tenth of the bytes is the same guess.
    expect(await cost(ask, new Uint8Array(900), 'audio/mpeg')).toBeCloseTo(guessed, 10);
    expect(await cost({ ...ask, responseFormat: 'pcm' }, '<html>busy</html>', 'text/html')).toBeCloseTo(guessed, 10);
    // Dearer than every clip heard of this line (2.91 to 4.32 s), and never under a second and a half.
    expect(guessSpeechSeconds(LINE)).toBeGreaterThan(4.32);
    expect(guessSpeechSeconds('Да.')).toBe(1.5);
    // Chinese, Japanese and Korean say about four characters a second.
    expect(guessSpeechSeconds('你好，今天天气怎么样？')).toBeCloseTo(11 / 4 + 0.45, 10);
  });

  it('leaves a model that bills characters alone as it was, whatever the clip', async () => {
    const ask = { model: 'microsoft/mai-voice-2.1-flash', input: 'Bonjour, ça va ?' } as const;
    const characters = ask.input.length * 0.000015;
    expect(await cost({ ...ask, responseFormat: 'mp3' }, new Uint8Array(20_000), 'audio/mpeg')).toBeCloseTo(characters, 10);
    expect(await cost({ ...ask, responseFormat: 'pcm' }, sound(3))).toBeCloseTo(characters, 10);
    expect(await cost({ model: 'unknown/voice', input: 'x', responseFormat: 'pcm' }, sound(1))).toBeNull();
  });

  it('knows the token rate by model family, not by a price that is not zero', async () => {
    expect(speechTokensPerSecond(VOICE)).toBe(25);
    expect(speechTokensPerSecond(LIGHTER)).toBe(25);
    expect(speechTokensPerSecond(`${LIGHTER}:nitro`)).toBe(25);
    expect(speechTokensPerSecond('google/gemini-3.8-flash')).toBeNull();
    expect(speechTokensPerSecond('elevenlabs/eleven-v3')).toBeNull();
    // Seed Audio's `completion` price is per second of sound (OpenRouter's catalog, 2026-12-26): twenty-five times
    // that per second would be wrong, so its clip is not counted here at all, as before.
    const pricing = new PricingTable();
    pricing.set({ model: 'bytedance-seed/seed-audio-1-0', promptUsd: 0, completionUsd: 0.0025, unit: 'character', source: 'live-models-endpoint' });
    expect(speechTokensPerSecond('bytedance-seed/seed-audio-1-0')).toBeNull();
    expect(await cost({ model: 'bytedance-seed/seed-audio-1-0', input: LINE, responseFormat: 'pcm' }, sound(3), PCM_24K, pricing)).toBe(0);
  });

  it('PricingTable.estimateSpeechClip: characters, plus whole audio tokens where the model bills them', () => {
    const p = new PricingTable();
    expect(p.estimateSpeechClip(VOICE, 57, 2.91)).toBeCloseTo(57 * 0.0000005 + 73 * 0.000009, 10);
    expect(p.estimateSpeechClip(LIGHTER, 57, 4.32)).toBeCloseTo(57 * 0.0000005 + 108 * 0.000006, 10);
    expect(p.estimateSpeechClip(VOICE, 57, 0)).toBeCloseTo(57 * 0.0000005, 10);
    expect(p.estimateSpeechClip(VOICE, 57, Number.NaN)).toBeCloseTo(57 * 0.0000005, 10);
    expect(p.estimateSpeechClip('hexgrad/kokoro-82m', 1000, 60)).toBeCloseTo(0.00062, 8);
    expect(p.estimateSpeechClip('unknown/voice', 10, 1)).toBeNull();
    // The two estimates made before a clip exists (the Studio's plan, the game's reservation) pass tokens themselves.
    expect(p.estimateSpeech(VOICE, 57, 73)).toBe(p.estimateSpeechClip(VOICE, 57, 2.91));
  });
});

describe('the ledger row of a spoken reply in a call', () => {
  it('carries the cost of the clip that was spoken', async () => {
    const records: AiRequestRecord[] = [];
    const sink: AiRequestSink = { record: (entry) => void records.push(entry) };
    const { client, calls } = answering(sound(3.56), PCM_24K);
    const tts = new OpenRouterSpeechSynthesizer({ client, sink });
    const out = await tts.synthesize(LINE, 'ru-RU', 'ru-m-1');
    const asked = String((calls[0]?.body as Record<string, unknown>).model);
    expect(out.synthetic).toBe(true);
    expect(records).toHaveLength(1);
    expect(records[0]).toMatchObject({ task: 'speech_synthesis', model: asked, success: true, inputTokens: 57 });
    // 3.56 s is 89 audio tokens, at the price of the model that was asked.
    const perToken = new PricingTable().get(asked)!.completionUsd;
    expect(perToken).toBeGreaterThan(0);
    expect(records[0]?.estimatedCostUsd).toBeCloseTo(57 * 0.0000005 + 89 * perToken, 10);
    // Not the text alone, which is what this row held before.
    expect(records[0]!.estimatedCostUsd! / (57 * 0.0000005)).toBeGreaterThan(19);
  });
});

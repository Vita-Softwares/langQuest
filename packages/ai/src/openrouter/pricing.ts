/**
 * OpenRouter pricing table. Seeded from `docs/provider-matrix/openrouter-models-snapshot-2026-10-14.json`
 * and refreshable at runtime from `GET /api/v1/models` (§12.3: never hard-code prices as truth —
 * the live `usage.cost` field wins whenever the provider reports it).
 */
import { isCreationVoiceModel as isGeminiSpeechModel } from '@langquest/contracts';

/** Billing unit of the `prompt` price: chat models per token, TTS per character, most STT per audio second. */
export type PricingUnit = 'token' | 'character' | 'second';

export interface ModelPricing {
  model: string;
  /** USD per unit of input (token / character / second). */
  promptUsd: number;
  /** USD per output token (0 for most speech models). */
  completionUsd: number;
  unit: PricingUnit;
  /** Where the number came from. */
  source: 'snapshot-2026-10-14' | 'live-models-endpoint' | 'manual';
}

const snap = (model: string, promptUsd: number, completionUsd: number, unit: PricingUnit): ModelPricing => ({
  model,
  promptUsd,
  completionUsd,
  unit,
  source: 'snapshot-2026-10-14',
});

/** Pricing for every model referenced by the default profiles and voice/STT registries. */
export const DEFAULT_PRICING: readonly ModelPricing[] = [
  // chat
  snap('anthropic/claude-haiku-5.5', 0.0000001, 0.0000005, 'token'),
  snap('anthropic/claude-sonnet-5.5', 0.000002, 0.00001, 'token'),
  snap('google/gemini-3.8-flash', 0.00000075, 0.00000375, 'token'),
  snap('google/gemini-3.5-flash-lite', 0.0000003, 0.0000025, 'token'),
  snap('deepseek/deepseek-v4.1-flash', 0.00000001584, 0.000000891, 'token'),
  snap('openai/gpt-5.4-mini', 0.00000075, 0.0000045, 'token'),
  snap('openai/gpt-5.4-nano', 0.0000002, 0.00000125, 'token'),
  snap('mistralai/mistral-small-2603', 0.00000015, 0.0000006, 'token'),
  // OpenAI GPT 6 family as listed in the OpenRouter catalog on 2026-11-11 (candidates for call dialogue; see the bench in
  // docs/provider-matrix/dialogue-models-2026-11-11.md).
  { model: 'openai/gpt-6-luna', promptUsd: 0.0000001, completionUsd: 0.0000005, unit: 'token', source: 'manual' },
  { model: 'openai/gpt-6.1-terra', promptUsd: 0.000001, completionUsd: 0.000005, unit: 'token', source: 'manual' },
  { model: 'openai/gpt-6.1-sol', promptUsd: 0.000002, completionUsd: 0.00001, unit: 'token', source: 'manual' },
  // speech-to-text
  snap('openai/whisper-large-v3', 0.0000075, 0, 'second'),
  snap('openai/whisper-large-v3-turbo', 0.00000333, 0, 'second'),
  snap('elevenlabs/scribe-v2', 0.00003055555555555, 0, 'second'),
  snap('google/gemini-3.5-transcribe', 0.000002, 0.000012, 'token'),
  snap('deepgram/nova-3', 0.0000716666666667, 0, 'second'),
  snap('mistralai/voxtral-mini-transcribe', 0.00005, 0, 'second'),
  snap('openai/gpt-4o-mini-transcribe', 0.00000125, 0.000005, 'token'),
  // text-to-speech
  snap('google/gemini-3.8-flash-lite-tts', 0.0000005, 0.000006, 'character'),
  snap('google/gemini-3.8-flash-tts', 0.0000005, 0.000009, 'character'),
  snap('elevenlabs/eleven-flash-v2.5', 0.00002, 0, 'character'),
  snap('elevenlabs/eleven-multilingual-v2', 0.00004, 0, 'character'),
  snap('elevenlabs/eleven-v3', 0.00004, 0, 'character'),
  snap('microsoft/mai-voice-2.1-flash', 0.000015, 0, 'character'),
  snap('microsoft/mai-voice-2.1', 0.000022, 0, 'character'),
  snap('hexgrad/kokoro-82m', 0.00000062, 0, 'character'),
  snap('x-ai/grok-voice-tts-1.0', 0.000015, 0, 'character'),
];

/** Minimal shape of a `/api/v1/models` row we care about. */
export interface ModelCatalogEntry {
  id: string;
  name?: string;
  pricing?: { prompt?: string | number; completion?: string | number; audio?: string | number } | null;
  architecture?: { input_modalities?: string[]; output_modalities?: string[]; modality?: string } | null;
  supported_voices?: string[] | null;
  supported_parameters?: string[] | null;
  context_length?: number | null;
}

export const inferPricingUnit = (entry: ModelCatalogEntry): PricingUnit => {
  const out = entry.architecture?.output_modalities ?? [];
  const input = entry.architecture?.input_modalities ?? [];
  if (out.includes('speech')) return 'character';
  if (out.includes('transcription') || (input.includes('audio') && !input.includes('text'))) {
    // Token-priced transcription models publish a non-zero completion price.
    const completion = Number(entry.pricing?.completion ?? 0);
    return completion > 0 ? 'token' : 'second';
  }
  return 'token';
};

/**
 * Audio tokens a speech model bills for each second of the sound it returns; null when it bills its sound another
 * way or not at all. Gemini speech: 25 a second. The eight clips billed on 2026-12-26 fit it (a 2.91 s clip $0.00067
 * and a 3.56 s clip $0.00081 at $9 per million tokens; 3.60 s $0.00055 and 4.32 s $0.00066 at $6).
 * The rate is known by model family and never read off a non-zero `completion` price: most speech models bill
 * characters only, and Seed Audio's `completion` price is per second of sound, not per token.
 */
export const speechTokensPerSecond = (model: string): number | null => (isGeminiSpeechModel(model.replace(/:[a-z]+$/i, '')) ? 25 : null);

/**
 * The length of a clip guessed from its text, for an answer whose sound cannot be measured: about 13 characters a
 * second (4 in Chinese, Japanese and Korean), a short pause, never under a second and a half. The same guess as
 * the Studio's plan and the game's reservation make before a clip exists; it counts more than the clips measured
 * so far (57 characters: 4.83 s guessed, 2.91 to 4.32 s heard).
 */
export const guessSpeechSeconds = (text: string): number => {
  const cps = /[\u3040-\u30ff\u3400-\u9fff\uac00-\ud7af]/u.test(text) ? 4 : 13;
  return Math.max(1.5, [...text].length / cps + 0.45);
};

/** Mutable in-memory pricing table with refresh support. */
export class PricingTable {
  private readonly byModel = new Map<string, ModelPricing>();

  constructor(seed: readonly ModelPricing[] = DEFAULT_PRICING) {
    for (const p of seed) this.byModel.set(p.model, p);
  }

  get(model: string): ModelPricing | null {
    return this.byModel.get(model) ?? this.byModel.get(model.replace(/:[a-z]+$/i, '')) ?? null;
  }

  set(pricing: ModelPricing): void {
    this.byModel.set(pricing.model, pricing);
  }

  list(): ModelPricing[] {
    return [...this.byModel.values()];
  }

  /** Merge rows from `/api/v1/models` (live values override the snapshot). */
  refreshFromCatalog(entries: readonly ModelCatalogEntry[]): number {
    let updated = 0;
    for (const entry of entries) {
      const prompt = Number(entry.pricing?.prompt ?? NaN);
      if (!Number.isFinite(prompt)) continue;
      const completion = Number(entry.pricing?.completion ?? 0);
      this.byModel.set(entry.id, {
        model: entry.id,
        promptUsd: prompt,
        completionUsd: Number.isFinite(completion) ? completion : 0,
        unit: inferPricingUnit(entry),
        source: 'live-models-endpoint',
      });
      updated += 1;
    }
    return updated;
  }

  /** Estimate for a chat completion. `null` when the model is unknown. */
  estimateChat(model: string, inputTokens: number, outputTokens: number): number | null {
    const p = this.get(model);
    if (!p || p.unit !== 'token') return null;
    return round(inputTokens * p.promptUsd + outputTokens * p.completionUsd);
  }

  /** Estimate for TTS by input characters (plus output tokens when the model bills them, e.g. Gemini TTS). */
  estimateSpeech(model: string, characters: number, outputTokens = 0): number | null {
    const p = this.get(model);
    if (!p) return null;
    return round(characters * p.promptUsd + outputTokens * p.completionUsd);
  }

  /**
   * Estimate for one clip a speech model returned: the characters of its text, plus its sound where the model bills
   * the sound by token (`speechTokensPerSecond`; whole tokens, rounded up). A model that bills characters only is
   * priced as by `estimateSpeech`, whatever the clip's length.
   *
   * The text of a delivery instruction is not added. Gemini speech bills its input by token, not by character: the
   * clips billed on 2026-12-26 (57 characters of text and 79 of instruction) leave about $0.00001 for all the input,
   * less than the $0.0000285 the text alone counts here. So this already counts 2 to 3% more than the bill, and
   * adding the instruction's characters would count 7 to 10% more.
   */
  estimateSpeechClip(model: string, characters: number, seconds: number): number | null {
    const rate = speechTokensPerSecond(model);
    // 0.28 s at 25 tokens a second is 7 tokens, not the 8 a rounding error in the product would make of it.
    const tokens = rate === null || !(seconds > 0) ? 0 : Math.ceil(seconds * rate - 1e-9);
    return this.estimateSpeech(model, characters, tokens);
  }

  /** Estimate for STT by audio seconds (second-priced) or tokens (token-priced). */
  estimateTranscription(model: string, audioSeconds: number | null, inputTokens: number | null, outputTokens: number | null): number | null {
    const p = this.get(model);
    if (!p) return null;
    if (p.unit === 'second') return audioSeconds === null ? null : round(audioSeconds * p.promptUsd);
    if (inputTokens === null) return null;
    return round(inputTokens * p.promptUsd + (outputTokens ?? 0) * p.completionUsd);
  }
}

const round = (usd: number): number => Math.round(usd * 1e9) / 1e9;

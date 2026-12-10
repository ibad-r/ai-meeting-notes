import { env } from "../../config/env.js";
import { AppError } from "../../utils/AppError.js";
import { buildMeetingAnalysisPrompt, type PromptContext } from "./ai.prompts.js";
import { withRetry } from "./ai.retry.js";
import { aiMeetingOutputSchema, type AiMeetingOutput } from "./ai.schema.js";

export interface AiAnalysisResult {
  output: AiMeetingOutput;
  modelUsed: string;
  promptTokens: number | null;
  completionTokens: number | null;
  latencyMs: number;
}

const DEFAULT_GEMINI_MODEL = "gemini-3.5-flash-lite";

const SUPPORTED_GEMINI_MODELS = new Set([
  "gemini-3.5-flash-lite",
  "gemini-3.5-flash",
  "gemini-3.5-pro",
  "gemini-3-flash",
  "gemini-3-pro",
]);

const resolveGeminiModel = (requestedModel?: string): string => {
  if (requestedModel && SUPPORTED_GEMINI_MODELS.has(requestedModel)) {
    return requestedModel;
  }
  if (env.GEMINI_MODEL && SUPPORTED_GEMINI_MODELS.has(env.GEMINI_MODEL)) {
    return env.GEMINI_MODEL;
  }
  return DEFAULT_GEMINI_MODEL;
};

const GEMINI_RESPONSE_SCHEMA = {
  type: "OBJECT",
  properties: {
    summary: { type: "STRING" },
    keyPoints: {
      type: "ARRAY",
      items: { type: "STRING" },
    },
    actionItems: {
      type: "ARRAY",
      items: {
        type: "OBJECT",
        properties: {
          text: { type: "STRING" },
          owner: { type: "STRING" },
        },
        required: ["text", "owner"],
      },
    },
    deadlines: {
      type: "ARRAY",
      items: { type: "STRING" },
    },
  },
  required: ["summary", "keyPoints", "actionItems", "deadlines"],
};

interface GeminiApiResponse {
  candidates?: Array<{
    content?: {
      parts?: Array<{ text?: string }>;
    };
  }>;
  usageMetadata?: {
    promptTokenCount?: number;
    candidatesTokenCount?: number;
  };
  error?: {
    code?: number;
    message?: string;
    status?: string;
  };
}

export const analyzeMeetingNotesWithGemini = async (
  ctx: PromptContext,
  requestedModel?: string,
): Promise<AiAnalysisResult> => {
  const apiKey = env.GEMINI_API_KEY;
  if (!apiKey) {
    throw new AppError(
      "GEMINI_API_KEY is not configured on the server. Add GEMINI_API_KEY to .env to enable AI summaries.",
      503,
      "AI_NOT_CONFIGURED",
    );
  }

  const modelUsed = resolveGeminiModel(requestedModel);
  const prompt = buildMeetingAnalysisPrompt(ctx);
  const startedAt = Date.now();

  const endpoint = `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(
    modelUsed,
  )}:generateContent?key=${encodeURIComponent(apiKey)}`;

  const data = await withRetry(
    async () => {
      const response = await fetch(endpoint, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          contents: [{ role: "user", parts: [{ text: prompt }] }],
          generationConfig: {
            temperature: 0.2,
            responseMimeType: "application/json",
            responseSchema: GEMINI_RESPONSE_SCHEMA,
          },
        }),
      });

      const json = (await response.json()) as GeminiApiResponse;

      if (!response.ok) {
        const retryable = response.status === 429 || response.status >= 500;
        const err = new AppError(
          json.error?.message || `Gemini API failed with status ${response.status}`,
          502,
          "AI_API_ERROR",
          { status: response.status, retryable },
        );
        throw err;
      }

      return json;
    },
    {
      maxAttempts: 3,
      baseDelayMs: 600,
      shouldRetry: (error) => {
        if (error instanceof AppError) {
          const details = error.details as { retryable?: boolean } | undefined;
          return details?.retryable === true;
        }
        return true;
      },
    },
  );

  const rawText = data.candidates?.[0]?.content?.parts?.[0]?.text;
  if (!rawText) {
    throw new AppError(
      "Gemini returned an empty response. Please try again.",
      502,
      "AI_EMPTY_RESPONSE",
    );
  }

  let parsedJson: unknown;
  try {
    parsedJson = JSON.parse(rawText);
  } catch {
    throw new AppError(
      "Gemini returned malformed JSON. Please retry.",
      502,
      "AI_INVALID_JSON",
    );
  }

  const validated = aiMeetingOutputSchema.safeParse(parsedJson);
  if (!validated.success) {
    throw new AppError(
      "AI response did not match the expected structure.",
      502,
      "AI_SCHEMA_MISMATCH",
      validated.error.issues,
    );
  }

  return {
    output: validated.data,
    modelUsed,
    promptTokens: data.usageMetadata?.promptTokenCount ?? null,
    completionTokens: data.usageMetadata?.candidatesTokenCount ?? null,
    latencyMs: Date.now() - startedAt,
  };
};

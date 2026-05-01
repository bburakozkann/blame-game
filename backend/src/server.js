import 'dotenv/config';
import cors from 'cors';
import express from 'express';
import OpenAI from 'openai';

const app = express();
const port = Number(process.env.PORT ?? 8787);
const modelDefault = process.env.OPENAI_MODEL ?? 'gpt-4.1-mini';
const modelDetective = process.env.OPENAI_MODEL_DETECTIVE ?? 'gpt-4.1';
const client = new OpenAI({ apiKey: process.env.OPENAI_API_KEY });
const corsAllowlist = parseCorsAllowlist(process.env.CORS_ALLOWED_ORIGINS);
const corsOptions = {
  origin(origin, callback) {
    if (isOriginAllowed(origin, corsAllowlist)) {
      callback(null, true);
      return;
    }
    callback(new Error(`Origin not allowed by CORS: ${origin}`));
  },
  methods: ['GET', 'POST', 'OPTIONS'],
  allowedHeaders: ['Content-Type'],
  maxAge: 86400,
};

app.use(cors(corsOptions));
app.options('*', cors(corsOptions));
app.use(express.json({ limit: '4mb' }));

app.get('/health', (_req, res) => res.json({ ok: true }));

app.post('/blame/ai', async (req, res) => {
  try {
    const { type, systemPrompt, prompt } = req.body ?? {};

    if (!process.env.OPENAI_API_KEY) {
      res.status(500).json({ error: 'OPENAI_API_KEY is missing' });
      return;
    }

    if (typeof type !== 'string' || typeof systemPrompt !== 'string' || typeof prompt !== 'string') {
      res.status(400).json({ error: 'type, systemPrompt, and prompt are required' });
      return;
    }

    const context = parsePromptContext(prompt);
    const requiresJson =
      type.startsWith('detective_') ||
      type.startsWith('kadi_') ||
      type.startsWith('phase_') ||
      type === 'final_reveal';
    const isPremiumNarrativeMode = requiresJson;
    const model = isPremiumNarrativeMode ? modelDetective : modelDefault;
    const maxTokens = isPremiumNarrativeMode
      ? 3000
      : (type === 'final_reveal' ? 1500 : 1000);
    const temperature = isPremiumNarrativeMode ? 0.78 : 0.86;

    console.log(`[${type}] model:${model} tokens:${maxTokens}`);

    const completion = await client.chat.completions.create({
      model,
      messages: [
        { role: 'system', content: buildSystemPrompt(systemPrompt, context) },
        { role: 'user', content: prompt },
      ],
      max_completion_tokens: maxTokens,
      temperature,
      ...(requiresJson ? { response_format: { type: 'json_object' } } : {}),
    });

    const text = completion.choices?.[0]?.message?.content?.trim() ?? '';
    if (!text) { res.status(502).json({ error: 'Empty response' }); return; }

    console.log(`[${type}] yanıt: ${text.length} karakter`);
    res.json({ text });

  } catch (error) {
    console.error('Hata:', error.message);
    res.status(500).json({ error: 'AI request failed' });
  }
});

app.listen(port, () => {
  console.log(`BLAME AI backend listening on port ${port}`);
  console.log(`Hakim: ${modelDefault} | Dedektif: ${modelDetective}`);
});

function parseCorsAllowlist(value) {
  if (!value || value.trim() === '') {
    return ['*'];
  }
  return value
      .split(',')
      .map((entry) => entry.trim())
      .filter(Boolean);
}

function isOriginAllowed(origin, allowlist) {
  if (!origin) {
    // Mobile apps, curl, and some local test clients send no Origin header.
    return true;
  }

  if (allowlist.includes('*')) {
    return true;
  }

  return allowlist.some((rule) => {
    if (rule.endsWith('*')) {
      return origin.startsWith(rule.slice(0, -1));
    }
    return origin === rule;
  });
}

function parsePromptContext(prompt) {
  try {
    return JSON.parse(prompt);
  } catch (_) {
    return {};
  }
}

function languageInstruction(language) {
  switch ((language || '').toString().trim().toLowerCase()) {
    case 'en':
      return 'Write in English.';
    case 'fr':
      return 'Écris en français.';
    case 'de':
      return 'Schreibe auf Deutsch.';
    case 'zh':
      return '用中文写。';
    case 'ko':
      return '한국어로 작성하세요.';
    case 'tr':
    default:
      return 'Türkçe yaz.';
  }
}

function buildSystemPrompt(systemPrompt, context) {
  return [
    systemPrompt,
    `CRITICAL: ${languageInstruction(context.language)} All your output must be in this language.`,
  ].join('\n');
}

/**
 * seed-audio-topics.ts  (idempotent, Storage-aware)
 *
 * For every ActivityTopic:
 *   1. Ensure the bucket exists and is public.
 *   2. Derive the MP3 filename from the existing audioUrl (or generate one).
 *   3. Generate the local MP3 with OpenAI TTS if the file is missing locally.
 *   4. Check Supabase Storage — upload only if the object is absent.
 *   5. Update the DB audioUrl if it changed (e.g. first run had PENDING: prefix).
 *
 * Usage (from backend/):
 *   npx ts-node --project tsconfig.json scripts/seed-audio-topics.ts
 *
 * Required env vars (backend/.env):
 *   OPENAI_API_KEY            – for TTS generation
 *   SUPABASE_URL              – https://<ref>.supabase.co
 *   SUPABASE_SERVICE_ROLE_KEY – from Supabase Dashboard → Settings → API
 *   DATABASE_URL              – already present
 */

import * as fs from 'fs';
import * as path from 'path';
import * as https from 'https';
import OpenAI from 'openai';
import { PrismaClient } from '@prisma/client';
import * as dotenv from 'dotenv';

dotenv.config({ path: path.join(__dirname, '../.env') });

// ── Config ────────────────────────────────────────────────────────────────────
const SUPABASE_URL = (process.env.SUPABASE_URL ?? '').replace(/\/$/, '');
const SVC_KEY = process.env.SUPABASE_SERVICE_ROLE_KEY ?? '';
const STORAGE_BUCKET = 'audio-topics';
const OUTPUT_DIR = path.join(__dirname, '../audio-topics');

if (!SUPABASE_URL || !SVC_KEY) {
  console.error(
    '❌ SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY must be set in backend/.env',
  );
  process.exit(1);
}

const openai = new OpenAI({ apiKey: process.env.OPENAI_API_KEY });
const prisma = new PrismaClient();

// ── Low-level HTTP helper ─────────────────────────────────────────────────────

function supabaseRequest(
  method: string,
  urlPath: string,
  body?: Buffer | string,
  extraHeaders: Record<string, string | number> = {},
): Promise<{ status: number; body: string }> {
  return new Promise((resolve, reject) => {
    const parsed = new URL(`${SUPABASE_URL}${urlPath}`);
    const options: https.RequestOptions = {
      hostname: parsed.hostname,
      path: parsed.pathname + parsed.search,
      method,
      headers: {
        Authorization: `Bearer ${SVC_KEY}`,
        apikey: SVC_KEY,
        ...extraHeaders,
      },
    };

    const req = https.request(options, (res) => {
      let data = '';
      res.on('data', (chunk: Buffer) => (data += chunk.toString()));
      res.on('end', () => resolve({ status: res.statusCode ?? 0, body: data }));
    });
    req.on('error', reject);

    if (body) req.write(body);
    req.end();
  });
}

// ── Bucket management ─────────────────────────────────────────────────────────

async function ensureBucket(): Promise<void> {
  const check = await supabaseRequest('GET', `/storage/v1/bucket/${STORAGE_BUCKET}`);

  if (check.status === 200) {
    const info = JSON.parse(check.body) as { public?: boolean };
    console.log(`  🪣  Bucket "${STORAGE_BUCKET}" exists (public=${info.public ?? false})`);
    return;
  }

  // Create as public bucket
  const payload = JSON.stringify({ id: STORAGE_BUCKET, name: STORAGE_BUCKET, public: true });
  const create = await supabaseRequest('POST', '/storage/v1/bucket', payload, {
    'Content-Type': 'application/json',
    'Content-Length': Buffer.byteLength(payload),
  });

  if (create.status < 300) {
    console.log(`  🪣  Bucket "${STORAGE_BUCKET}" created (public=true)`);
  } else {
    throw new Error(`Failed to create bucket: [${create.status}] ${create.body}`);
  }
}

// ── Storage object helpers ────────────────────────────────────────────────────

async function existsInStorage(filename: string): Promise<boolean> {
  const res = await supabaseRequest('HEAD', `/storage/v1/object/${STORAGE_BUCKET}/${filename}`);
  return res.status === 200;
}

async function uploadToStorage(localPath: string, filename: string): Promise<string> {
  const fileBuffer = fs.readFileSync(localPath);
  const res = await supabaseRequest(
    'POST',
    `/storage/v1/object/${STORAGE_BUCKET}/${filename}`,
    fileBuffer,
    {
      'Content-Type': 'audio/mpeg',
      'Content-Length': fileBuffer.length,
      'x-upsert': 'true', // idempotent: overwrite if exists
    },
  );

  if (res.status < 300) {
    return `${SUPABASE_URL}/storage/v1/object/public/${STORAGE_BUCKET}/${filename}`;
  }
  throw new Error(`Upload failed [HTTP ${res.status}]: ${res.body}`);
}

// ── TTS helper ────────────────────────────────────────────────────────────────

async function ensureLocalMp3(text: string, localPath: string): Promise<void> {
  if (fs.existsSync(localPath)) {
    console.log(`  📁 Local MP3 exists: ${path.basename(localPath)}`);
    return;
  }
  console.log(`  🎙️  TTS: "${text}"`);
  const response = await openai.audio.speech.create({
    model: 'tts-1',
    voice: 'alloy',
    input: text,
    response_format: 'mp3',
  });
  fs.writeFileSync(localPath, Buffer.from(await response.arrayBuffer()));
  console.log(`       Saved → ${path.relative(process.cwd(), localPath)}`);
}

function slugify(text: string): string {
  return text
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '');
}

/** Extract the object filename from an existing Supabase public URL, or generate one. */
function deriveFilename(topic: { sequence: number; title: string; audioUrl: string | null }): string {
  if (topic.audioUrl) {
    const fromUrl = topic.audioUrl.split('/').pop();
    if (fromUrl && fromUrl.endsWith('.mp3')) return fromUrl;
  }
  return `topic-${topic.sequence}-${slugify(topic.title)}.mp3`;
}

// ── Main ──────────────────────────────────────────────────────────────────────

async function main() {
  console.log('🌱 FlyLang — Audio Topics Seeder (Storage-aware)\n');

  fs.mkdirSync(OUTPUT_DIR, { recursive: true });

  // ── 0. Ensure bucket exists ─────────────────────────────────────────────────
  await ensureBucket();
  console.log();

  // ── 1. Process ALL topics (not just null audioUrl) ──────────────────────────
  const topics = await prisma.activityTopic.findMany({
    orderBy: { sequence: 'asc' },
    select: { id: true, sequence: true, title: true, prompt: true, audioUrl: true },
  });

  console.log(`Found ${topics.length} topic(s) total:\n`);

  let uploaded = 0;
  let skipped = 0;

  for (const topic of topics) {
    const filename = deriveFilename(topic);
    const localPath = path.join(OUTPUT_DIR, filename);
    const expectedUrl = `${SUPABASE_URL}/storage/v1/object/public/${STORAGE_BUCKET}/${filename}`;

    console.log(`[${topic.sequence}] ${topic.title}  →  ${filename}`);

    // ── Step A: Ensure local MP3 ─────────────────────────────────────────────
    await ensureLocalMp3(topic.prompt ?? topic.title, localPath);

    // ── Step B: Check Storage; upload only if absent ─────────────────────────
    const inStorage = await existsInStorage(filename);

    if (inStorage) {
      console.log(`  ☁️  Already in Storage — skip upload`);
      skipped++;
    } else {
      const publicUrl = await uploadToStorage(localPath, filename);
      console.log(`  ☁️  Uploaded → ${publicUrl}`);
      uploaded++;
    }

    // ── Step C: Update DB if URL changed ─────────────────────────────────────
    if (topic.audioUrl !== expectedUrl) {
      await prisma.activityTopic.update({
        where: { id: topic.id },
        data: { audioUrl: expectedUrl },
      });
      console.log(`  💾 DB updated → ${expectedUrl}`);
    } else {
      console.log(`  💾 DB url unchanged`);
    }

    console.log();
  }

  console.log(`✅ Done  |  uploaded: ${uploaded}  |  skipped: ${skipped}`);
}

main()
  .catch((err: Error) => {
    console.error('\n❌ Seeder failed:', err.message);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());

// Derives candidate Supabase anon/service_role JWTs from the project JWT_SECRET
// and tests them against the Supabase Storage health endpoint.
import crypto from 'crypto';
import https from 'https';
import { readFileSync } from 'fs';
import { join, dirname } from 'path';
import { fileURLToPath } from 'url';

const __dirname = dirname(fileURLToPath(import.meta.url));
const env = readFileSync(join(__dirname, '../.env'), 'utf8');
const secret = env.match(/^JWT_SECRET=(.+)$/m)?.[1]?.trim() ?? '';
const supabaseUrl = env.match(/^SUPABASE_URL=(.+)$/m)?.[1]?.trim() ?? '';

if (!secret) { console.error('JWT_SECRET not found'); process.exit(1); }

function makeJwt(payload) {
  const h = Buffer.from(JSON.stringify({ alg: 'HS256', typ: 'JWT' })).toString('base64url');
  const b = Buffer.from(JSON.stringify(payload)).toString('base64url');
  const s = crypto.createHmac('sha256', secret).update(`${h}.${b}`).digest('base64url');
  return `${h}.${b}.${s}`;
}

const anonKey = makeJwt({ role: 'anon', iss: 'supabase', iat: 1609459200, exp: 4765132800 });
const svcKey  = makeJwt({ role: 'service_role', iss: 'supabase', iat: 1609459200, exp: 4765132800 });

function httpGet(url, apiKey) {
  return new Promise((resolve) => {
    const options = {
      headers: { apikey: apiKey, Authorization: `Bearer ${apiKey}` },
      timeout: 5000,
    };
    const req = https.get(url, options, (res) => {
      let body = '';
      res.on('data', (d) => (body += d));
      res.on('end', () => resolve({ status: res.statusCode, body }));
    });
    req.on('error', (e) => resolve({ status: 0, body: e.message }));
    req.on('timeout', () => { req.destroy(); resolve({ status: 0, body: 'timeout' }); });
  });
}

console.log('Testing derived keys against Supabase Storage health...\n');

const health = await httpGet(`${supabaseUrl}/storage/v1/health`, anonKey);
console.log(`Health check: HTTP ${health.status} → ${health.body}`);

if (health.status === 200) {
  console.log('\n✅ JWT_SECRET matches Supabase project JWT secret!');
  console.log('\nDerived keys (safe to set in .env):');
  console.log(`SUPABASE_ANON_KEY=${anonKey}`);
  console.log(`SUPABASE_SERVICE_ROLE_KEY=${svcKey}`);
} else {
  console.log('\n❌ JWT_SECRET does NOT match Supabase project JWT secret.');
  console.log('Keys must be retrieved from Supabase Dashboard → Settings → API.');
}

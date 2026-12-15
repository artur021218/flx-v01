const http = require('http');
const wsUrl = 'ws://127.0.0.1:59219/cijTHS4gL6I=/ws';
const ws = new WebSocket(wsUrl);
let id = 0;
const pending = new Map();
ws.addEventListener('message', (ev) => {
  const m = JSON.parse(ev.data);
  if (m.id && pending.has(m.id)) { pending.get(m.id)(m); pending.delete(m.id); }
});
const send = (method, params) => new Promise((res) => {
  const mid = ++id;
  pending.set(mid, res);
  ws.send(JSON.stringify({ jsonrpc: '2.0', id: mid, method, params }));
});
(async () => {
  await new Promise(r => ws.addEventListener('open', r));
  const vm = await send('getVM');
  const isoId = vm.result.isolates?.[0]?.id;
  console.log('ISOLATE:', isoId);
  if (isoId) {
    const evals = await send('evaluate', { isolateId: isoId, targetId: 'libraryRoot', expression: '0' });
    console.log('EVAL:', JSON.stringify(evals).slice(0, 300));
  } else {
    const ext = await send('getIsolate', {});
    console.log('NO ISOLATE');
  }
  ws.close();
})().catch(e => { console.error('ERR', e.message); process.exit(1); });

// Testa o firestore.rules no emulador (sem dependências npm, só Node 18+).
//
//   firebase emulators:exec --only firestore --project demo-oflite \
//     "node test/firestore_rules/rules_test.mjs"
//
// Requer Java (ex.: o do Android Studio em JAVA_HOME).
import assert from 'node:assert/strict';

const host = process.env.FIRESTORE_EMULATOR_HOST;
assert.ok(host, 'Rode via firebase emulators:exec');
const root = 'projects/demo-oflite/databases/(default)/documents';
const api = `http://${host}/v1/${root}`;

// O emulador aceita JWT sem assinatura.
const b64 = (o) => Buffer.from(JSON.stringify(o)).toString('base64url');
const token = (uid) => `${b64({ alg: 'none' })}.${b64({ sub: uid, user_id: uid })}.`;

const str = (o) => ({
  fields: Object.fromEntries(Object.entries(o).map(([k, v]) => [k, { stringValue: v }])),
});

async function call(method, path, auth, body) {
  const res = await fetch(`${api}${path}`, {
    method,
    headers: auth ? { Authorization: `Bearer ${auth === 'admin' ? 'owner' : token(auth)}` } : {},
    body: body && JSON.stringify(body),
  });
  return { status: res.status, body: await res.text() };
}

let failures = 0;
async function check(name, allowed, method, path, auth, body) {
  const { status, body: text } = await call(method, path, auth, body);
  const ok = allowed ? status === 200 : status === 403;
  if (!ok) failures++;
  console.log(`${ok ? 'ok  ' : 'FAIL'} ${allowed ? 'permite' : 'nega   '} ${name}${ok ? '' : ` -> ${status} ${text}`}`);
}

const base = '/EMPRESAS/ana/USERS/ana';
// Todos os caminhos que o app usa.
const paths = [
  'ORCAMENTOS/1',
  'ORCAMENTOS/1/ITENS/a',
  'ORCAMENTOS/1/OBSERVACAO/a',
  'ORCAMENTOS/1/RECIBOS/a',
  'ORCAMENTOS/1/RECIBOS/a/PAGAMENTOS/a',
  'ORCAMENTOS/1/COMPROVANTES/a',
  'ORCAMENTOS/1/NOTASFISCAIS/a',
  'INFOPDF/INFORMATION',
  'COMENTARIOS/a',
  'PRICELIST/a',
  'CHAT_SESSIONS/a',
  'CHAT_SESSIONS/a/MESSAGES/a',
  'NOTIFICACOES/a',
  'FCM/token',
].map((p) => `${base}/${p}`);
paths.push('/EMPRESAS/ana/CONFIG/CHAT_SCRIPT');

for (const p of paths) {
  await check(`dono grava ${p}`, true, 'PATCH', p, 'ana', str({ A: 'x' }));
  await check(`dono lê ${p}`, true, 'GET', p, 'ana');
  await check(`outro lê ${p}`, false, 'GET', p, 'bia');
  await check(`outro grava ${p}`, false, 'PATCH', p, 'bia', str({ A: 'y' }));
  await check(`outro apaga ${p}`, false, 'DELETE', p, 'bia');
  await check(`anônimo lê ${p}`, false, 'GET', p, null);
}

await check('lista EMPRESAS', false, 'GET', '/EMPRESAS', 'bia');
await check('dono lista orçamentos', true, 'GET', `${base}/ORCAMENTOS`, 'ana');

await check('cria o próprio perfil', true, 'PATCH', '/USUARIOS/ana', 'ana', str({ USER: 'ana' }));
await check('lê o próprio perfil', true, 'GET', '/USUARIOS/ana', 'ana');
await check('lê perfil alheio', false, 'GET', '/USUARIOS/ana', 'bia');
await check('grava perfil alheio', false, 'PATCH', '/USUARIOS/ana', 'bia', str({ USER: 'ana' }));
await check('perfil com USER de outro', false, 'PATCH', '/USUARIOS/bia', 'bia', str({ USER: 'ana' }));
await check('lista todos os perfis', false, 'GET', '/USUARIOS', 'bia');

const whereUser = (uid) => ({
  structuredQuery: {
    from: [{ collectionId: 'USUARIOS' }],
    where: { fieldFilter: { field: { fieldPath: 'USER' }, op: 'EQUAL', value: { stringValue: uid } } },
  },
});
await check('consulta o próprio perfil', true, 'POST', ':runQuery', 'ana', whereUser('ana'));
await check('consulta perfil alheio', false, 'POST', ':runQuery', 'bia', whereUser('ana'));

await check('cliente lê SHARE_LINKS', false, 'GET', '/SHARE_LINKS/x', 'ana');

// Esperado negado: o app usa o fallback.
for (const id of ['ITENS', 'RECIBOS', 'PAGAMENTOS']) {
  await check(`collectionGroup ${id}`, false, 'POST', ':runQuery', 'ana', {
    structuredQuery: { from: [{ collectionId: id, allDescendants: true }] },
  });
}

console.log(failures ? `\n${failures} falha(s)` : '\nTudo certo.');
process.exit(failures ? 1 : 0);

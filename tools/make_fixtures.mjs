// Photographie les réponses du vrai serveur pour les tests de l'app.
//   1. cd server && TEST_PAYMENTS=1 RATE_LIMITS=off npm run dev
//   2. node tools/make_fixtures.mjs http://localhost:8080
import { mkdir, writeFile } from 'node:fs/promises';
const base = process.argv[2] ?? 'http://localhost:8080';
const out = new URL('../app/test/fixtures/', import.meta.url);
await mkdir(out, { recursive: true });
let token;
const call = async (method, path, body) => {
  const r = await fetch(base + path, { method, headers: { 'content-type': 'application/json', ...(token && { authorization: `Bearer ${token}` }) }, body: body && JSON.stringify(body) });
  if (!r.ok) throw new Error(`${path} ${r.status} ${await r.text()}`);
  return r.json();
};
const save = (name, data) => writeFile(new URL(`${name}.json`, out), `${JSON.stringify(data, null, 1)}\n`);
for (const lang of ['fr', 'en']) {
  token = undefined;
  const s = await call('POST', '/api/session', {});
  token = s.token;
  if (lang === 'fr') await save('session', { ...s, token: 'jeton-de-test' });
  const catalog = await call('GET', `/api/catalog?lang=${lang}`);
  await save(`catalog_${lang}`, { ...catalog, site: 'totallynotguilty.app' });
  const info = catalog.cases[0];
  let game = await call('POST', '/api/games', { caseId: info.id, lang });
  await save(`game_new_${lang}`, game);
  const path = `/api/games/${game.id}`;
  for (const h of info.hotspots) await call('POST', `${path}/search`, { hotspot: h.id });
  for (const p of info.suspects) game = await call('POST', `${path}/open`, { suspectId: p.id });
  const reply = await call('POST', `${path}/ask`, { suspectId: info.suspects[1].id, text: lang === 'fr' ? 'Tu étais où ?' : 'Where were you?' });
  await save(`reply_${lang}`, reply);
  await save(`game_mid_${lang}`, reply.game);
  const s0 = info.suspects[0];
  const end = await call('POST', `${path}/accuse`, { suspectId: s0.id, motiveId: s0.motives[0].id, evidenceId: 'none' });
  await save(`verdict_${lang}`, end);
}
console.log('Réponses enregistrées dans app/test/fixtures');

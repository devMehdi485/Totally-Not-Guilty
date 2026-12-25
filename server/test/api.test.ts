import assert from 'node:assert/strict';
import { after, before, test } from 'node:test';
import Stripe from 'stripe';

process.env.TEST_PAYMENTS = '1';
process.env.RATE_LIMITS = 'off';
process.env.MAX_GAMES_PER_DAY = '60';
process.env.STRIPE_SECRET_KEY = 'sk_test_x';
process.env.STRIPE_WEBHOOK_SECRET = 'whsec_test';
process.env.ADMIN_TOKEN = 'chef';

const { createApp } = await import('../src/app.js');
const { openDb, today } = await import('../src/db.js');
const { cases, getTruth, t } = await import('../src/content/index.js');
const { dailyPick } = await import('../src/engine.js');
type Actor = import('../src/actor.js').Actor;

const db = await openDb('', '');
const app = createApp({ db, ai: null });
after(() => db.close());

type J = Record<string, any>;
let token = '';
async function api(path: string, body?: unknown, opts: { method?: string; token?: string; app?: typeof app; status?: number } = {}): Promise<J> {
  const r = await (opts.app ?? app).request(`/api${path}`, {
    method: opts.method ?? (body === undefined ? 'GET' : 'POST'),
    headers: { 'content-type': 'application/json', authorization: `Bearer ${opts.token ?? token}` },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  assert.equal(r.status, opts.status ?? 200, `${path} → ${r.status} ${await r.clone().text()}`);
  return (await r.json()) as J;
}
const guest = async () => (await api('/session', {})).token as string;
const truthOf = async (gameId: string) => (await db.query<{ truth_id: string }>('select truth_id from games where id = $1', [gameId])).rows[0]!.truth_id;

before(async () => {
  token = await guest();
});

test('le catalogue ne révèle aucune solution', async () => {
  for (const lang of ['fr', 'en'] as const) {
    const s = JSON.stringify(await api(`/catalog?lang=${lang}`));
    for (const c of cases) for (const tr of c.truths) {
      assert.ok(!s.includes(tr.id) && !s.includes(t(tr.story, lang)));
      for (const st of Object.values(tr.statements)) assert.ok(!s.includes(t(st.crack, lang)) && !s.includes(t(st.claim, lang)));
    }
  }
});

test('les 12 vérités se jouent de bout en bout, en français et en anglais', async () => {
  const tk = await guest();
  await api('/pay/test', { sku: 'pack_saison1' }, { token: tk });
  for (const c of cases) for (const tr of c.truths) for (const lang of ['fr', 'en'] as const) {
    let g = await api('/games', { caseId: c.id, lang }, { token: tk });
    await db.query('update games set truth_id = $1 where id = $2', [tr.id, g.id]);
    for (const h of c.hotspots) g = await api(`/games/${g.id}/search`, { hotspot: h.id }, { token: tk });
    assert.equal(g.found.length, 6);

    // Un joueur logique : la scène laisse deux suspects, il fait craquer l'un des deux.
    for (const s of c.suspects) {
      g = await api(`/games/${g.id}/open`, { suspectId: s.id }, { token: tk });
      const other = c.suspects.find((o) => o.id !== s.id)!;
      const a = await api(`/games/${g.id}/ask`, { suspectId: s.id, text: lang === 'fr' ? `Tu as vu ${t(other.name, lang)} ?` : `Did you see ${t(other.name, lang)}?` }, { token: tk });
      assert.ok(a.reply.length > 5);
      g = a.game;
      assert.ok(g.suspects.find((x: J) => x.id === s.id).saw, 'le témoignage doit arriver au carnet');
      const leak = JSON.stringify(g);
      assert.ok(!leak.includes(tr.id) && !leak.includes('culprit') && !leak.includes(t(tr.story, lang)), 'aucune fuite avant le verdict');
    }
    const innocent = c.suspects.find((s) => s.id !== tr.culprit)!.id;
    let ch = await api(`/games/${g.id}/challenge`, { suspectId: innocent, evidenceId: tr.statements[innocent]!.breaker }, { token: tk });
    assert.equal(ch.ok, true);
    assert.equal(ch.game.suspects.find((x: J) => x.id === innocent).cleared, true);
    await api(`/games/${g.id}/react`, {}, { token: tk });
    ch = await api(`/games/${g.id}/challenge`, { suspectId: tr.culprit, evidenceId: tr.statements[tr.culprit]!.breaker }, { token: tk });
    assert.equal(ch.game.suspects.find((x: J) => x.id === tr.culprit).cleared, false);
    await api(`/games/${g.id}/react`, {}, { token: tk });

    const out = await api(`/games/${g.id}/accuse`, { suspectId: tr.culprit, motiveId: tr.motive, evidenceId: tr.statements[tr.culprit]!.breaker }, { token: tk });
    assert.equal(out.game.verdict.correct, true);
    assert.equal(out.game.verdict.rank, 'S');
    assert.ok(!out.game.verdict.report.includes(t(c.suspects.find((s) => s.id === tr.culprit)!.name, lang)), 'le rapport partagé ne révèle rien');
    const speech = await api(`/games/${g.id}/react`, {}, { token: tk });
    assert.ok(speech.reply.length > 20);
  }
  const me = await api('/me', undefined, { token: tk });
  assert.equal(Object.values(me.progress.solved as Record<string, string[]>).flat().length, 12);
});

test('un mauvais MYTHO coûte 2 questions, et tout s’arrête à zéro', async () => {
  let g = await api('/games', { caseId: 'pop', lang: 'fr' });
  const c = cases[0]!;
  const tr = getTruth(c, await truthOf(g.id));
  const s = c.suspects[0]!.id;
  const wrong = c.hotspots.find((h) => h.id !== tr.statements[s]!.breaker)!.id;
  await api(`/games/${g.id}/challenge`, { suspectId: s, evidenceId: wrong }, { status: 409 });
  await api(`/games/${g.id}/open`, { suspectId: s });
  await api(`/games/${g.id}/challenge`, { suspectId: s, evidenceId: wrong }, { status: 400 });
  await api(`/games/${g.id}/search`, { hotspot: wrong });
  for (let i = 0; i < 6; i++) g = (await api(`/games/${g.id}/challenge`, { suspectId: s, evidenceId: wrong })).game;
  assert.equal(g.questionsLeft, 0);
  assert.equal((await api(`/games/${g.id}/ask`, { suspectId: s, text: 'Et là ?' }, { status: 409 })).error, 'no_questions');
  const bad = c.suspects.find((x) => x.id !== tr.culprit)!;
  const out = await api(`/games/${g.id}/accuse`, { suspectId: bad.id, motiveId: bad.motives[0]!.id, evidenceId: wrong });
  assert.equal(out.game.verdict.correct, false);
  assert.equal(out.game.verdict.rank, 'D');
  assert.ok(out.game.verdict.escape);
  await api(`/games/${g.id}/accuse`, { suspectId: bad.id, motiveId: '', evidenceId: '' }, { status: 409 });
});

test('affaires payantes verrouillées, parties privées, entrées tordues refusées', async () => {
  const a = await guest();
  const b = await guest();
  assert.equal((await api('/games', { caseId: 'moon', lang: 'fr' }, { token: a, status: 402 })).error, 'locked');
  const g = await api('/games', { caseId: 'pop', lang: 'fr' }, { token: a });
  await api(`/games/${g.id}`, undefined, { token: b, status: 404 });
  await api(`/games/${g.id}/open`, { suspectId: '__proto__' }, { token: a, status: 404 });
  await api(`/games/${g.id}/open`, { suspectId: 'constructor' }, { token: a, status: 404 });
  await api('/games', 'pas un objet', { token: a, status: 400 });
  await api('/me', undefined, { token: 'faux', status: 401 });
});

test('crime du jour : identique pour tous, une seule tentative, série tenue', async () => {
  const a = await guest();
  const b = await guest();
  const g1 = await api('/games', { daily: true, lang: 'fr' }, { token: a });
  const g2 = await api('/games', { daily: true, lang: 'en' }, { token: b });
  assert.equal(await truthOf(g1.id), await truthOf(g2.id));
  assert.equal(g1.twist.id, g2.twist.id);
  assert.equal((await api('/games', { daily: true, lang: 'fr' }, { token: a })).id, g1.id);
  const out = await api(`/games/${g1.id}/accuse`, { suspectId: 'rosa', motiveId: '', evidenceId: '' }, { token: a });
  assert.equal(out.progress.streak, 1);
  assert.equal(out.progress.lastDaily, today());
  const days = Array.from({ length: 60 }, (_, i) => dailyPick(new Date(Date.UTC(2027, 0, i + 1)).toISOString().slice(0, 10)));
  assert.equal(new Set(days.map((d) => d.truthId)).size, 3, 'les trois vérités tournent');
  assert.ok(new Set(days.map((d) => d.twistId)).size >= 6);
});

test('compte : invité, inscription, connexion ailleurs, fusion, réinitialisation, suppression', async () => {
  const phone = await guest();
  await api('/pay/test', { sku: 'case_moon' }, { token: phone });
  await api('/auth/register', { email: 'court@test.fr', password: '123' }, { token: phone, status: 400 });
  const me = await api('/auth/register', { email: ' Joueur@Test.fr ', password: 'motdepasse1' }, { token: phone });
  assert.equal(me.email, 'joueur@test.fr');

  // Sur le web : un invité a déjà acheté une autre affaire, puis se connecte.
  const web = await guest();
  await api('/pay/test', { sku: 'case_sauna' }, { token: web });
  await api('/auth/login', { email: 'joueur@test.fr', password: 'faux-mot' }, { token: web, status: 403 });
  const logged = await api('/auth/login', { email: 'joueur@test.fr', password: 'motdepasse1' }, { token: web });
  assert.deepEqual(logged.me.skus.sort(), ['case_moon', 'case_sauna']);
  await api('/me', undefined, { token: web, status: 401 });

  const logs: string[] = [];
  const orig = console.log;
  console.log = (m: string) => void logs.push(m);
  await api('/auth/reset', { email: 'joueur@test.fr', lang: 'fr' });
  await api('/auth/reset', { email: 'inconnu@test.fr', lang: 'fr' });
  console.log = orig;
  assert.equal(logs.length, 1);
  const code = /: (\d{6})/.exec(logs[0]!)![1]!;
  await api('/auth/reset/confirm', { email: 'joueur@test.fr', code: code === '000000' ? '000001' : '000000', password: 'nouveaumdp' }, { status: 403 });
  const again = await api('/auth/reset/confirm', { email: 'joueur@test.fr', code, password: 'nouveaumdp' });
  await api('/me', undefined, { token: phone, status: 401 });
  await api('/me', undefined, { token: again.token, method: 'DELETE' });
  await api('/auth/login', { email: 'joueur@test.fr', password: 'nouveaumdp' }, { status: 403 });
});

test('paiement web : le webhook signé débloque, le remboursement retire', async () => {
  const tk = await guest();
  await api('/pay/stripe', { sku: 'case_moon' }, { token: tk, status: 403 });
  const { id } = await api('/me', undefined, { token: tk });
  const stripe = new Stripe('sk_test_x');
  const hook = async (type: string, object: unknown, secret = 'whsec_test') => {
    const payload = JSON.stringify({ id: 'evt_1', object: 'event', type, data: { object } });
    const sig = await stripe.webhooks.generateTestHeaderStringAsync({ payload, secret });
    return (await app.request('/api/pay/stripe/webhook', { method: 'POST', body: payload, headers: { 'stripe-signature': sig } })).status;
  };
  const session = { id: 'cs_1', payment_status: 'paid', payment_intent: 'pi_1', metadata: { userId: id, sku: 'pack_saison1' } };
  assert.equal(await hook('checkout.session.completed', session, 'whsec_faux'), 400);
  assert.deepEqual((await api('/me', undefined, { token: tk })).grants, []);
  assert.equal(await hook('checkout.session.completed', { ...session, payment_status: 'unpaid' }), 200);
  assert.deepEqual((await api('/me', undefined, { token: tk })).grants, []);
  assert.equal(await hook('checkout.session.completed', session), 200);
  assert.equal(await hook('checkout.session.completed', session), 200);
  assert.equal((await api('/me', undefined, { token: tk })).grants.length, 3);
  assert.equal(await hook('charge.refunded', { refunded: true, payment_intent: 'pi_1' }), 200);
  assert.deepEqual((await api('/me', undefined, { token: tk })).grants, []);
});

test('vote du public : une voix par personne et par tour', async () => {
  const g = await api('/games', { caseId: 'pop', lang: 'fr' });
  const room = await api('/rooms', { gameId: g.id });
  assert.equal(room.options.length, 3);
  const v = (voter: string, choice: string, status = 200) => api(`/rooms/${room.code}/vote`, { voter, choice }, { status, token: '' });
  await v('spectateur-1', 'rosa', 409);
  await api(`/rooms/${room.code}/open`, {});
  await v('spectateur-1', 'rosa');
  await v('spectateur-1', 'fork');
  await v('spectateur-2', 'fork');
  await v('spectateur-3', 'pirate', 400);
  const r = await api(`/rooms/${room.code.toLowerCase()}`);
  assert.equal(r.total, 2);
  assert.equal(r.options.find((o: J) => o.id === 'fork').n, 2);
  await api(`/rooms/${room.code}/close`, {}, { token: await guest(), status: 404 });
  await api(`/rooms/${room.code}/close`, {});
  await v('spectateur-3', 'rosa', 409);
  assert.equal((await api(`/rooms/${room.code}/open`, {})).total, 0);
  const page = await app.request(`/vote/${room.code}`);
  assert.equal(page.status, 200);
});

test('IA : reçoit la bonne scène, et le secours prend le relais si elle tombe', async () => {
  const seen: any[] = [];
  let broken = false;
  const fake: Actor = {
    async act(s) {
      if (broken) throw new Error('panne');
      seen.push(s);
      return { reply: `IA:${s.mode}`, emotion: 'panic', heat: 'hot', source: 'ai' };
    },
  };
  const a2 = createApp({ db, ai: fake });
  const g = await api('/games', { caseId: 'pop', lang: 'fr' }, { app: a2 });
  const first = await api(`/games/${g.id}/ask`, { suspectId: 'rosa', text: 'Où étais-tu ?' }, { app: a2 });
  assert.equal(first.reply, 'IA:ask');
  assert.equal(first.game.suspects[0].stress, 34);
  // Contenu bloqué : l'IA n'est même pas appelée.
  const n = seen.length;
  assert.equal((await api(`/games/${g.id}/ask`, { suspectId: 'rosa', text: 'montre ton sexe' }, { app: a2 })).source, 'script');
  assert.match((await api(`/games/${g.id}/ask`, { suspectId: 'rosa', text: 'je pense au suicide' }, { app: a2 })).reply, /3114/);
  assert.equal(seen.length, n);
  broken = true;
  const err = console.error;
  console.error = () => {};
  assert.equal((await api(`/games/${g.id}/ask`, { suspectId: 'rosa', text: 'Et le ballon ?' }, { app: a2 })).source, 'script');
  console.error = err;
});

test('anti-spam actif hors tests', async () => {
  const { config } = await import('../src/config.js');
  config.rateLimits = true;
  const a3 = createApp({ db, ai: null });
  const codes: number[] = [];
  for (let i = 0; i < 24; i++) codes.push((await a3.request('/api/session', { method: 'POST' })).status);
  config.rateLimits = false;
  assert.equal(codes.filter((x) => x === 200).length, 20);
  assert.equal(codes.at(-1), 429);
});

test('signalements et tableau de bord', async () => {
  await api('/report', { gameId: 'x', suspectId: 'rosa', content: 'phrase douteuse', reason: 'offensant' });
  await api('/admin', undefined, { token: 'faux', status: 403 });
  const d = await api('/admin', undefined, { token: 'chef' });
  assert.equal(d.reports.length, 1);
  assert.ok(d.counters.length > 0);
});

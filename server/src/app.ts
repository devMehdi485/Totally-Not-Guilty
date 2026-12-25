import { createHash } from 'node:crypto';
import { serveStatic } from '@hono/node-server/serve-static';
import type { HttpBindings } from '@hono/node-server';
import { Hono } from 'hono';
import type { Context } from 'hono';
import { bodyLimit } from 'hono/body-limit';
import { compress } from 'hono/compress';
import { cors } from 'hono/cors';
import { readFile } from 'node:fs/promises';
import { join, relative } from 'node:path';
import { ModelActor, ScriptedActor } from './actor.js';
import type { Act, Actor, Scene } from './actor.js';
import * as auth from './auth.js';
import type { User } from './auth.js';
import { config } from './config.js';
import { cases, getCase, getSuspect, getTruth, t, twistById, twists } from './content/index.js';
import type { CaseFile, Lang } from './content/index.js';
import { bump, today } from './db.js';
import type { Db } from './db.js';
import * as engine from './engine.js';
import type { Game } from './engine.js';
import { RuleError } from './engine.js';
import { deletePage, privacyPage, termsPage, votePage } from './pages.js';
import * as rooms from './rooms.js';
import { check } from './safety.js';
import * as shop from './shop.js';

type Env = { Bindings: HttpBindings; Variables: { user: User } };
const asLang = (v: unknown): Lang => (v === 'fr' ? 'fr' : 'en');

export interface AppOptions {
  db: Db;
  /** Injecté par les tests. Par défaut : le modèle si une clé existe, sinon le moteur écrit. */
  ai?: Actor | null;
}

export function createApp({ db, ai = config.aiKey ? new ModelActor() : null }: AppOptions) {
  const app = new Hono<Env>();
  const script = new ScriptedActor();

  // --- Outils --------------------------------------------------------------

  const ip = (c: Context<Env>): string => {
    const hops = config.proxyHops;
    const fwd = (c.req.header('x-forwarded-for') ?? '').split(',').map((s) => s.trim()).filter(Boolean);
    return (hops > 0 && fwd[fwd.length - hops]) || c.env?.incoming?.socket?.remoteAddress || 'local';
  };
  const hits = new Map<string, { n: number; until: number }>();
  const limit = (key: string, max: number, seconds: number) => {
    if (!config.rateLimits) return;
    const now = Date.now();
    if (hits.size > 20000) for (const [k, v] of hits) if (v.until < now) hits.delete(k);
    const h = hits.get(key);
    if (!h || h.until < now) hits.set(key, { n: 1, until: now + seconds * 1000 });
    else if (++h.n > max) throw new RuleError('slow_down', 429);
  };
  const body = async (c: Context<Env>): Promise<Record<string, unknown>> => {
    const j: unknown = await c.req.json().catch(() => null);
    if (!j || typeof j !== 'object' || Array.isArray(j)) throw new RuleError('bad_request', 400);
    return j as Record<string, unknown>;
  };

  async function perform(scene: Scene): Promise<Act> {
    const verdict = scene.question === undefined ? 'ok' : check(scene.question, scene.game.lang);
    if (verdict === 'distress') {
      return {
        reply: scene.game.lang === 'fr'
          ? 'Hé. Je sors du jeu une seconde. Si ça ne va pas, parles-en à quelqu’un de confiance. En France, le 3114 répond jour et nuit, gratuitement.'
          : 'Hey. Stepping out of the game for a second. If you’re not okay, please talk to someone you trust. In the US you can call or text 988, day or night.',
        emotion: 'calm', heat: 'cold', source: 'script',
      };
    }
    if (ai && verdict === 'ok' && (await bump(db, 'ai_calls')) <= config.aiDailyLimit) {
      try {
        return await ai.act(scene);
      } catch (e) {
        await bump(db, 'ai_fallback');
        console.error(`[ia] secours : ${e instanceof Error ? e.message : e}`);
      }
    }
    return script.act(scene);
  }

  async function withGame<T>(id: string, user: User, fn: (g: Game, c: CaseFile) => T): Promise<T> {
    return db.tx(async (q) => {
      const { rows } = await q.query<Record<string, never>>('select * from games where id = $1 and user_id = $2 for update', [id, user.id]);
      const r = rows[0] as unknown as { id: string; user_id: string; case_id: string; truth_id: string; twist_id: string; lang: Lang; daily: string | null; state: Game['state'] } | undefined;
      if (!r) throw new RuleError('unknown_game', 404);
      const g: Game = { id: r.id, userId: r.user_id, caseId: r.case_id, truthId: r.truth_id, twistId: r.twist_id, lang: r.lang, daily: r.daily, state: r.state };
      const out = fn(g, getCase(g.caseId)!);
      await q.query('update games set state = $1 where id = $2', [JSON.stringify(g.state), id]);
      return out;
    });
  }
  const view = (g: Game, c: CaseFile) => engine.publicGame(g, c, config.webUrl);

  // --- Socle ---------------------------------------------------------------

  app.use(compress());
  app.use(async (c, next) => {
    await next();
    c.header('X-Content-Type-Options', 'nosniff');
    c.header('Referrer-Policy', 'strict-origin-when-cross-origin');
    if (!c.req.path.startsWith('/api/')) c.header('X-Frame-Options', 'SAMEORIGIN');
  });
  app.use('/api/*', cors({ origin: config.allowedOrigins.includes('*') ? '*' : config.allowedOrigins, allowHeaders: ['authorization', 'content-type'] }));
  app.use('/api/*', bodyLimit({ maxSize: 64 * 1024 }));
  app.onError((e, c) => {
    if (e instanceof RuleError) return c.json({ error: e.code }, e.status);
    console.error(e);
    return c.json({ error: 'server_error' }, 500);
  });

  app.get('/api/health', (c) => c.json({ ok: true, ai: Boolean(ai) }));

  // --- Sessions et comptes ---------------------------------------------------

  const tokenOf = (c: Context<Env>) => (c.req.header('authorization') ?? '').replace(/^Bearer /, '');
  const session = async (c: Context<Env>): Promise<User | undefined> => {
    const tok = tokenOf(c);
    return tok ? auth.userByToken(db, tok) : undefined;
  };
  const needUser = async (c: Context<Env>, next: () => Promise<void>) => {
    const u = await session(c);
    if (!u) return c.json({ error: 'no_session' }, 401);
    c.set('user', u);
    return next();
  };
  const me = async (u: User) => {
    const r = await shop.rights(db, u.id);
    return { id: u.id, email: u.email, progress: u.progress, skus: r.skus, grants: [...r.grants] };
  };

  app.post('/api/session', async (c) => {
    limit(`session:${ip(c)}`, 20, 3600);
    const { user, token } = await auth.createGuest(db);
    return c.json({ token, me: await me(user) });
  });
  app.get('/api/me', needUser, async (c) => c.json(await me(c.get('user'))));
  app.delete('/api/me', needUser, async (c) => {
    await db.query('delete from users where id = $1', [c.get('user').id]);
    return c.json({ ok: true });
  });
  app.post('/api/auth/register', needUser, async (c) => {
    limit(`auth:${ip(c)}`, 20, 900);
    const b = await body(c);
    await auth.register(db, c.get('user'), b.email, b.password);
    return c.json(await me((await session(c))!));
  });
  app.post('/api/auth/login', async (c) => {
    limit(`auth:${ip(c)}`, 20, 900);
    const b = await body(c);
    limit(`login:${String(b.email).toLowerCase().slice(0, 200)}`, 10, 900);
    const token = await auth.login(db, await session(c), b.email, b.password);
    return c.json({ token, me: await me((await auth.userByToken(db, token))!) });
  });
  app.post('/api/auth/logout', needUser, async (c) => {
    await auth.logout(db, tokenOf(c));
    return c.json({ ok: true });
  });
  app.post('/api/auth/reset', async (c) => {
    limit(`reset:${ip(c)}`, 6, 900);
    const b = await body(c);
    await auth.requestReset(db, b.email, asLang(b.lang));
    return c.json({ ok: true });
  });
  app.post('/api/auth/reset/confirm', async (c) => {
    limit(`auth:${ip(c)}`, 20, 900);
    const b = await body(c);
    const token = await auth.confirmReset(db, b.email, b.code, b.password);
    return c.json({ token, me: await me((await auth.userByToken(db, token))!) });
  });

  // --- Catalogue -------------------------------------------------------------

  app.get('/api/catalog', (c) => {
    const L = asLang(c.req.query('lang'));
    const d = engine.dailyPick(today());
    return c.json({
      today: today(),
      site: config.webUrl.replace(/^https?:\/\/(www\.)?/, ''),
      daily: { caseId: d.caseId, twist: t(twistById(d.twistId).name, L) },
      payments: { stripe: Boolean(config.stripeKey), google: Boolean(config.googleServiceAccount), test: config.testPayments },
      twists: twists.map((x) => ({ id: x.id, free: x.free, name: t(x.name, L), text: t(x.text, L) })),
      products: shop.products.map((p) => ({ sku: p.sku, cents: p.cents, name: t(p.name, L), text: t(p.text, L), grants: p.grants })),
      cases: cases.map((k) => ({
        id: k.id, free: k.free, title: t(k.title, L), hook: t(k.hook, L), place: t(k.place, L), time: k.time,
        victim: { name: t(k.victim.name, L), state: t(k.victim.state, L) },
        flash: k.flash.map((x) => t(x, L)),
        truths: k.truths.length,
        hotspots: k.hotspots.map((h) => ({ id: h.id, name: t(h.name, L) })),
        suspects: k.suspects.map((s) => ({
          id: s.id, name: t(s.name, L), role: t(s.role, L), bio: t(s.bio, L), voice: s.voice, scream: t(s.lines.scream, L),
          motives: s.motives.map((m) => ({ id: m.id, text: t(m.text, L) })),
        })),
      })),
    });
  });

  // --- Partie ----------------------------------------------------------------

  app.post('/api/games', needUser, async (c) => {
    const u = c.get('user');
    limit(`game:${ip(c)}`, 40, 3600);
    const b = await body(c);
    const lang = asLang(b.lang);
    let caseId = String(b.caseId ?? '');
    let truthId: string;
    let twistId: string;
    let daily: string | null = null;
    if (b.daily === true) {
      daily = today();
      const { rows } = await db.query<{ id: string }>('select id from games where user_id = $1 and daily = $2', [u.id, daily]);
      if (rows[0]) return c.json(await withGame(rows[0].id, u, view));
      ({ caseId, truthId, twistId } = engine.dailyPick(daily));
    } else {
      const k = getCase(caseId);
      if (!k) throw new RuleError('unknown_case', 404);
      const { grants } = await shop.rights(db, u.id);
      if (!k.free && !grants.has(`case_${k.id}`)) throw new RuleError('locked', 402);
      const { rows } = await db.query<{ n: number }>(`select count(*)::int as n from games where user_id = $1 and daily is null and created_at >= date_trunc('day', now())`, [u.id]);
      if (rows[0]!.n >= config.maxGamesPerDay) throw new RuleError('daily_limit', 429);
      truthId = engine.pickTruth(k, u.progress.solved[k.id] ?? []).id;
      if (typeof b.twist === 'string' && grants.has('twists')) twistId = twistById(b.twist).id;
      else {
        // Première partie sans modificateur, pour que les personnages se présentent d'abord.
        const pool = twists.filter((x) => (u.progress.games ? x.id !== 'normal' : x.id === 'normal') && (x.free || grants.has('twists')));
        twistId = pool[Math.floor(Math.random() * pool.length)]!.id;
      }
    }
    const k = getCase(caseId)!;
    const g: Game = { id: auth.newId(), userId: u.id, caseId, truthId, twistId, lang, daily, state: engine.newState(k) };
    await db.query('insert into games(id, user_id, case_id, truth_id, twist_id, lang, daily, state) values ($1,$2,$3,$4,$5,$6,$7,$8)', [
      g.id, u.id, caseId, truthId, twistId, lang, daily, JSON.stringify(g.state),
    ]);
    await bump(db, 'games_started');
    return c.json(view(g, k));
  });

  app.get('/api/games/:id', needUser, async (c) => c.json(await withGame(c.req.param('id')!, c.get('user'), view)));

  app.post('/api/games/:id/search', needUser, async (c) => {
    const b = await body(c);
    return c.json(await withGame(c.req.param('id')!, c.get('user'), (g, k) => {
      engine.search(g, k, String(b.hotspot));
      return view(g, k);
    }));
  });

  app.post('/api/games/:id/open', needUser, async (c) => {
    const b = await body(c);
    return c.json(await withGame(c.req.param('id')!, c.get('user'), (g, k) => {
      engine.open(g, k, String(b.suspectId));
      return view(g, k);
    }));
  });

  const HEAT = { cold: 2, warm: 10, hot: 24 } as const;
  /** Enregistre la réplique et renvoie la partie à jour. */
  const settle = (id: string, u: User, suspectId: string, a: Act) =>
    withGame(id, u, (g, k) => {
      const s = g.state.suspects[suspectId]!;
      s.log.push({ who: 'suspect', text: a.reply, emotion: a.emotion });
      if (!s.cracked) s.stress = Math.min(95, s.stress + HEAT[a.heat]);
      return { reply: a.reply, emotion: a.emotion, source: a.source, game: view(g, k) };
    });

  app.post('/api/games/:id/ask', needUser, async (c) => {
    const u = c.get('user');
    limit(`ask:${u.id}`, 30, 60);
    limit(`ask:${ip(c)}`, 90, 60);
    const b = await body(c);
    const text = String(b.text ?? '').replace(/\s+/g, ' ').trim().slice(0, 300);
    const suspectId = String(b.suspectId);
    if (!text) throw new RuleError('empty_question', 400);
    const id = c.req.param('id')!;
    const scene = await withGame(id, u, (g, k): Scene => {
      const { testify } = engine.ask(g, k, suspectId, text);
      return { game: structuredClone(g), c: k, suspectId, mode: 'ask', question: text, testify };
    });
    return c.json(await settle(id, u, suspectId, await perform(scene)));
  });

  /** Verdict immédiat. La réplique improvisée arrive ensuite par /react, pendant l'animation. */
  app.post('/api/games/:id/challenge', needUser, async (c) => {
    const b = await body(c);
    const suspectId = String(b.suspectId);
    const out = await withGame(c.req.param('id')!, c.get('user'), (g, k) => {
      const ok = engine.challenge(g, k, suspectId, String(b.evidenceId));
      return { ok, game: view(g, k) };
    });
    await bump(db, out.ok ? 'mytho_ok' : 'mytho_miss');
    return c.json(out);
  });

  app.post('/api/games/:id/react', needUser, async (c) => {
    const u = c.get('user');
    limit(`ask:${u.id}`, 30, 60);
    const id = c.req.param('id')!;
    const scene = await withGame(id, u, (g, k): Scene => {
      const p = g.state.pending;
      if (!p) throw new RuleError('nothing_pending');
      delete g.state.pending;
      return { game: structuredClone(g), c: k, suspectId: p.suspectId, mode: p.mode, evidenceId: p.evidenceId };
    });
    return c.json(await settle(id, u, scene.suspectId, await perform(scene)));
  });

  app.post('/api/games/:id/accuse', needUser, async (c) => {
    const u = c.get('user');
    const b = await body(c);
    const id = c.req.param('id')!;
    const out = await db.tx(async (q) => {
      const { rows } = await q.query<{ progress: unknown }>('select progress from users where id = $1 for update', [u.id]);
      const p = auth.asProgress(rows[0]!.progress);
      const { rows: gr } = await q.query('select * from games where id = $1 and user_id = $2 for update', [id, u.id]);
      const r = gr[0] as { case_id: string; truth_id: string; twist_id: string; lang: Lang; daily: string | null; state: Game['state'] } | undefined;
      if (!r) throw new RuleError('unknown_game', 404);
      const k = getCase(r.case_id)!;
      const g: Game = { id, userId: u.id, caseId: r.case_id, truthId: r.truth_id, twistId: r.twist_id, lang: r.lang, daily: r.daily, state: r.state };
      const v = engine.accuse(g, k, String(b.suspectId), String(b.motiveId), String(b.evidenceId), p.solved[k.id] ?? []);
      p.games++;
      p.xp += v.xp;
      p.mythos += g.state.mythos.filter(Boolean).length;
      if (v.correct) {
        p.wins++;
        if (v.newTruth) p.solved[k.id] = [...(p.solved[k.id] ?? []), g.truthId];
        const best = p.bestRank[k.id];
        if (!best || 'SABCD'.indexOf(v.rank) < 'SABCD'.indexOf(best)) p.bestRank[k.id] = v.rank;
      }
      if (g.daily) {
        const before = new Date(Date.parse(g.daily) - 864e5).toISOString().slice(0, 10);
        p.streak = p.lastDaily === before ? p.streak + 1 : 1;
        p.lastDaily = g.daily;
      }
      await q.query('update users set progress = $1 where id = $2', [JSON.stringify(p), u.id]);
      await q.query('update games set state = $1, finished_at = now() where id = $2', [JSON.stringify(g.state), id]);
      return { game: view(g, k), progress: p };
    });
    await bump(db, 'games_finished');
    return c.json(out);
  });

  app.post('/api/report', needUser, async (c) => {
    const u = c.get('user');
    limit(`report:${u.id}`, 20, 3600);
    const b = await body(c);
    await db.query('insert into reports(id, user_id, game_id, suspect_id, content, reason) values ($1,$2,$3,$4,$5,$6)', [
      auth.newId(), u.id, String(b.gameId ?? '').slice(0, 40), String(b.suspectId ?? '').slice(0, 40), String(b.content ?? '').slice(0, 1000), String(b.reason ?? 'autre').slice(0, 40),
    ]);
    return c.json({ ok: true });
  });
  app.post('/api/event', needUser, async (c) => {
    limit(`event:${c.get('user').id}`, 30, 60);
    const name = String((await body(c)).name);
    if (!['share_image', 'share_clip', 'share_text'].includes(name)) throw new RuleError('unknown_event', 400);
    await bump(db, name);
    return c.json({ ok: true });
  });
  /** Tableau de bord minimal : compteurs et signalements. Protégé par ADMIN_TOKEN. */
  app.get('/api/admin', async (c) => {
    limit(`admin:${ip(c)}`, 30, 900);
    const hash = (s: string) => createHash('sha256').update(s).digest('hex');
    const want = process.env.ADMIN_TOKEN;
    if (!want || hash(tokenOf(c)) !== hash(want)) throw new RuleError('forbidden', 403);
    const counters = await db.query('select day, name, n from counters order by day desc, name limit 200');
    const reports = await db.query('select * from reports order by created_at desc limit 100');
    return c.json({ counters: counters.rows, reports: reports.rows });
  });

  // --- Vote du public ----------------------------------------------------------

  app.post('/api/rooms', needUser, async (c) => {
    limit(`room:${ip(c)}`, 60, 3600);
    const b = await body(c);
    const options = await withGame(String(b.gameId), c.get('user'), (g, k) => k.suspects.map((s) => ({ id: s.id, name: t(getSuspect(k, s.id)!.name, g.lang) })));
    const r = await rooms.createRoom(db, c.get('user').id, options);
    return c.json({ ...r, url: `${config.publicUrl}/vote/${r.code}` });
  });
  const code = (c: Context<Env>) => String(c.req.param('code')).toUpperCase().slice(0, 8);
  app.get('/api/rooms/:code', async (c) => {
    limit(`poll:${ip(c)}`, 240, 60);
    return c.json(await rooms.viewRoom(db, code(c)));
  });
  app.post('/api/rooms/:code/open', needUser, async (c) => c.json(await rooms.setRoom(db, code(c), c.get('user').id, true)));
  app.post('/api/rooms/:code/close', needUser, async (c) => c.json(await rooms.setRoom(db, code(c), c.get('user').id, false)));
  app.post('/api/rooms/:code/vote', async (c) => {
    limit(`vote:${ip(c)}`, 30, 60);
    const b = await body(c);
    return c.json(await rooms.vote(db, code(c), String(b.voter), String(b.choice)));
  });

  // --- Paiements -----------------------------------------------------------------

  app.post('/api/pay/stripe', needUser, async (c) => {
    const u = c.get('user');
    limit(`pay:${u.id}`, 20, 3600);
    if (!u.email) throw new RuleError('account_required', 403);
    const b = await body(c);
    return c.json({ url: await shop.stripeCheckout(u, String(b.sku), asLang(b.lang)) });
  });
  app.post('/api/pay/stripe/webhook', async (c) => {
    await shop.stripeWebhook(db, await c.req.text(), c.req.header('stripe-signature') ?? '');
    return c.json({ received: true });
  });
  app.post('/api/pay/google', needUser, async (c) => {
    const u = c.get('user');
    limit(`pay:${u.id}`, 40, 3600);
    const b = await body(c);
    await shop.googleVerify(db, u, String(b.sku), String(b.token ?? ''));
    return c.json(await me(u));
  });
  app.post('/api/pay/test', needUser, async (c) => {
    if (!config.testPayments) throw new RuleError('payments_unavailable');
    const u = c.get('user');
    const p = shop.productBySku(String((await body(c)).sku));
    await shop.grant(db, 'test', `${u.id}:${p.sku}`, u.id, p.sku);
    return c.json(await me(u));
  });
  app.all('/api/*', (c) => c.json({ error: 'not_found' }, 404));

  // --- Pages et site ---------------------------------------------------------------

  const pageLang = (c: Context<Env>): Lang => asLang(c.req.query('lang') ?? (c.req.header('accept-language') ?? '').slice(0, 2));
  app.get('/vote/:code', (c) => {
    const k = code(c);
    return /^[A-Z0-9]{5}$/.test(k) ? c.html(votePage(k, pageLang(c))) : c.notFound();
  });
  app.get('/privacy', (c) => c.html(privacyPage(pageLang(c))));
  app.get('/terms', (c) => c.html(termsPage(pageLang(c))));
  app.get('/delete-account', (c) => c.html(deletePage(pageLang(c))));

  const root = relative(process.cwd(), config.webDir) || '.';
  app.use('*', async (c, next) => {
    await next();
    c.header('Cache-Control', c.req.path.startsWith('/assets/') || c.req.path.startsWith('/canvaskit/') ? 'public, max-age=3600' : 'no-cache');
  });
  // L'aperçu d'un lien partagé (WhatsApp, TikTok) exige une adresse complète pour l'image.
  const home = async (c: Context<Env>) => {
    const html = await readFile(join(config.webDir, 'index.html'), 'utf8').catch(() => null);
    return html === null ? c.text('Site absent : lance « flutter build web » dans app/.', 404) : c.html(html.replaceAll('%SITE_URL%', config.webUrl));
  };
  app.get('/', home);
  app.get('/index.html', home);
  app.use('*', serveStatic({ root }));
  // Un fichier manquant doit répondre 404, pas la page d'accueil.
  app.get('*', (c) => (/\.[a-z0-9]+$/i.test(c.req.path) ? c.notFound() : home(c)));
  return app;
}

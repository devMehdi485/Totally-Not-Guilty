import { createHash, randomBytes, randomInt, scrypt, timingSafeEqual } from 'node:crypto';
import { promisify } from 'node:util';
import { config } from './config.js';
import type { Db, Queryable } from './db.js';
import { RuleError } from './engine.js';

const kdf = promisify(scrypt) as (p: string, s: Buffer, n: number) => Promise<Buffer>;
const sha = (s: string) => createHash('sha256').update(s).digest('hex');
export const newId = () => randomBytes(12).toString('base64url');

export interface Progress {
  xp: number;
  games: number;
  wins: number;
  mythos: number;
  solved: Record<string, string[]>;
  bestRank: Record<string, string>;
  streak: number;
  lastDaily: string | null;
}
export interface User {
  id: string;
  email: string | null;
  progress: Progress;
}
const EMPTY: Progress = { xp: 0, games: 0, wins: 0, mythos: 0, solved: {}, bestRank: {}, streak: 0, lastDaily: null };
export const asProgress = (p: unknown): Progress => ({ ...structuredClone(EMPTY), ...(p as Partial<Progress>) });

export async function createGuest(db: Queryable): Promise<{ user: User; token: string }> {
  const id = newId();
  await db.query('insert into users(id) values ($1)', [id]);
  return { user: { id, email: null, progress: asProgress({}) }, token: await newSession(db, id) };
}

async function newSession(db: Queryable, userId: string): Promise<string> {
  const token = randomBytes(32).toString('base64url');
  await db.query('insert into sessions(token_hash, user_id) values ($1, $2)', [sha(token), userId]);
  return token;
}

export async function userByToken(db: Queryable, token: string): Promise<User | undefined> {
  const { rows } = await db.query<User>(
    'select u.id, u.email, u.progress from sessions s join users u on u.id = s.user_id where s.token_hash = $1',
    [sha(token)],
  );
  return rows[0] && { ...rows[0], progress: asProgress(rows[0].progress) };
}

export const logout = (db: Queryable, token: string) => db.query('delete from sessions where token_hash = $1', [sha(token)]);

const normEmail = (e: unknown): string => {
  const x = String(e ?? '').trim().toLowerCase();
  if (x.length > 200 || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(x)) throw new RuleError('bad_email', 400);
  return x;
};
const normPass = (p: unknown): string => {
  const x = String(p ?? '');
  if (x.length < 8 || x.length > 200) throw new RuleError('weak_password', 400);
  return x;
};
async function hashPass(p: string): Promise<string> {
  const salt = randomBytes(16);
  return `${salt.toString('hex')}:${(await kdf(p, salt, 32)).toString('hex')}`;
}
async function passOk(p: string, stored: string | null): Promise<boolean> {
  const [salt, hash] = (stored ?? `${'0'.repeat(32)}:${'0'.repeat(64)}`).split(':') as [string, string];
  const got = await kdf(p, Buffer.from(salt, 'hex'), 32);
  return timingSafeEqual(got, Buffer.from(hash, 'hex')) && stored !== null;
}

/** Transforme l'invité courant en compte : rien n'est perdu. */
export async function register(db: Queryable, user: User, email: unknown, password: unknown): Promise<void> {
  if (user.email) throw new RuleError('already_registered');
  const e = normEmail(email);
  const h = await hashPass(normPass(password));
  const { rows } = await db.query('select 1 from users where email = $1', [e]);
  if (rows.length) throw new RuleError('email_taken');
  await db.query('update users set email = $1, pass_hash = $2 where id = $3', [e, h, user.id]);
}

/** Connexion. Si la session courante est un invité, sa progression et ses achats rejoignent le compte. */
export async function login(db: Db, current: User | undefined, email: unknown, password: unknown): Promise<string> {
  const e = normEmail(email);
  const { rows } = await db.query<User & { pass_hash: string }>('select id, email, progress, pass_hash from users where email = $1', [e]);
  const u = rows[0];
  if (!(await passOk(String(password ?? ''), u?.pass_hash ?? null)) || !u) throw new RuleError('bad_credentials', 403);
  return db.tx(async (q) => {
    if (current && !current.email && current.id !== u.id) await mergeGuest(q, current, u.id);
    return newSession(q, u.id);
  });
}

async function mergeGuest(q: Queryable, guest: User, into: string): Promise<void> {
  const { rows } = await q.query<{ progress: unknown }>('select progress from users where id = $1 for update', [into]);
  const a = asProgress(rows[0]!.progress);
  const b = guest.progress;
  const solved = { ...a.solved };
  for (const [k, v] of Object.entries(b.solved)) solved[k] = [...new Set([...(solved[k] ?? []), ...v])];
  const order = ['S', 'A', 'B', 'C', 'D'];
  const best = { ...a.bestRank };
  for (const [k, v] of Object.entries(b.bestRank)) if (!best[k] || order.indexOf(v) < order.indexOf(best[k]!)) best[k] = v;
  const later = (b.lastDaily ?? '') > (a.lastDaily ?? '') ? b : a;
  const merged: Progress = {
    xp: a.xp + b.xp, games: a.games + b.games, wins: a.wins + b.wins, mythos: a.mythos + b.mythos,
    solved, bestRank: best, streak: Math.max(a.streak, b.streak), lastDaily: later.lastDaily,
  };
  await q.query('update users set progress = $1 where id = $2', [JSON.stringify(merged), into]);
  await q.query('update purchases set user_id = $1 where user_id = $2', [into, guest.id]);
  await q.query('update games set daily = null where user_id = $1', [guest.id]);
  await q.query('update games set user_id = $1 where user_id = $2', [into, guest.id]);
  await q.query('delete from users where id = $1', [guest.id]);
}

export async function requestReset(db: Queryable, email: unknown, lang: 'fr' | 'en'): Promise<void> {
  const e = normEmail(email);
  const { rows } = await db.query<{ id: string }>('select id from users where email = $1', [e]);
  if (!rows[0]) return; // Réponse identique : on ne révèle pas quels e-mails existent.
  const code = String(randomInt(1_000_000)).padStart(6, '0');
  await db.query(
    `insert into resets(user_id, code_hash, tries, expires_at) values ($1, $2, 0, now() + interval '15 minutes')
     on conflict (user_id) do update set code_hash = $2, tries = 0, expires_at = now() + interval '15 minutes'`,
    [rows[0].id, sha(code)],
  );
  await sendMail(
    e,
    lang === 'fr' ? 'Ton code Totally Not Guilty' : 'Your Totally Not Guilty code',
    lang === 'fr'
      ? `Ton code : ${code}\n\nIl est valable 15 minutes. Si tu n’as rien demandé, ignore ce message (c’est ce que ferait un innocent).`
      : `Your code: ${code}\n\nIt works for 15 minutes. If you didn’t ask for it, ignore this message (that’s what an innocent person would do).`,
  );
}

export async function confirmReset(db: Db, email: unknown, code: unknown, password: unknown): Promise<string> {
  const e = normEmail(email);
  const h = await hashPass(normPass(password));
  const { rows } = await db.query<{ id: string; code_hash: string }>(
    `update resets r set tries = tries + 1 from users u
     where u.id = r.user_id and u.email = $1 and r.expires_at > now() and r.tries < 5
     returning r.user_id as id, r.code_hash`,
    [e],
  );
  const r = rows[0];
  if (!r || r.code_hash !== sha(String(code ?? '').trim())) throw new RuleError('bad_code', 403);
  return db.tx(async (q) => {
    await q.query('update users set pass_hash = $1 where id = $2', [h, r.id]);
    await q.query('delete from resets where user_id = $1', [r.id]);
    await q.query('delete from sessions where user_id = $1', [r.id]);
    return newSession(q, r.id);
  });
}

async function sendMail(to: string, subject: string, text: string): Promise<void> {
  if (!config.resendKey || !config.mailFrom) {
    if (config.production) console.error('[mail] RESEND_API_KEY ou MAIL_FROM manquant : e-mail non envoyé');
    else console.log(`[mail de test] ${to} | ${subject}\n${text}`);
    return;
  }
  const r = await fetch('https://api.resend.com/emails', {
    method: 'POST',
    headers: { authorization: `Bearer ${config.resendKey}`, 'content-type': 'application/json' },
    body: JSON.stringify({ from: config.mailFrom, to, subject, text }),
  });
  if (!r.ok) console.error(`[mail] échec ${r.status}`);
}

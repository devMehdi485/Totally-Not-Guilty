import { randomInt } from 'node:crypto';
import type { Db } from './db.js';
import { RuleError } from './engine.js';

const ALPHABET = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

export interface RoomView {
  code: string;
  open: boolean;
  round: number;
  options: { id: string; name: string; n: number }[];
  total: number;
}

export async function createRoom(db: Db, userId: string, options: { id: string; name: string }[]): Promise<RoomView> {
  await db.query(`delete from rooms where created_at < now() - interval '1 day'`);
  await db.query('delete from rooms where user_id = $1', [userId]);
  for (let i = 0; i < 8; i++) {
    const code = Array.from({ length: 5 }, () => ALPHABET[randomInt(ALPHABET.length)]).join('');
    const { rows } = await db.query(
      'insert into rooms(code, user_id, options) values ($1, $2, $3) on conflict do nothing returning code',
      [code, userId, JSON.stringify(options)],
    );
    if (rows.length) return viewRoom(db, code);
  }
  throw new Error('aucun code de salon libre');
}

export async function setRoom(db: Db, code: string, userId: string, open: boolean): Promise<RoomView> {
  const { rows } = await db.query(
    `update rooms set open = $3, round = round + case when $3 then 1 else 0 end where code = $1 and user_id = $2 returning code`,
    [code, userId, open],
  );
  if (!rows.length) throw new RuleError('unknown_room', 404);
  return viewRoom(db, code);
}

export async function viewRoom(db: Db, code: string): Promise<RoomView> {
  const { rows } = await db.query<{ open: boolean; round: number; options: { id: string; name: string }[] }>(
    'select open, round, options from rooms where code = $1',
    [code],
  );
  const r = rows[0];
  if (!r) throw new RuleError('unknown_room', 404);
  const v = await db.query<{ choice: string; n: number }>(
    'select choice, count(*)::int as n from votes where code = $1 and round = $2 group by choice',
    [code, r.round],
  );
  const n = Object.fromEntries(v.rows.map((x) => [x.choice, x.n]));
  const options = r.options.map((o) => ({ ...o, n: n[o.id] ?? 0 }));
  return { code, open: r.open, round: r.round, options, total: options.reduce((a, o) => a + o.n, 0) };
}

export async function vote(db: Db, code: string, voter: string, choice: string): Promise<RoomView> {
  const room = await viewRoom(db, code);
  if (!room.open) throw new RuleError('vote_closed');
  if (!room.options.some((o) => o.id === choice)) throw new RuleError('unknown_choice', 400);
  if (!/^[\w-]{8,64}$/.test(voter)) throw new RuleError('bad_voter', 400);
  await db.query(
    `insert into votes(code, round, voter, choice) values ($1, $2, $3, $4)
     on conflict (code, round, voter) do update set choice = excluded.choice`,
    [code, room.round, voter, choice],
  );
  return viewRoom(db, code);
}

import pg from 'pg';
import { config } from './config.js';

export interface Queryable {
  query<T = Record<string, unknown>>(sql: string, params?: unknown[]): Promise<{ rows: T[] }>;
}
export interface Db extends Queryable {
  tx<T>(fn: (q: Queryable) => Promise<T>): Promise<T>;
  close(): Promise<void>;
}

const schema = `
create table if not exists users (
  id text primary key,
  email text unique,
  pass_hash text,
  progress jsonb not null default '{}',
  created_at timestamptz not null default now()
);
create table if not exists sessions (
  token_hash text primary key,
  user_id text not null references users(id) on delete cascade,
  created_at timestamptz not null default now()
);
create index if not exists sessions_user on sessions(user_id);
create table if not exists purchases (
  provider text not null,
  ref text not null,
  user_id text references users(id) on delete set null,
  sku text not null,
  created_at timestamptz not null default now(),
  revoked_at timestamptz,
  primary key (provider, ref)
);
create index if not exists purchases_user on purchases(user_id);
create table if not exists games (
  id text primary key,
  user_id text not null references users(id) on delete cascade,
  case_id text not null,
  truth_id text not null,
  twist_id text not null,
  lang text not null,
  daily text,
  state jsonb not null,
  created_at timestamptz not null default now(),
  finished_at timestamptz
);
create index if not exists games_user on games(user_id, created_at);
create unique index if not exists games_daily on games(user_id, daily) where daily is not null;
create table if not exists resets (
  user_id text primary key references users(id) on delete cascade,
  code_hash text not null,
  tries int not null default 0,
  expires_at timestamptz not null
);
create table if not exists rooms (
  code text primary key,
  user_id text not null references users(id) on delete cascade,
  options jsonb not null,
  round int not null default 0,
  open boolean not null default false,
  created_at timestamptz not null default now()
);
create table if not exists votes (
  code text not null references rooms(code) on delete cascade,
  round int not null,
  voter text not null,
  choice text not null,
  primary key (code, round, voter)
);
create table if not exists reports (
  id text primary key,
  user_id text,
  game_id text,
  suspect_id text,
  content text not null,
  reason text not null,
  created_at timestamptz not null default now()
);
create table if not exists counters (
  day text not null,
  name text not null,
  n int not null default 0,
  primary key (day, name)
);
`;

export async function openDb(url = config.databaseUrl, dataDir = config.dataDir): Promise<Db> {
  if (url) {
    const pool = new pg.Pool({ connectionString: url, max: 8 });
    await pool.query(schema);
    return {
      query: async (sql, params) => ({ rows: (await pool.query(sql, params)).rows }),
      async tx(fn) {
        const c = await pool.connect();
        try {
          await c.query('begin');
          const out = await fn({ query: async (sql, params) => ({ rows: (await c.query(sql, params)).rows }) });
          await c.query('commit');
          return out;
        } catch (e) {
          await c.query('rollback');
          throw e;
        } finally {
          c.release();
        }
      },
      close: () => pool.end(),
    };
  }
  const { PGlite } = await import('@electric-sql/pglite');
  const lite = new PGlite(dataDir || undefined);
  await lite.exec(schema);
  return {
    query: async (sql, params) => ({ rows: (await lite.query(sql, params)).rows as never[] }),
    tx: (fn) =>
      lite.transaction((t) =>
        fn({ query: async (sql, params) => ({ rows: (await t.query(sql, params)).rows as never[] }) }),
      ) as Promise<never>,
    close: () => lite.close(),
  };
}

export const today = () => new Date().toISOString().slice(0, 10);

/** Incrémente un compteur du jour et renvoie sa nouvelle valeur. */
export async function bump(db: Queryable, name: string): Promise<number> {
  const { rows } = await db.query<{ n: number }>(
    `insert into counters(day, name, n) values ($1, $2, 1)
     on conflict (day, name) do update set n = counters.n + 1 returning n`,
    [today(), name],
  );
  return rows[0]!.n;
}

import { createSign } from 'node:crypto';
import Stripe from 'stripe';
import { cases, t } from './content/index.js';
import type { L, Lang } from './content/index.js';
import { config } from './config.js';
import type { Db, Queryable } from './db.js';
import { RuleError } from './engine.js';
import type { User } from './auth.js';

export interface Product {
  sku: string;
  cents: number;
  name: L;
  text: L;
  /** Droits accordés. */
  grants: string[];
}

export const products: Product[] = [
  { sku: 'pack_saison1', cents: 499, name: ['Pack Saison 1', 'Season 1 Pack'], text: ['Les 3 affaires payantes. 9 vérités à découvrir.', 'All 3 paid cases. 9 truths to uncover.'], grants: ['case_sauna', 'case_moon', 'case_cereal'] },
  ...cases.filter((c) => !c.free).map((c): Product => ({ sku: `case_${c.id}`, cents: 199, name: c.title, text: c.hook, grants: [`case_${c.id}`] })),
  { sku: 'pack_dingueries', cents: 299, name: ['Pack Dingueries', 'Chaos Pack'], text: ['Choisis ton modificateur, et débloque téléachat, ASMR, taverne et film d’horreur.', 'Pick your modifier, plus home shopping, ASMR, tavern and horror trailer.'], grants: ['twists'] },
];
export const productBySku = (sku: string): Product => {
  const p = products.find((x) => x.sku === sku);
  if (!p) throw new RuleError('unknown_product', 404);
  return p;
};

export async function rights(db: Queryable, userId: string): Promise<{ skus: string[]; grants: Set<string> }> {
  const { rows } = await db.query<{ sku: string }>('select distinct sku from purchases where user_id = $1 and revoked_at is null', [userId]);
  const skus = rows.map((r) => r.sku);
  return { skus, grants: new Set(products.filter((p) => skus.includes(p.sku)).flatMap((p) => p.grants)) };
}

/** Un reçu ne compte qu'une fois. S'il est représenté depuis un autre compte, le droit déménage, il ne se duplique pas. */
export async function grant(db: Queryable, provider: string, ref: string, userId: string, sku: string): Promise<void> {
  await db.query(
    `insert into purchases(provider, ref, user_id, sku) values ($1, $2, $3, $4)
     on conflict (provider, ref) do update set user_id = excluded.user_id`,
    [provider, ref, userId, sku],
  );
}

// --- Stripe (web) -----------------------------------------------------------

let stripe: Stripe | undefined;
const stripeClient = () => {
  if (!config.stripeKey) throw new RuleError('payments_unavailable', 409);
  return (stripe ??= new Stripe(config.stripeKey));
};

export async function stripeCheckout(user: User, sku: string, lang: Lang): Promise<string> {
  const p = productBySku(sku);
  const s = await stripeClient().checkout.sessions.create({
    mode: 'payment',
    customer_email: user.email ?? undefined,
    line_items: [{ quantity: 1, price_data: { currency: 'eur', unit_amount: p.cents, product_data: { name: `Totally Not Guilty · ${t(p.name, lang)}` } } }],
    metadata: { userId: user.id, sku },
    payment_intent_data: { metadata: { userId: user.id, sku } },
    locale: lang,
    success_url: `${config.publicUrl}/?paid=1`,
    cancel_url: `${config.publicUrl}/?paid=0`,
  });
  return s.url!;
}

export async function stripeWebhook(db: Db, raw: string, signature: string): Promise<void> {
  let ev: Stripe.Event;
  try {
    ev = await stripeClient().webhooks.constructEventAsync(raw, signature, config.stripeWebhookSecret);
  } catch {
    throw new RuleError('bad_signature', 400);
  }
  if (ev.type === 'checkout.session.completed' || ev.type === 'checkout.session.async_payment_succeeded') {
    const s = ev.data.object;
    if (s.payment_status !== 'paid') return;
    const { userId, sku } = s.metadata ?? {};
    const ref = typeof s.payment_intent === 'string' ? s.payment_intent : s.id;
    if (userId && sku && products.some((p) => p.sku === sku)) await grant(db, 'stripe', ref, userId, sku);
  } else if (ev.type === 'charge.refunded') {
    const ch = ev.data.object;
    if (ch.refunded && typeof ch.payment_intent === 'string') {
      await db.query(`update purchases set revoked_at = now() where provider = 'stripe' and ref = $1`, [ch.payment_intent]);
    }
  }
}

// --- Google Play (Android) --------------------------------------------------

let gToken: { value: string; until: number } | undefined;
async function googleToken(): Promise<string> {
  if (gToken && gToken.until > Date.now()) return gToken.value;
  if (!config.googleServiceAccount) throw new RuleError('payments_unavailable', 409);
  const sa = JSON.parse(config.googleServiceAccount) as { client_email: string; private_key: string };
  const now = Math.floor(Date.now() / 1000);
  const b64 = (o: unknown) => Buffer.from(JSON.stringify(o)).toString('base64url');
  const body = `${b64({ alg: 'RS256', typ: 'JWT' })}.${b64({ iss: sa.client_email, scope: 'https://www.googleapis.com/auth/androidpublisher', aud: 'https://oauth2.googleapis.com/token', iat: now, exp: now + 3600 })}`;
  const jwt = `${body}.${createSign('RSA-SHA256').update(body).sign(sa.private_key, 'base64url')}`;
  const r = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    body: new URLSearchParams({ grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer', assertion: jwt }),
  });
  if (!r.ok) throw new Error(`oauth google ${r.status}`);
  const j = (await r.json()) as { access_token: string; expires_in: number };
  gToken = { value: j.access_token, until: Date.now() + (j.expires_in - 120) * 1000 };
  return gToken.value;
}

export async function googleVerify(db: Db, user: User, sku: string, purchaseToken: string): Promise<void> {
  productBySku(sku);
  if (!purchaseToken || purchaseToken.length > 1000) throw new RuleError('bad_receipt', 400);
  const url = `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${config.androidPackage}/purchases/products/${encodeURIComponent(sku)}/tokens/${encodeURIComponent(purchaseToken)}`;
  const r = await fetch(url, { headers: { authorization: `Bearer ${await googleToken()}` } });
  if (!r.ok) throw new RuleError('bad_receipt', 400);
  const j = (await r.json()) as { purchaseState?: number };
  if (j.purchaseState !== 0) throw new RuleError('not_paid', 402);
  await grant(db, 'google', purchaseToken, user.id, sku);
}

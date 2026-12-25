import { fileURLToPath } from 'node:url';

const env = process.env;
const int = (v: string | undefined, d: number) => (v && Number.isFinite(Number(v)) ? Number(v) : d);

export const config = {
  production: env.NODE_ENV === 'production',
  port: int(env.PORT, 8080),
  /** Adresse de ce serveur. Render fournit la sienne tout seul. */
  publicUrl: (env.PUBLIC_URL || env.RENDER_EXTERNAL_URL || 'http://localhost:8080').replace(/\/$/, ''),
  /** Adresse du site, seulement s'il est hébergé ailleurs (Firebase, Vercel…). */
  webUrl: (env.WEB_URL || env.PUBLIC_URL || env.RENDER_EXTERNAL_URL || 'http://localhost:8080').replace(/\/$/, ''),
  webDir: env.WEB_DIR ?? fileURLToPath(new URL('../../app/build/web', import.meta.url)),
  allowedOrigins: (env.ALLOWED_ORIGINS ?? '*').split(',').map((s) => s.trim()),
  proxyHops: int(env.TRUSTED_PROXY_HOPS, env.NODE_ENV === 'production' ? 1 : 0),

  /** Postgres en production ; sans DATABASE_URL, base embarquée dans DATA_DIR (ou en mémoire). */
  databaseUrl: env.DATABASE_URL ?? '',
  dataDir: env.DATA_DIR ?? '',

  aiKey: env.ANTHROPIC_API_KEY ?? '',
  /** Identifiant exact du modèle. Vide : le plus récent de la famille SUSPECT_MODEL_FAMILY. */
  aiModel: env.SUSPECT_MODEL ?? '',
  aiModelFamily: env.SUSPECT_MODEL_FAMILY ?? 'haiku',
  aiTimeoutMs: int(env.AI_TIMEOUT_MS, 9000),
  /** Garde-fou de facture : au-delà, le moteur de secours joue les suspects jusqu'à minuit UTC. */
  aiDailyLimit: int(env.AI_DAILY_LIMIT, 20000),
  maxGamesPerDay: int(env.MAX_GAMES_PER_DAY, 15),

  stripeKey: env.STRIPE_SECRET_KEY ?? '',
  stripeWebhookSecret: env.STRIPE_WEBHOOK_SECRET ?? '',
  googleServiceAccount: env.GOOGLE_PLAY_SERVICE_ACCOUNT_JSON ?? '',
  androidPackage: env.ANDROID_PACKAGE ?? 'com.totallynotguilty.app',
  /** Achats fictifs pour développer sans Stripe ni Google. Impossible en production. */
  testPayments: env.TEST_PAYMENTS === '1' && env.NODE_ENV !== 'production',

  /** Désactivable pour les tests automatiques uniquement. */
  rateLimits: env.RATE_LIMITS !== 'off' || env.NODE_ENV === 'production',

  resendKey: env.RESEND_API_KEY ?? '',
  mailFrom: env.MAIL_FROM ?? '',
  contactEmail: env.CONTACT_EMAIL ?? 'contact@example.com',
};

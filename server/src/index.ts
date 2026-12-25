import { serve } from '@hono/node-server';
import { createApp } from './app.js';
import { config } from './config.js';
import { openDb } from './db.js';

const db = await openDb();
const app = createApp({ db });
const server = serve({ fetch: app.fetch, port: config.port }, (i) => {
  console.log(`Totally Not Guilty : http://localhost:${i.port}`);
  console.log(`  suspects : ${config.aiKey ? 'IA' : 'moteur de secours (ANTHROPIC_API_KEY absente)'}`);
  console.log(`  base     : ${config.databaseUrl ? 'Postgres' : config.dataDir ? `embarquée (${config.dataDir})` : 'en mémoire, tout sera perdu à l’arrêt'}`);
  if (config.production && !config.databaseUrl) console.warn('  ATTENTION : DATABASE_URL manquante en production, les achats ne seront pas conservés.');
  if (config.production && config.stripeKey && !config.stripeWebhookSecret) console.warn('  ATTENTION : STRIPE_WEBHOOK_SECRET manquant, les paiements web ne débloqueront rien.');
});
for (const s of ['SIGINT', 'SIGTERM'] as const) {
  process.on(s, () => server.close(() => void db.close().then(() => process.exit(0))));
}

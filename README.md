# Totally Not Guilty

Ils sont tous innocents. Enfin, c'est ce qu'ils disent.

Un jeu d'enquête absurde : tu interroges des suspects improbables à la voix, ils improvisent, ils mentent mal, et tu cries « COUPABLE ! » au tribunal. Une seule base de code Flutter pour Android et le web, et un petit serveur qui garde les secrets.

- **Le pourquoi du jeu** (recherches, boucle, monétisation) : [GDD.md](GDD.md)
- **La fiche Play Store prête à copier** : [store/fiche-play-store.md](store/fiche-play-store.md)

## Ce qu'il y a dedans

| Dossier | Contenu |
|---|---|
| `app/` | Le jeu Flutter : écrans, dessins, sons, voix, mode streamer |
| `server/` | Serveur Node : affaires, IA des suspects, comptes, paiements, votes |
| `store/` | Icône, image de présentation, captures, textes du Play Store |
| `tools/` | Scripts de build, génération des sons et des données de test |

4 affaires, 12 suspects, 3 vérités par affaire, 8 modificateurs, en français et en anglais.

## Lancer le jeu sur ton ordinateur

Il faut [Node 22](https://nodejs.org) et [Flutter 3.50.4](https://docs.flutter.dev/get-started).

```bash
tools/build_web.sh                          # fabrique le site
cd server && npm ci && cp .env.example .env
npm run dev                                 # ouvre http://localhost:8080
```

Sans `ANTHROPIC_API_KEY` dans `.env`, les suspects jouent des répliques écrites à l'avance : tout le jeu reste jouable. Avec `TEST_PAYMENTS=1`, les achats sont fictifs.

Tests : `cd server && npm test`, puis `cd app && flutter test`.

## Mettre en ligne (gratuit)

1. **Base de données** : crée un projet sur [Neon](https://neon.com) et copie l'adresse `postgresql://…`.
2. **Serveur et site** : sur [Render](https://render.com), New > Blueprint > ce dépôt. Render lit `render.yaml` et demande les valeurs ci-dessous. Le site et le serveur sont à la même adresse.
3. Ouvre l'adresse donnée par Render. C'est jouable.

| Variable | Rôle | Obligatoire |
|---|---|---|
| `DATABASE_URL` | Adresse Neon | Oui |
| `CONTACT_EMAIL` | Adresse publique affichée dans la politique de confidentialité | Oui |
| `ANTHROPIC_API_KEY` | Suspects improvisés par l'IA | Pour l'IA |
| `STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET` | Paiement sur le web | Pour vendre sur le web |
| `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` | Vérification des achats Android | Pour vendre sur Android |
| `RESEND_API_KEY`, `MAIL_FROM` | E-mail « mot de passe oublié » | Conseillé |

L'offre gratuite de Render s'endort après 15 minutes sans visite : la première personne attend environ une minute, et le jeu l'affiche. Avant une vidéo ou un stream, passe à l'offre payante la moins chère.

**Site sur Firebase ou Vercel** (facultatif, le serveur reste sur Render) :

```bash
tools/build_web.sh https://ton-serveur.onrender.com https://ton-site.web.app
firebase deploy --only hosting              # ou : vercel deploy --prod app/build/web
```

Mets ensuite l'adresse du site dans `WEB_URL` sur Render.

### Paiement web

Dans Stripe, ajoute un webhook vers `https://ton-serveur/api/pay/stripe/webhook` avec les événements `checkout.session.completed`, `checkout.session.async_payment_succeeded` et `charge.refunded`. Copie son secret dans `STRIPE_WEBHOOK_SECRET`. Commence avec les clés de test de Stripe.

## Publier sur le Play Store

1. **Clé de signature**, à créer une seule fois et à sauvegarder dans deux endroits. Ne la mets jamais dans le dépôt.

   ```bash
   keytool -genkeypair -v -keystore app/android/upload.jks -alias upload -keyalg RSA -keysize 4096 -validity 10000
   ```

2. **Fichier `app/android/key.properties`** (ignoré par git) :

   ```properties
   storeFile=upload.jks
   storePassword=…
   keyAlias=upload
   keyPassword=…
   ```

3. **Fabriquer l'app**, au choix :
   - sur ton ordinateur, avec Android Studio installé : `tools/build_android.sh https://ton-serveur.onrender.com 1` (augmente le numéro à chaque envoi) ;
   - sans rien installer : crée les secrets GitHub `ANDROID_KEYSTORE_BASE64` (résultat de `base64 -w0 app/android/upload.jks`) et `ANDROID_KEYSTORE_PASSWORD`, puis Actions > App Android > Run workflow. Ce bouton apparaît une fois le code sur la branche `main`.
4. **Play Console** : crée l'app, envoie le fichier `.aab`, copie les textes et réponses de `store/fiche-play-store.md`, crée les cinq produits.
5. **Achats** : crée un compte de service Google Cloud, invite-le dans la Play Console avec le droit de gérer les commandes, et colle son fichier JSON sur une ligne dans `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON`.

L'adresse du serveur est inscrite dans l'app : si elle change, il faut refaire l'AAB.

## Décisions prises

| Sujet | Choix | Raison |
|---|---|---|
| Format | Parties de 6 à 9 minutes, 12 questions, 3 suspects | Assez court pour une vidéo, assez long pour un retournement |
| Vérité | Fixée et vérifiée par le serveur, 3 versions par affaire | Une IA seule change d'alibi et rend l'enquête insoluble |
| Rôle de l'IA | Le ton, les blagues, la mauvaise foi. Jamais les faits | L'enquête reste juste, chaque partie reste différente |
| Sans IA | Répliques écrites à l'avance en secours | Panne, limite de budget ou clé absente : on joue quand même |
| Modèle d'IA | Famille `haiku`, version la plus récente choisie toute seule | Réponse rapide, environ un centime par partie. Réglable avec `SUSPECT_MODEL` |
| Coût maîtrisé | 20 000 répliques IA par jour, 15 parties par personne et par jour | Un pic viral ne vide pas ton compte |
| Moment à filmer | MYTHO !, puis le procès où l'on crie le verdict | C'est là que les gens filment, même quand ils se trompent |
| Clip | Rejoué et encodé sur l'appareil, 9 secondes, vertical, avec le logo | Aucun serveur vidéo à payer |
| Style visuel | Dessins au trait tremblé faits en code, yeux globuleux partout | Identité propre, net sur toutes les tailles, téléchargement léger |
| Sons et musique | Synthétisés par `tools/make_audio.py` | Aucun droit d'auteur, donc aucun stream coupé |
| Voix | Reconnaissance et synthèse de l'appareil ou du navigateur | Gratuit, immédiat, et aucun son envoyé à notre serveur |
| Micro absent | Clavier, questions suggérées, bouton à la place du cri | Jouable partout, y compris dans le bus |
| Vote du chat | Chat Twitch avec !1 !2 !3, ou page web avec QR code | Marche aussi sur YouTube, Kick et TikTok, sans autorisation |
| Streamer | Le vote conseille, le joueur tranche. E-mail et prix cachés | La tension reste à l'antenne |
| Hébergement | Un seul service pour le site et le serveur | Une adresse, un déploiement, rien à relier |
| Prix | Affaire 1,99 €, Saison 4,99 €, Dingueries 2,99 €. Sans pub ni abonnement | Achat impulsif, facile à expliquer en vidéo |
| Paiement web | Stripe, compte demandé avant l'achat | L'achat se retrouve sur Android et inversement |
| Package | `com.totallynotguilty.app` | Définitif après la première publication |

## Ce qui a été essayé, et ce qui ne l'a pas été

- **Essayé** : parties complètes dans Chromium (PC, téléphone, streamer, tout à la voix avec un micro simulé), comptes sur deux appareils, votes, partage d'image et de clip. Sur un téléphone Android virtuel : lancement, connexion au serveur, scène de crime, fabrication du clip. Les écrans sont vérifiés sur sept formats, dans les deux langues.
- **Pas essayé, faute de comptes ou de matériel** : l'IA des suspects avec une vraie clé, Stripe, Google Play et Resend réels, la construction de l'image Docker, un vrai téléphone (micro, voix, vibrations). Fais une partie et un achat de test avant d'ouvrir au public.

## Sécurité

- Aucune clé dans l'app ni dans le site : tout passe par le serveur.
- Les solutions des affaires sont dans `server/src/content/`. **Garde ce dépôt privé**, sinon les réponses sont publiques.
- Statistiques et signalements de répliques : `GET /api/admin` avec l'en-tête `authorization: Bearer <ADMIN_TOKEN>`.

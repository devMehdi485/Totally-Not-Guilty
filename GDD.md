# Totally Not Guilty : document de game design

> Un marié-ballon a éclaté pendant son mariage. Tous les invités piquent.
> Tu as 12 questions, un micro et un gros bouton rouge « MYTHO ! ».

Ce document fixe le format du jeu **avant** le code. La partie 1 résume ce que la recherche montre, la partie 2 en tire le format, les parties 3 à 9 décrivent le jeu.

---

## 1. Ce que la recherche montre

Recherche menée en décembre 2026. Beaucoup de chiffres disponibles viennent de blogs, de trackers tiers ou des studios eux-mêmes ; la colonne « Fiabilité » le signale. Rien n'a été inventé pour combler un trou.

### 1.1 Les jeux qui ont percé grâce aux clips et aux streamers

| Constat | Source | Fiabilité |
|---|---|---|
| Les succès de 2025 (R.E.P.O. ≈ 18,5 M de copies, PEAK ≈ 15,4 M, Schedule I ≈ 9,1 M) sont des jeux peu chers (5 à 20 $) où **l'accident devient une blague**, et où la blague circule en clip. | [AppMagic via GameDev Reports](https://gamedevreports.substack.com/p/appmagic-friendslop-games-in-2025), [InGamer](https://note.com/ingamebeholder/n/n345b88e8955b?hl=en) | Moyenne (estimations) |
| Dans PEAK, ce sont les **voix qui crient** qui font le stream. | [InGamer](https://note.com/ingamebeholder/n/n345b88e8955b?hl=en) | Qualitatif |
| Ces jeux s'éteignent vite : rétention J30 d'environ 3 %, et environ 60 % des revenus dans les 3 premiers mois, par manque de progression profonde. | [AppMagic](https://gamedevreports.substack.com/p/appmagic-friendslop-games-in-2025), [Newzoo via Yomimono](https://yomimono.id/newzoo-tracks-24-friendslop-titles-and-690-million-in-sales) | Moyenne |
| « Steal a Brainrot » dépasse 25 M de joueurs simultanés avec des **personnages absurdes à collectionner** et des événements à heure fixe. | [PocketGamer.biz](https://www.pocketgamer.biz/robloxs-steal-a-brainrot-becomes-first-game-to-surpass-25m-concurrent-players) | Bonne |
| L'humour brain rot, c'est une prémisse surréaliste, sans enjeu, dite **avec le plus grand sérieux**, et des noms qu'on répète. | [OpusClip](https://www.opus.pro/blog/brainrot-field-guide-2026), [Fortune](https://fortune.com/2025/09/07/what-is-italian-brain-rot-gen-z-social-media-tiktok/) | Qualitatif |

### 1.2 Les jeux à IA générative

| Constat | Source | Fiabilité |
|---|---|---|
| *Suck Up!* (baratiner des PNJ pilotés par IA) a percé via CaseOh et LankyBox ; le studio revendique 80 M de vues TikTok. Mais seulement 61 % d'avis positifs sur Steam : **le clip attire, le jeu ne retient pas.** | [Know Your Meme](https://knowyourmeme.com/memes/subcultures/suck-up), [Steam](https://store.steampowered.com/app/2726370/Suck_Up/) | Chiffres de vues : déclaratif |
| *Death by AI* : entre 5 et 7 M de joueurs en quelques semaines sur Discord. Une phrase tapée, un verdict drôle, des amis témoins. | [Discord](https://discord.com/build-case-studies/playroom), [Playroom](https://playroom.substack.com/p/5m-players-on-discord-game) | Déclaratif |
| *Vaudeville* (enquête, PNJ libres) : avis « moyens ». Reproches récurrents : **voix raides, réponses lentes, suspects qui changent d'alibi**. | [Fyros](https://fyrosgamesstudio.com/ai/vaudeville-ai-detective-game-review) | Moyenne |
| Étude universitaire sur un jeu d'interrogatoire à LLM : quand le modèle est seul aux commandes, ses erreurs sont surtout des **faux alibis non écrits (57,9 %)** et des **fausses pistes ou objets inventés (27,6 %)**. Remède : une structure de connaissances qui vérifie les faits. | [arXiv 2609.23043](https://arxiv.org/html/2609.23043) | Bonne |
| *AI Interrogation* sur Roblox : pic de 7 966 joueurs simultanés, visites d'environ 11 min, une affaire par jour. Puis des sites publient **toutes les réponses**, et l'audience tombe à quelques centaines. | [Rolimons](https://www.rolimons.com/game/109547184439419), [BloxBunny](https://bloxbunny.com/games/10649457157/ai-interrogation), [solutions publiées](https://mobilegaminghub.com/ai-interrogation-walkthrough-all-case-answers-roblox/) | Bonne pour les chiffres ; le lien de cause à effet est notre lecture |
| *Interrogation* (J BOIS, Roblox) : plus de 10 M de visites avec une règle courte, **10 questions pour faire avouer**. | [Roblox](https://www.roblox.com/games/129479652720061/Interrogation) | Bonne |

### 1.3 Les jeux d'enquête et de déduction

| Constat | Source |
|---|---|
| *Clues by Sam* passe à plus de 50 000 joueurs par jour ; son plus gros bond vient d'**un seul streamer** (Northernlion). | [Wikipédia](https://en.wikipedia.org/wiki/Clues_By_Sam) |
| Wordle : la grille d'emojis est une pub gratuite parce qu'elle **ne révèle rien**. | [Webflow](https://webflow.com/blog/wordle-design), [Game Developer](https://www.gamedeveloper.com/marketing/josh-wardle-reflects-on-the-the-unconventional-road-to-wordle-s-success) |
| Les références (Golden Idol, Roottrees, Obra Dinn) valident la déduction **par le jeu**, jamais « au feeling ». | [PC Gamer](https://www.pcgamer.com/games/adventure/im-obsessed-with-detective-games-and-i-think-these-9-prove-that-2025-was-the-best-year-for-the-genre-ever) |
| Un coupable fixe transforme l'enquête en solution à recopier ; *Murderous Muses* tire le coupable au sort. La génération aléatoire pure ne donne pas pour autant une bonne enquête (*Shadows of Doubt*). | [Xbox Wire](https://news.xbox.com/en-us/?p=192184) |

### 1.4 Formats, rétention, streaming

- **Durée des clips.** Les guides se contredisent (15 à 45 s pour l'un, 60 à 90 s pour l'autre), mais tous veulent une accroche dans les **2 premières secondes** ([Eklipse](https://blog.eklipse.gg/beginner-guide-2/tiktok-algorithm-gaming-creators.html)). Les vidéos de 0 à 10 s ont le meilleur taux de complétion ([Fanpage Karma](https://www.fanpagekarma.com/insights/?p=15609)).
- **Rétention.** Médiane mobile 2025 : environ 22 % à J1 et un peu moins de 4 % à J7 ; les 10 % meilleurs font 40 % et 12 % ([GameAnalytics](https://gamedevreports.substack.com/p/gameanalytics-mobile-and-pc-game)).
- **Chat.** Les intégrations qui marchent font **voter** à des moments précis plutôt que d'ouvrir un micro général ([Twitch](https://medium.com/twitch-news/a-twitch-integration-lets-the-viewers-call-the-shots-b5eae972d3ef)). Nous n'avons trouvé aucune étude chiffrée prouvant un gain d'audience.
- **Règles Google Play.** Une app à IA générative doit permettre de **signaler une réponse sans quitter l'app** ([Google](https://support.google.com/googleplay/android-developer/answer/13985936)), et les nouvelles apps doivent cibler l'**API 36** depuis le 31 août 2026 ([Google](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en)).

---

## 2. Le format qui en découle

| Leçon | Décision dans Totally Not Guilty |
|---|---|
| Le clip attire, le jeu retient rarement | Le jeu produit un moment fort **toutes les minutes** (le bouton MYTHO) et un final (le Procès), mais la vraie accroche longue durée est la collection de vérités |
| Les solutions publiées tuent l'enquête | Chaque affaire a **3 vérités écrites à la main** : chacun des 3 suspects peut être le coupable, avec des indices différents. Avoir vu un stream ne donne pas la réponse |
| L'IA invente des alibis et des preuves | **Les faits sont verrouillés par le serveur.** L'IA joue la comédie ; elle ne décide jamais si une preuve contredit un mensonge |
| Réponses lentes et voix raides cassent tout | Réponses de 1 à 3 phrases, un suspect qui panique à l'écran pendant l'attente, des voix volontairement ridicules plutôt que réalistes |
| 10 questions suffisent pour 10 M de visites | Budget de **12 questions** pour 3 suspects. Pas de chrono : la lenteur du réseau ne punit personne |
| Le partage doit être sans spoiler | Rapport d'enquête en emojis, sans nom de coupable |
| Le son qui sort du stream, c'est la voix du joueur | On **parle** au suspect, et l'accusation finale se **crie** |
| Un seul streamer peut tout changer | Mode streamer dès le MVP : vote du chat, sous-titres géants, infos privées masquées |
| La nouveauté quotidienne fait revenir | **Crime du jour** : même vérité et même dinguerie pour tout le monde, une tentative |

**En une phrase :** une enquête de 6 à 9 minutes, à la voix, où l'on attrape des objets ridicules en flagrant délit de mensonge, et qui se termine par un procès fait pour être filmé.

### Budget d'une partie

| Phase | Durée | Émotion visée |
|---|---|---|
| Flash info | 10 s | « Attends, quoi ? » |
| Scène de crime | 45 à 90 s | Curiosité |
| Interrogatoire | 4 à 6 min | Rire, puis « JE LE SAVAIS » |
| Le Procès | 25 s | Le moment filmé |
| Résultats | 20 s | « Encore une, il manque 2 vérités » |

---

## 3. La boucle de jeu

1. **Flash info.** Un présentateur débite l'absurde avec sérieux.
2. **Scène de crime.** 6 objets à fouiller. Chaque trouvaille va dans le carnet. Certaines réduisent la liste des suspects, d'autres serviront à démonter un alibi, une ne sert à rien (mais elle est drôle).
3. **Interrogatoire.** Chaque suspect ouvre avec sa **version officielle** (son alibi), notée au carnet. Le joueur parle ou tape. Chaque question coûte 1 sur 12. La jauge de **panique** monte quand on touche juste.
4. **MYTHO ! (EN : CAP!)** Le cœur du jeu. Le joueur écrase le bouton et plaque une preuve sur la table.
   - **Bonne preuve :** le suspect craque. Alarme, écran qui tremble, crise de nerfs, et une révélation au carnet.
   - **Mauvaise preuve :** le suspect se moque, et ça coûte 2 questions.
5. **Le Procès.** Choix du coupable, du mobile et de la preuve qui tue. Lumières coupées, roulement de tambour, projecteur qui hésite, puis le joueur **crie « COUPABLE ! »** (ou maintient le bouton). Le suspect s'effondre dans un monologue improvisé à partir de la partie, ou bien tombe le tampon **TOTALLY NOT GUILTY**, pendant que le vrai coupable file.
6. **Résultats.** Note, rapport en emojis, image et clip 9:16, vérité ajoutée à la collection.

### Pourquoi l'enquête reste toujours résoluble

Chaque vérité est écrite puis vérifiée par un test automatique (`server/test/content.test.ts`) :

- la scène contient toujours les 6 trouvailles ;
- les indices matériels se recoupent sur **deux suspects**, dont le coupable : la scène seule ne suffit jamais ;
- chaque suspect a **un** mensonge et **une** preuve qui le démonte ;
- faire craquer un innocent révèle son secret honteux **et le met hors de cause** ; faire craquer le coupable révèle son mobile sans qu'il avoue ;
- donc, dans tous les cas, 1 ou 2 bons « MYTHO » suffisent à conclure avec certitude.

### Ce que fait l'IA, et ce qu'elle ne fait pas

| Le serveur décide | L'IA improvise |
|---|---|
| Qui est coupable, mobile, preuves | Les mots, les blagues, les digressions |
| L'alibi exact de chaque suspect | La façon de le défendre |
| Si une preuve démonte un mensonge | La crise de nerfs |
| Ce que contient le carnet | L'émotion affichée |
| Score, vote, achats | Le monologue du Procès |

Si l'IA est indisponible, trop lente, refuse, ou si le budget du jour est atteint, un **moteur de secours** écrit à la main prend le relais. Un live ne s'arrête jamais sur un message d'erreur.

---

## 4. Les affaires du MVP

Règle maison : **personne ne meurt.** Les victimes sont dégonflées, ramollies, fondues ou croquées, et surtout vexées.

| Affaire | Accroche | Suspects | Accès |
|---|---|---|---|
| **Le marié a fait POP** | Le marié était un ballon. Tous les invités piquent. | Rosa Piquetout, mariée-cactus collante ; DJ Kipik, hérisson qui parle en drops ; Maître Fourchette, traiteur snob qui méprise les cuillères | Gratuit |
| **Flaque au sauna** | Un bonhomme de neige est allé au sauna. Il voulait juste transpirer un peu. | Coach Turbo, sèche-cheveux de motivation ; Yétina, yéti skincare qui chuchote ; Carl Carotte, son ex-nez parti en solo | Payant |
| **Qui a croqué la Lune ?** | Il en manque un bout. Il y a des traces de dents. | Solange Soleil, diva brûlante ; Zblorg, touriste alien qui note tout sur 5 ; Commandant Bajoues, hamster qui n'a RIEN dans les joues | Payant |
| **Céréales Killer** | Un influenceur retrouvé mou dans un bol géant. | Don Plumeone, pigeon parrain ; Mamie Headshot, gameuse toxique ; Frédo le Frigo, dont la lumière s'allume quand il ment | Payant |

4 affaires × 3 vérités = **12 enquêtes écrites**, multipliées par les dingueries et l'improvisation.

### Les dingueries (modificateurs)

Une consigne de jeu tirée au sort transforme le ton de toute l'affaire : tout le monde rime, telenovela, commentaire sportif, téléachat, ASMR, taverne médiévale, paranoïa (« et si c'était TOI ? »), film d'horreur au ralenti. Coût de production quasi nul, énorme variété, très filmable.

---

## 5. Direction artistique

**Idée centrale : les yeux qui bougent.** Tout, dans ce monde, a des yeux en plastique collés dessus, et ils regardent ailleurs quand on ment. C'est le logo (les deux O de « TOTALLY NOT »), l'icône, le chargement et un vrai indice de jeu.

- **Trait vivant.** Tous les dessins sont tracés par le code avec un contour épais qui tremble légèrement, comme un dessin animé fait main. Aucune image importée, aucun asset d'un autre jeu.
- **Le mur de tapissage.** Les lignes de taille des photos d'identité judiciaire servent de décor, de grille et de séparateurs.
- **Le tampon.** Les verdicts claquent à l'écran comme un coup de tampon.
- **Couleurs.** Encre `#17132B`, papier `#FFF4DC`, moutarde `#FFC53D`, tomate `#FF4D3A`, menthe `#2FCFA0`, bleu commissariat `#3D6BFF`, rose chewing-gum `#FF8FC7`. Chaque affaire a sa dominante.
- **Typo.** *Bagel Fat One* pour crier, *Gabarito* pour lire, *Courier Prime* pour les pièces à conviction.
- **Son.** Musique « polar de supermarché » (contrebasse, clavecin en plastique, kazoo), entièrement synthétisée pour le jeu.
- **Voix.** Chaque suspect a hauteur, débit et tics propres, plus un charabia de secours si l'appareil n'a pas de synthèse vocale.

---

## 6. Web, PC et streaming

- **Sur PC**, l'interrogatoire est un plateau : dossiers à gauche, suspect sur scène au centre, carnet et transcription à droite. Ce n'est pas une app de téléphone étirée.
- **Mode streamer** : sous-titres géants, coin libre pour la webcam, e-mail, achats et codes masqués, vote du chat affiché en direct.
- **Vote du chat**, deux voies : lecture directe du chat Twitch (`!1`, `!2`, `!3`, sans connexion du streamer), ou page de vote par lien et QR code, qui marche avec YouTube, Kick, TikTok Live ou un salon.
- Le vote est **consultatif** : le streamer garde le dernier mot, donc il peut trahir son chat. C'est du contenu.

---

## 7. Progression

- **Collection de vérités** : 0/3 par affaire. C'est la raison de rejouer.
- **Grades** : de « Stagiaire préposé au café » à « Légende du commissariat ».
- **Série quotidienne** via le crime du jour.
- La progression est stockée côté serveur : identique sur Android et sur le web avec le même compte.

---

## 8. Monétisation

| Produit | Prix conseillé | Contenu |
|---|---|---|
| *Le marié a fait POP* | Gratuit | Affaire complète, 3 vérités, rejouable |
| Une affaire | 1,99 € | 3 vérités, à vie |
| Pack Saison 1 | 4,99 € | Les 3 affaires payantes |
| Pack Dingueries | 2,99 € | Choix libre du modificateur, et 4 modificateurs exclusifs |

- Achats uniques, à vie. **Pas de pub, pas de vies, pas de loot box** : public 13+, et un stream coupé par une pub est un stream perdu.
- Android : Google Play Billing. Web : Stripe Checkout. Les droits sont attachés au **compte**, valables des deux côtés, et toujours vérifiés par le serveur.
- Le crime du jour utilise l'affaire gratuite : le joueur gratuit a une raison de revenir, les affaires payantes gardent leur valeur.

---

## 9. Sécurité, public 13+

- Humour absurde, jamais haineux ni sexuel ; aucune personne réelle ; aucune marque réelle.
- Consignes strictes à l'IA, filtre côté serveur sur les questions et sur les réponses, moteur de secours en cas de refus.
- Bouton **Signaler** sur chaque réponse de l'IA, comme l'exige Google Play.
- Le son du micro n'est jamais envoyé à notre serveur : la transcription est faite par le service vocal de l'appareil ou du navigateur, seul le texte part.
- Suppression du compte depuis l'app et depuis une page web.

---

## 10. Ce qu'il faudra mesurer

| Indicateur | Cible de départ | Pourquoi |
|---|---|---|
| Parties terminées / commencées | 60 % | Le Procès est le moment partagé : il faut y arriver |
| « MYTHO » réussis par partie | ≥ 1,5 | En dessous, l'enquête est trop dure ou mal lisible |
| 2e partie dans la même session | 35 % | Vérifie que les vérités multiples font rejouer |
| Partages / parties terminées | 10 % | Moteur de croissance |
| J1 / J7 | 30 % / 8 % | Entre la médiane et le top 10 % du marché |

Ces cibles sont des hypothèses de travail, pas des prévisions.

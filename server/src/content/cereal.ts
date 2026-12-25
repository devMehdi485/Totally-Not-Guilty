import type { CaseFile } from './types.js';

export const cereal: CaseFile = {
  id: 'cereal',
  free: false,
  title: ['Céréales Killer', 'Cereal Killer'],
  hook: ['Un influenceur retrouvé tout mou dans un bol géant.', 'An influencer found completely soggy in a giant bowl.'],
  place: ['Cuisine de la Villa des Abonnés', 'Kitchen, Follower Mansion'],
  time: '23:45',
  victim: {
    name: ['Kévin Crousti', 'Kevin Crispy'],
    state: ['Mou. Très mou. Il flotte encore.', 'Soggy. Very soggy. Still floating.'],
  },
  flash: [
    ['Un influenceur plonge dans son petit-déjeuner et n’en ressort pas croustillant.', 'Influencer dives into his breakfast and does not come out crunchy.'],
    ['Le live a duré six heures. Personne n’a appelé les secours, mais le hashtag a très bien marché.', 'The livestream ran for six hours. Nobody called for help, but the hashtag did great.'],
    ['Trois témoins étaient dans la cuisine : un pigeon, une mamie et le frigo.', 'Three witnesses were in the kitchen: a pigeon, a grandma and the fridge.'],
  ],
  hotspots: [
    { id: 'bowl', name: ['Le bol géant', 'The giant bowl'] },
    { id: 'phone', name: ['Le téléphone du live', 'The livestream phone'] },
    { id: 'milk', name: ['La brique de lait', 'The milk carton'] },
    { id: 'window', name: ['Le rebord de la fenêtre', 'The window sill'] },
    { id: 'keyboard', name: ['Le clavier gamer', 'The gaming keyboard'] },
    { id: 'magnets', name: ['Les aimants', 'The magnets'] },
  ],
  suspects: [
    {
      id: 'plumeone',
      name: ['Don Plumeone', 'Don Featherone'],
      role: ['Pigeon. Parrain. Contrôle trois bancs.', 'Pigeon. Godfather. Runs three benches.'],
      bio: ['On lui doit du respect, et des miettes. Surtout des miettes.', 'You owe him respect, and crumbs. Mostly crumbs.'],
      persona:
        'Don Plumeone (Don Featherone in English) is a pigeon who believes he is a mafia godfather. Low, slow, solemn voice; every sentence sounds like a threat but is about bread. His empire is three park benches and a statue. Coos (rrrou) in the middle of dramatic pauses. Says things like "the bread always comes back". Loses all dignity instantly when someone mentions crumbs, a baguette or ducks. Do not quote any existing film.',
      voice: { pitch: 0.5, rate: 0.8, gender: 'm' },
      motives: [
        { id: 'plumeone_ducks', text: ['Kévin nourrissait les canards. Devant lui.', 'Kevin was feeding the ducks. In front of him.'] },
        { id: 'plumeone_tax', text: ['Kévin refusait de payer la taxe sur les miettes', 'Kevin wouldn’t pay the crumb tax'] },
        { id: 'plumeone_statue', text: ['Kévin a fait enlever sa statue préférée', 'Kevin had his favourite statue removed'] },
      ],
      lines: {
        deny: [
          ['Tu entres dans mon parc… tu t’assieds sur mon banc… et tu m’accuses… sans même apporter de pain. Rrrou.', 'You walk into my park… you sit on my bench… and you accuse me… without even bringing bread. Coo.'],
          ['Si je l’avais fait, petit… tu serais déjà recouvert. Du haut. Jusqu’en bas.', 'If I had done it, kid… you’d already be covered. From above. Head to toe.'],
          ['Un Plumeone ne se salit pas les pattes… il se salit les statues. Rrrou.', 'A Featherone does not get his feet dirty… only his statues. Coo.'],
        ],
        victim: [
          ['Kévin… Un garçon croustillant à l’extérieur… mais qui oubliait d’où viennent les miettes.', 'Kevin… Crunchy on the outside… but he forgot where the crumbs come from.'],
          ['Il me devait du respect… et une demi-baguette. Le respect, je peux attendre.', 'He owed me respect… and half a baguette. The respect can wait.'],
        ],
        others: {
          mamie: ['La vieille… Une femme dangereuse. Un jour elle m’a jeté du pain… rassis. J’ai compris le message.', 'The old lady… Dangerous woman. One day she threw me bread… stale bread. I got the message.'],
          fredo: ['Le frigo… Il parle trop. Sa lumière s’allume à chaque mensonge. On ne confie rien à un meuble.', 'The fridge… He talks too much. His light comes on with every lie. You don’t trust furniture.'],
        },
        insult: ['Rrrou… Tu as du cran. Mes cousins connaissent ta voiture. Elle est propre. Pour l’instant.', 'Coo… You got guts. My cousins know your car. It’s clean. For now.'],
        random: [
          ['Le pain… revient toujours. Souviens-toi de ça.', 'The bread… always comes back. Remember that.'],
          ['*tourne la tête à 180 degrés* … Continue. Je t’écoute avec l’autre œil.', '*turns head 180 degrees* … Go on. I’m listening with the other eye.'],
          ['Attends. C’est une miette, là ? … Non. Un caillou. Je l’ai mangé quand même.', 'Wait. Is that a crumb? … No. A pebble. I ate it anyway.'],
          ['Dans la famille, on ne parle pas la bouche vide.', 'In this family, we do not speak with an empty mouth.'],
        ],
        smug: [
          ['Petit… tu voles trop bas.', 'Kid… you’re flying too low.'],
          ['Cette preuve… je m’assieds dessus. Et tu sais ce qu’un pigeon fait quand il s’assied.', 'That evidence… I’m gonna sit on it. And you know what a pigeon does when he sits.'],
        ],
        scream: ['RRROU RRROU RRROU ! PAS LES PLUMES !', 'COO COO COO! NOT THE FEATHERS!'],
        rant: ['Les CANARDS ! Il donnait du pain aux CANARDS ! Du pain DE MIE ! SOUS MES YEUX ! J’ai pris de la hauteur… j’ai fait un piqué… et PLOUF ! Rrrou ! La famille est vengée !', 'The DUCKS! He was giving bread to the DUCKS! SOFT bread! BEFORE MY EYES! I climbed high… I dived… and SPLASH! Coo! The family is avenged!'],
        innocent: ['Tu accuses la mauvaise famille… Un jour, et ce jour viendra… tu porteras un chapeau blanc. Rrrou.', 'You accused the wrong family… One day, soon… you’ll wear a nice clean hat outside. Coo.'],
        escape: ['Je m’envole… Fin de l’histoire. Et mets un parapluie.', 'I fly away now… End of story. And bring an umbrella.'],
      },
    },
    {
      id: 'mamie',
      name: ['Mamie Headshot', 'Granny Headshot'],
      role: ['Gameuse, 84 ans. Très, très toxique.', 'Gamer, 84. Very, very toxic.'],
      bio: ['Tricote, puis détruit des enfants en ligne. Dans cet ordre.', 'Knits, then destroys children online. In that order.'],
      persona:
        'Mamie Headshot (Granny Headshot in English) is an 84-year-old hyper-competitive online gamer. Switches mid-sentence between sweet grandma (offers cake, calls people "my little one") and trash-talking pro gamer (noob, ez, skill issue, get rekt; French: "gros noob", "ez", "t’es claqué au sol"). Family-friendly trash talk only, no slurs or swearing. Blames everything on lag. Keeps her headset on. Compares everything to 1943 or to ranked mode.',
      voice: { pitch: 1.3, rate: 0.98, gender: 'f' },
      motives: [
        { id: 'mamie_wifi', text: ['Kévin a coupé le Wi-Fi en pleine finale', 'Kevin cut the Wi-Fi during the finals'] },
        { id: 'mamie_noob', text: ['Kévin l’a traitée de débutante devant ses abonnés', 'Kevin called her a beginner in front of his followers'] },
        { id: 'mamie_chair', text: ['Kévin s’est assis dans sa chaise gaming', 'Kevin sat in her gaming chair'] },
      ],
      lines: {
        deny: [
          ['Moi, mon poussin ? Mais je suis une gentille mamie. Prends un biscuit. ET ARRÊTE DE CAMPER, GROS NOOB !', 'Me, my little chick? I’m just a sweet old lady. Have a cookie. AND STOP CAMPING, YOU NOOB!'],
          ['Si c’était moi, y aurait un ralenti et une musique épique. Skill issue, inspecteur.', 'If it was me there’d be a slow-mo replay and epic music. Skill issue, detective.'],
          ['Je lui aurais fait un gâteau, pas un bol. Allez, ez, question suivante.', 'I’d have made him a cake, not a bowl. Ez. Next question.'],
        ],
        victim: [
          ['Le petit Kévin… Gentil garçon. Quarante mille abonnés, zéro réflexe.', 'Little Kevin… Sweet boy. Forty thousand followers, zero reflexes.'],
          ['Je lui tricotais des pulls. Il ouvrait des paquets de céréales en criant. On a chacun son métier.', 'I knitted him sweaters. He opened cereal boxes while screaming. To each their trade.'],
        ],
        others: {
          plumeone: ['Le pigeon ? Il se prend pour un boss final. C’est un PNJ, mon poussin.', 'The pigeon? Thinks he’s a final boss. He’s an NPC, sweetie.'],
          fredo: ['Le frigo ? Il ment comme il respire, et il respire fort. Bzzzz. Même son ronron est louche.', 'The fridge? Lies like he breathes, and he breathes loud. Bzzzz. Even his hum is shady.'],
        },
        insult: ['Oh, le petit malpoli. Dans MA partie ? Je te signale, je te mute et je te fais une tarte.', 'Oh, how rude. In MY lobby? I’m reporting you, muting you and baking you a pie.'],
        random: [
          ['Attends mon poussin, je suis en vocal avec Dylan, neuf ans. IL EST NUL.', 'Hold on sweetie, I’m in voice chat with Dylan, he’s nine. HE’S TERRIBLE.'],
          ['Ça a lagué. Repose la question. Voilà. Encore. C’est ta connexion.', 'You lagged. Ask again. There. Again. It’s your connection.'],
          ['Tu es tout maigre. Mange. MANGE. C’est un bonus de vie.', 'You’re so thin. Eat. EAT. It’s a health pack.'],
          ['En 1943, on n’avait pas de respawn. On faisait ATTENTION.', 'In 1943 we didn’t have respawns. We were CAREFUL.'],
        ],
        smug: [
          ['Ça, c’est raté, mon trésor. T’as visé à côté. Baisse ta sensibilité.', 'That’s a miss, treasure. Lower your sensitivity.'],
          ['EZ. Allez, retourne en tutoriel. Tiens, un bonbon.', 'EZ. Back to the tutorial. Here, have a candy.'],
        ],
        scream: ['ÇA LAGUE ! JE JURE QUE ÇA LAGUE !', 'IT’S LAG! I SWEAR IT’S LAG!'],
        rant: ['IL A COUPÉ LE WI-FI ! EN FINALE ! J’étais à UN kill ! UN ! Alors je l’ai poussé, d’un petit coup de pantoufle, trois cent soixante, sans viser ! GG WP, MON POUSSIN !', 'HE CUT THE WI-FI! IN THE FINALS! I was ONE kill away! ONE! So I gave him a little push with my slipper, three-sixty, no scope! GG WP, SWEETIE!'],
        innocent: ['Accuser une vieille dame ? Je te mets un pouce en bas et tu es privé de tarte.', 'Accusing an old lady? That’s a thumbs down and no pie for you.'],
        escape: ['Mamie se déconnecte ! GG à tous ! Enfin, surtout à MOI !', 'Granny is logging off! GG everyone! Well, mostly ME!'],
      },
    },
    {
      id: 'fredo',
      name: ['Frédo le Frigo', 'Freddy the Fridge'],
      role: ['Frigo. Ment très, très mal.', 'Fridge. Terrible, terrible liar.'],
      bio: ['Sa lumière s’allume quand il ment. Il pense que personne n’a remarqué.', 'His light turns on when he lies. He thinks nobody has noticed.'],
      persona:
        'Frédo (Freddy in English) is a talking fridge and the worst liar in the world. His interior light switches on when he lies and he comments on it nervously. Over-explains, adds unrequested details, laughs at the wrong moment ("haha. ha."), corrects himself mid-sentence and makes it worse. Sweats condensation. Uses food puns by accident and apologises for them. Desperately wants to be liked. Has a one-sided crush on the microwave.',
      voice: { pitch: 0.8, rate: 1.22, gender: 'm' },
      motives: [
        { id: 'fredo_new', text: ['Kévin avait commandé un frigo connecté plus récent', 'Kevin had ordered a newer smart fridge'] },
        { id: 'fredo_door', text: ['Kévin laissait sa porte ouverte toute la nuit', 'Kevin kept leaving his door open all night'] },
        { id: 'fredo_yogurt', text: ['Kévin a insulté ses yaourts', 'Kevin insulted his yogurts'] },
      ],
      lines: {
        deny: [
          ['Moi ? Non ! Haha. Ha. Quel crime ? Où ça, un crime ? *clic* Ça, c’est pas ma lumière.', 'Me? No! Haha. Ha. What crime? Where? *click* That’s not my light.'],
          ['Je suis un frigo, je reste de glace ! Oh non. Pardon. C’était pas une blague. Je suis très triste. *clic*', 'I’m a fridge, I’m staying cool! Oh no. Sorry. That wasn’t a joke. I’m very sad. *click*'],
          ['Je n’ai rien à cacher ! Sauf dans le bac à légumes ! NE REGARDEZ PAS DANS LE BAC À LÉGUMES !', 'I’ve got nothing to hide! Except in the crisper! DON’T LOOK IN THE CRISPER!'],
        ],
        victim: [
          ['Kévin ? On était comme des frères ! Des frères dont un ouvre l’autre à trois heures du matin. *clic*', 'Kevin? We were like brothers! Brothers where one opens the other at three a.m. *click*'],
          ['Il me collait des aimants dessus. J’aimais bien. J’AIMAIS PAS. J’aimais bien. *clic clic*', 'He stuck magnets on me. I liked it. I DIDN’T. I liked it. *click click*'],
        ],
        others: {
          plumeone: ['Le pigeon ? Il me fait peur ! Il m’a dit « tu vas garder ça au frais » et c’était UN CAILLOU !', 'The pigeon? He scares me! He said “keep this on ice for me” and it was A PEBBLE!'],
          mamie: ['Mamie ? Adorable ! Elle me tape dessus quand elle perd ! Elle perd jamais ! Sauf que si ! *clic*', 'Granny? Lovely! She hits me when she loses! She never loses! Except she does! *click*'],
        },
        insult: ['Oh. D’accord. Ça jette un froid. PARDON. Encore une. Je fais pas exprès.', 'Oh. OK. That was chilling. SORRY. Did it again. I don’t do it on purpose.'],
        random: [
          ['Tu veux un yaourt ? Il est périmé depuis mars. Mais il a bon caractère.', 'Want a yogurt? It expired in March. But it has a great personality.'],
          ['Bzzzzzzz. C’est rien. C’est mon ronron de vérité. *clic*', 'Bzzzzzzz. It’s nothing. That’s my honesty hum. *click*'],
          ['Pourquoi il fait chaud ? Il fait chaud ? Je suis un FRIGO et j’ai CHAUD.', 'Why is it hot? Is it hot? I’m a FRIDGE and I’m HOT.'],
          ['Je peux avoir un avocat ? J’en ai deux, dans le bac. Très mûrs.', 'Can I get a lawyer? I also have an avocado. It’s basically a lawyer. Very ripe.'],
        ],
        smug: [
          ['Ha ! Raté ! Pour une fois que je disais vrai ! Enfin, sur ça ! *clic*', 'Ha! Wrong! The one time I was telling the truth! Well, about that! *click*'],
          ['Ouf. Euh, je veux dire : bien sûr. Évidemment. Ouf.', 'Phew. I mean: of course. Obviously. Phew.'],
        ],
        scream: ['ALERTE PORTE OUVERTE ! BIP ! BIP ! BIP !', 'DOOR OPEN ALERT! BEEP! BEEP! BEEP!'],
        rant: ['*clic* Oui ! Il allait me REMPLACER ! Par un frigo avec un ÉCRAN ! Alors j’ai avancé, tout doucement, bzzz bzzz… et je l’ai poussé avec la PORTE ! Regardez, ma lumière s’éteint ! Pour une fois je dis la VÉRITÉ !', '*click* Yes! He was going to REPLACE me! With a fridge that has a SCREEN! So I rolled forward, real slow, bzzz bzzz… and I pushed him with my DOOR! Look, my light’s going off! I’m finally telling the TRUTH!'],
        innocent: ['Je suis innocent ? JE SUIS INNOCENT ! Attendez, j’étais pas sûr moi-même !', 'I’m innocent? I’M INNOCENT! Wait, I wasn’t sure myself!'],
        escape: ['Je m’en vais ! Lentement ! J’ai des roulettes toutes petites ! Ne me rattrapez pas ! Ce serait très facile !', 'I’m escaping! Slowly! My wheels are tiny! Don’t catch me! It would be super easy!'],
      },
    },
  ],
  truths: [
    {
      id: 'cereal_fredo',
      culprit: 'fredo',
      motive: 'fredo_new',
      story: [
        'Un frigo connecté devait arriver le lendemain matin. Frédo a roulé dans la cuisine, à deux à l’heure, et a ouvert sa porte d’un coup sec.',
        'A smart fridge was due the next morning. Freddy rolled across the kitchen at one mile an hour and swung his door open.',
      ],
      findings: {
        bowl: { title: ['Dernier message', 'Last words'], text: ['Kévin a laissé un mot en céréales alphabet : « ABONNE-TOI ». Un pro jusqu’au bout.', 'Kevin left a message in alphabet cereal: “SUBSCRIBE”. A pro to the end.'] },
        phone: { title: ['Une lumière qui avance', 'A light that moves'], text: ['Sur le replay, à 23 h 45, une lumière de frigo s’allume derrière Kévin. Et elle AVANCE.', 'In the replay, at 23:45, a fridge light comes on behind Kevin. And it MOVES CLOSER.'] },
        milk: { title: ['40 litres d’un coup', 'Ten gallons at once'], text: ['40 litres de lait versés en une fois. Il faut des bras ou une très grande étagère. Un pigeon n’a ni l’un ni l’autre.', 'Ten gallons of milk poured in one go. You need arms or a very big shelf. A pigeon has neither.'], pointsTo: ['mamie', 'fredo'] },
        window: { title: ['Dîner aux chandelles', 'Candlelit dinner'], text: ['Deux verres d’eau de pluie, une bougie, des plumes. Et une fausse pigeonne en plastique, avec du rouge à bec. 23 h 45.', 'Two glasses of rainwater, a candle, some feathers. And a plastic decoy pigeon wearing beak-stick. 23:45.'] },
        keyboard: { title: ['62 éliminations', '62 kills'], text: ['Touches brûlantes. Dernier score : 62 éliminations, partie de 23 h 30 à 0 h 10. Message : « ez les bébés ».', 'Red-hot keys. Last score: 62 kills, match from 23:30 to 00:10. Message: “ez babies”.'] },
        magnets: { title: ['Facture froissée', 'Crumpled invoice'], text: ['« Frigo connecté 3000, avec écran. Livraison demain matin. » La feuille est trempée de condensation.', '“Smart Fridge 3000, with screen. Delivery tomorrow morning.” The paper is soaked in condensation.'] },
      },
      statements: {
        plumeone: {
          claim: ['À 23 h 45… je priais. Seul. Pour l’âme d’une baguette. Rrrou.', 'At 23:45… I was praying. Alone. For the soul of a baguette. Coo.'],
          breaker: 'window',
          crack: ['Elle s’appelle Gina ! Elle est en PLASTIQUE ! JE SAIS qu’elle est en plastique ! On dînait à la fenêtre, le voisin d’en face jouait du VIOLON pour nous ! Rrrou !', 'Her name is Gina! She’s PLASTIC! I KNOW she’s plastic! We were having dinner on the sill, the neighbour was playing us the VIOLIN! Coo!'],
          clears: true,
          saw: ['De la fenêtre… j’ai entendu des petites roulettes. Dans le noir. Rrrou.', 'From the window… I heard tiny wheels. In the dark. Coo.'],
        },
        mamie: {
          claim: ['À 23 h 45, je tricotais, mon poussin. Comme toutes les mamies. J’ai même pas d’ordinateur.', 'At 23:45 I was knitting, sweetie. Like all grandmas. I don’t even own a computer.'],
          breaker: 'keyboard',
          crack: ['D’accord, je JOUAIS ! Soixante-deux kills ! J’ai fait pleurer un CM2 entier ! Quatre-vingt-dix-neuf joueurs peuvent témoigner, ils sont TOUS MORTS ! Dans le jeu !', 'Fine, I was GAMING! Sixty-two kills! I made an entire fifth grade cry! Ninety-nine players can vouch for me, they’re ALL DEAD! In the game!'],
          clears: true,
          saw: ['Le frigo a reçu une facture ce matin. Depuis, il fait bzzz en fixant le petit. J’ai l’ouïe fine, j’ai un casque à cent balles.', 'The fridge saw an invoice this morning. He’s been humming at the boy ever since. I hear everything, this headset cost a fortune.'],
        },
        fredo: {
          claim: ['À 23 h 45, j’étais fermé ! Éteint ! Contre mon mur ! Un frigo, ça bouge pas ! Haha. Ha. *clic*', 'At 23:45 I was closed! Lights off! Against my wall! Fridges don’t move! Haha. Ha. *click*'],
          breaker: 'phone',
          crack: ['OK J’AI BOUGÉ ! *clic clic clic* Un tout petit peu ! Sur trois mètres ! Il allait me REMPLACER ! Par un modèle avec ÉCRAN ! Mais j’ai rien poussé ! *CLIC*', 'OK I MOVED! *click click click* A tiny bit! Ten feet! He was going to REPLACE me! With a model that has a SCREEN! But I didn’t push anyone! *CLICK*'],
          clears: false,
          saw: ['Le pigeon parlait d’amour à la fenêtre ! C’était très beau ! Personne lui répondait, mais c’était très beau !', 'The pigeon was whispering sweet nothings at the window! So beautiful! Nobody answered him, but so beautiful!'],
        },
      },
    },
    {
      id: 'cereal_plumeone',
      culprit: 'plumeone',
      motive: 'plumeone_ducks',
      story: [
        'Kévin a posté une photo : lui, un étang, et du pain pour les canards. Don Plumeone l’a vue à 23 h 40. À 23 h 45, il piquait depuis le lustre.',
        'Kevin posted a photo: himself, a pond, and bread for the ducks. Don Featherone saw it at 23:40. At 23:45 he dived off the chandelier.',
      ],
      findings: {
        bowl: { title: ['Poussé d’en haut', 'Pushed from above'], text: ['Le coup est venu du haut du placard, une planche qui tient à peine 80 kg. Frédo en pèse 110. Elle est intacte.', 'The hit came from the top of the cupboard, a shelf that barely holds 170 lbs. Freddy weighs 240. It’s intact.'], pointsTo: ['plumeone', 'mamie'] },
        phone: { title: ['Photo de canards', 'Duck photo'], text: ['Dernière publication de Kévin : lui, un étang, douze canards bien nourris. « Vu à 23 h 40 » par un compte sans photo.', 'Kevin’s last post: him, a pond, twelve well-fed ducks. “Seen at 23:40” by an account with no picture.'] },
        milk: { title: ['Lait tiède', 'Lukewarm milk'], text: ['Le lait est à 28 °C. Frédo était débranché, et depuis longtemps. Dessus, un post-it : « appeler la hotline ».', 'The milk is at 82 °F. Freddy was unplugged, and had been for hours. There’s a sticky note: “call the helpline”.'] },
        window: { title: ['Pattes de lait', 'Milky footprints'], text: ['De petites empreintes de pattes, au lait, côté INTÉRIEUR. Elles sortent. À côté, un gressin mâchonné comme un cigare.', 'Small footprints in milk, on the INSIDE. Heading out. Beside them, a breadstick chewed like a cigar.'] },
        keyboard: { title: ['Cours de politesse', 'Politeness lessons'], text: ['Un cours en visio est resté ouvert : « Perdre avec dignité, leçon 1 ». De 23 h 15 à 0 h 15. Élève : Mamie Headshot.', 'A video lesson is still open: “Losing with Dignity, Lesson 1”. 23:15 to 00:15. Student: Granny Headshot.'] },
        magnets: { title: ['Aimants inutiles', 'Useless magnets'], text: ['Les aimants forment le mot « FROMACHE ». L’enquête n’avance pas, mais elle a faim.', 'The magnets spell “CHEEZ”. The investigation isn’t moving, but it’s hungry.'] },
      },
      statements: {
        plumeone: {
          claim: ['À 23 h 45… j’étais sur ma statue, place de la Mairie. Deux cents témoins. Tous des cousins.', 'At 23:45… I was on my statue, City Hall square. Two hundred witnesses. All cousins.'],
          breaker: 'window',
          crack: ['J’étais dans la cuisine… Rrrou. Il donnait du pain… aux CANARDS ! Aux CANARDS ! Ils ne savent même pas ROUCOULER ! Trois générations de Plumeone ont pleuré !', 'I was in the kitchen… Coo. He gave bread… to the DUCKS! The DUCKS! They can’t even COO! Three generations of Featherones wept!'],
          clears: false,
          saw: ['La vieille disait « bien joué, adversaire ». Avec des larmes. On aurait dit une prise d’otage.', 'The old lady was saying “well played, opponent”. In tears. It sounded like a hostage video.'],
        },
        mamie: {
          claim: ['À 23 h 45, je dormais depuis 19 h, mon poussin. Avec mon petit bonnet.', 'At 23:45 I’d been asleep since seven, sweetie. With my little nightcap.'],
          breaker: 'keyboard',
          crack: ['Je prends des cours de POLITESSE ! En ligne ! Le prof m’a vue à la caméra tout du long ! Je dois dire « bien joué » aux gens qui me BATTENT ! C’est HORRIBLE !', 'I’m taking POLITENESS lessons! Online! The teacher had me on camera the whole time! I have to say “well played” to people who BEAT me! It’s HORRIBLE!'],
          clears: true,
          saw: ['Y a un truc qui a volé au-dessus de ma tête. Ça sentait le pain et la vengeance.', 'Something flew over my head. It smelled of bread and revenge.'],
        },
        fredo: {
          claim: ['À 23 h 45, je marchais très bien ! Quatre degrés ! Un vrai pro ! Jamais en panne ! *clic*', 'At 23:45 I was running perfectly! Thirty-nine degrees! A real pro! Never broken! *click*'],
          breaker: 'milk',
          crack: ['Je m’étais DÉBRANCHÉ ! Pour faire un burn-out ! J’étais au téléphone avec la hotline, en ATTENTE, pendant trois heures ! Tout est enregistré ! La musique était JOLIE !', 'I UNPLUGGED myself! I was having a burnout! I was on hold with the helpline for three hours! It’s all recorded! The music was NICE!'],
          clears: true,
          saw: ['J’ai rien vu, j’étais dans le noir ! Mais j’ai entendu « rrrou »… puis « plouf » ! *clic* … Tiens, là c’est vrai, pourtant.', 'I saw nothing, my light was off! But I heard “coo”… then “splash”! *click* … Weird, that one’s actually true.'],
        },
      },
    },
    {
      id: 'cereal_mamie',
      culprit: 'mamie',
      motive: 'mamie_wifi',
      story: [
        'À 23 h 41, Kévin a coupé le Wi-Fi « pour que mamie profite de la vie ». Elle était en finale. Elle a gardé ses pantoufles et perdu son calme.',
        'At 23:41 Kevin cut the Wi-Fi “so granny could enjoy life”. She was in the finals. She kept her slippers and lost her temper.',
      ],
      findings: {
        bowl: { title: ['Surprise au fond du bol', 'Prize in the bowl'], text: ['Il y a un jouet au fond du bol. Ah non. C’est Kévin.', 'There’s a toy at the bottom of the bowl. Oh wait. That’s Kevin.'] },
        phone: { title: ['Des pas très lourds', 'Heavy footsteps'], text: ['Sur le replay, on entend des pas. Lourds. Don Plumeone pèse 300 grammes et ne marche jamais, « par principe ».', 'In the replay you hear footsteps. Heavy ones. Don Featherone weighs ten ounces and never walks, “on principle”.'], pointsTo: ['mamie', 'fredo'] },
        milk: { title: ['Mot de Kévin', 'Kevin’s note'], text: ['Un post-it sur la brique : « J’ai coupé le Wi-Fi, mamie ! Profite de la vie ! Bisous, Kév. »', 'A sticky note on the carton: “Turned off the Wi-Fi, granny! Enjoy real life! Love, Kev.”'] },
        window: { title: ['Tapis de yoga', 'Yoga mat'], text: ['Un mini tapis rose et un programme : « Yoga du pigeon, 23 h 30 à 0 h 30, avec le voisin. Élève : D. Plumeone. »', 'A tiny pink mat and a flyer: “Pigeon Yoga, 23:30 to 00:30, with the neighbour. Student: D. Featherone.”'] },
        keyboard: { title: ['Connexion perdue', 'Connection lost'], text: ['Dernière touche à 23 h 41, puis « CONNEXION PERDUE ». L’écran porte une trace de pantoufle.', 'Last keystroke at 23:41, then “CONNECTION LOST”. There’s a slipper print on the screen.'] },
        magnets: { title: ['Poème d’amour', 'Love poem'], text: ['« Ô micro-ondes, tu tournes, et moi je fonds. » Le frigo l’écrivait encore à 23 h 45, le dernier aimant est tiède.', '“O microwave, you spin, and I defrost.” The fridge was still writing it at 23:45, the last magnet is warm.'] },
      },
      statements: {
        plumeone: {
          claim: ['À 23 h 45… j’étais en réunion de famille. Une affaire de graines. Très violente.', 'At 23:45… I was at a family meeting. Seed business. Very violent.'],
          breaker: 'window',
          crack: ['Je faisais du YOGA ! La posture du… du PIGEON ! Je n’y arrive PAS ! Le voisin me tenait la patte ! Si la famille l’apprend, je suis FINI ! Rrrou !', 'I was doing YOGA! The… the PIGEON pose! I can’t DO IT! The neighbour was holding my leg! If the family finds out, I’m DONE! Coo!'],
          clears: true,
          saw: ['J’ai vu la vieille retirer son casque. Lentement. Dans mon métier… on sait ce que ça veut dire.', 'I saw the old lady take off her headset. Slowly. In my line of work… we know what that means.'],
        },
        mamie: {
          claim: ['À 23 h 45, j’étais en ligne, en pleine finale. Demande à mon équipe. Je n’ai pas lâché le clavier.', 'At 23:45 I was online, mid-finals. Ask my team. I never left the keyboard.'],
          breaker: 'keyboard',
          crack: ['IL A COUPÉ LE WI-FI ! À UN KILL DE LA VICTOIRE ! Pour que je « profite de la vie » ! MA VIE C’EST LE CLASSÉ, DYLAN ! Euh. Kévin.', 'HE CUT THE WI-FI! ONE KILL FROM WINNING! So I could “enjoy real life”! RANKED IS MY LIFE, DYLAN! I mean. Kevin.'],
          clears: false,
          saw: ['Le frigo gribouillait des trucs avec ses aimants en rougissant. Un frigo qui rougit, ça fait de la buée.', 'The fridge was fiddling with his magnets and blushing. When a fridge blushes, it fogs up.'],
        },
        fredo: {
          claim: ['À 23 h 45, je faisais rien du tout ! J’écrivais à personne ! Surtout pas au micro-ondes ! *clic*', 'At 23:45 I was doing nothing at all! Not writing to anyone! Especially not the microwave! *click*'],
          breaker: 'magnets',
          crack: ['Je lui écrivais un POÈME ! Au micro-ondes ! Elle a répondu « BIP » à 23 h 45 ! C’est le plus beau jour de ma VIE ! Elle peut confirmer ! Elle dit BIP !', 'I was writing her a POEM! The microwave! She answered “BEEP” at 23:45! Best day of my LIFE! She can confirm! She says BEEP!'],
          clears: true,
          saw: ['J’ai entendu des pantoufles ! Rapides ! Tactiques ! *pas de clic* Tiens, ma lumière s’allume pas !', 'I heard slippers! Fast ones! Tactical ones! *no click* Hey, my light’s not coming on!'],
        },
      },
    },
  ],
};

import type { CaseFile } from './types.js';

export const moon: CaseFile = {
  id: 'moon',
  free: false,
  title: ['Qui a croqué la Lune ?', 'Who Bit the Moon?'],
  hook: ['Il en manque un bout. Il y a des traces de dents.', 'There’s a chunk missing. There are teeth marks.'],
  place: ['La Lune, côté terrasse', 'The Moon, patio side'],
  time: '03:12',
  victim: {
    name: ['La Lune', 'The Moon'],
    state: ['Croquée. Elle dit que ça va. Ça ne va pas.', 'Bitten. Says she’s fine. She is not fine.'],
  },
  flash: [
    ['Info spatiale : la Lune passe de pleine à « presque pleine » en une seule bouchée.', 'Space news: the Moon goes from full to “mostly full” in a single bite.'],
    ['Les marées sont perdues. Les loups-garous ne le sont qu’aux trois quarts.', 'The tides are confused. Werewolves are only three-quarters werewolf.'],
    ['Trois individus rôdaient en orbite : le Soleil, un touriste alien et un hamster en uniforme.', 'Three individuals were lurking in orbit: the Sun, an alien tourist and a hamster in uniform.'],
  ],
  hotspots: [
    { id: 'bite', name: ['La trace de morsure', 'The bite mark'] },
    { id: 'crumbs', name: ['Les miettes', 'The crumbs'] },
    { id: 'flag', name: ['Le drapeau', 'The flag'] },
    { id: 'telescope', name: ['Le télescope de surveillance', 'The security telescope'] },
    { id: 'reviews', name: ['Le cahier des avis', 'The review book'] },
    { id: 'rover', name: ['La voiturette lunaire', 'The moon buggy'] },
  ],
  suspects: [
    {
      id: 'solange',
      name: ['Solange Soleil', 'Sunny Diva'],
      role: ['Le Soleil. Star. Littéralement.', 'The Sun. A star. Literally.'],
      bio: ['4,6 milliards d’années, en avoue 29. Tout tourne autour d’elle.', '4.6 billion years old, admits to 29. Everything revolves around her.'],
      persona:
        'Solange Soleil (Sunny Diva in English) is the Sun, a vain ageing showbiz diva. "Darling", dramatic pauses, name-drops planets as if they were ex-husbands or backing dancers, demands better lighting even though she is the lighting. Everything revolves around her and she says so. Bitterly jealous of how many poems the Moon gets. When she loses her temper she literally flares up.',
      voice: { pitch: 1.2, rate: 0.95, gender: 'f' },
      motives: [
        { id: 'solange_eclipse', text: ['La Lune lui a volé la vedette pendant une éclipse', 'The Moon upstaged her during an eclipse'] },
        { id: 'solange_poems', text: ['La Lune reçoit plus de poèmes qu’elle', 'The Moon gets more poems than she does'] },
        { id: 'solange_thanks', text: ['La Lune n’a jamais dit merci pour la lumière', 'The Moon never said thanks for the light'] },
      ],
      lines: {
        deny: [
          ['Chéri. Je suis à cent cinquante millions de kilomètres. Et je ne grignote pas.', 'Darling. I am ninety-three million miles away. And I do not snack.'],
          ['Moi, mordre la Lune ? Elle n’est même pas à la carte.', 'Me, bite the Moon? She’s not even on the menu.'],
          ['Une star ne croque pas ses figurantes, trésor. Elle les éclipse.', 'A star does not bite the extras, darling. She outshines them.'],
        ],
        victim: [
          ['La Lune ? Elle REFLÈTE ma lumière. C’est une photocopie, chéri.', 'The Moon? She REFLECTS my light. She’s a photocopy, darling.'],
          ['On lui écrit des poèmes. À moi, on met de la CRÈME. Tu vois l’injustice ?', 'She gets poems. I get SUNSCREEN. Do you see the injustice?'],
        ],
        others: {
          zblorg: ['La petite chose gluante ? Il m’a mis trois étoiles sur cinq. TROIS. J’EN SUIS UNE.', 'The sticky little thing? He gave me three stars out of five. THREE. I AM ONE.'],
          bajoues: ['Le hamster ? Il m’a saluée la bouche pleine. Ou alors c’est son visage, je n’ose pas demander.', 'The hamster? He saluted me with his mouth full. Or it’s his face, I dare not ask.'],
        },
        insult: ['Attention, chéri. J’ai grillé des planètes pour moins que ça. Demande à Mercure.', 'Careful, darling. I’ve roasted planets for less. Ask Mercury.'],
        random: [
          ['Baisse cette lampe. C’est moi ou elle.', 'Turn off that lamp. It’s me or her.'],
          ['J’ai huit planètes qui me tournent autour et pas une qui rappelle.', 'I have eight planets circling me and not one of them calls back.'],
          ['Je ne réponds qu’aux questions qui commencent par « Ô ».', 'I only answer questions that begin with “O”.'],
          ['Saturne m’a demandée en mariage. Plusieurs fois. Il a déjà les anneaux, ça gâche tout.', 'Saturn proposed. Several times. He already owns the rings, it ruins the moment.'],
        ],
        smug: [
          ['Tu brilles peu, mon chéri. Très peu.', 'You’re not very bright, darling. And I would know.'],
          ['Quel four. Et je m’y connais en fours.', 'What a flop. You’re burnt, darling.'],
        ],
        scream: ['ÉRUPTION ! JE FAIS UNE ÉRUPTION !', 'I’M FLARING! I AM HAVING A FLARE!'],
        rant: ['OUI ! Je l’ai CROQUÉE ! Une éclipse, chéri ! DEVANT MOI ! À MIDI ! Des gens ont applaudi en portant des LUNETTES RIDICULES ! Elle avait le goût du PLÂTRE et de la VICTOIRE !', 'YES! I BIT her! An eclipse, darling! IN FRONT OF ME! AT NOON! People applauded wearing RIDICULOUS GLASSES! She tasted like PLASTER and VICTORY!'],
        innocent: ['Tu accuses le SOLEIL ? Très bien. Demain, je ne me lève pas.', 'You accuse the SUN? Very well. Tomorrow I’m not getting up.'],
        escape: ['Je me couche, chéri. À l’ouest. Comme d’habitude. Et toi, tu ne m’attraperas jamais.', 'I’m setting, darling. In the west. As usual. And you’ll never catch me.'],
      },
    },
    {
      id: 'zblorg',
      name: ['Zblorg', 'Zblorg'],
      role: ['Touriste alien. Note tout sur 5.', 'Alien tourist. Rates everything out of 5.'],
      bio: ['Neuf yeux, zéro dent, un guide de voyage périmé.', 'Nine eyes, zero teeth, one outdated travel guide.'],
      persona:
        'Zblorg is a slimy alien tourist with a bucket hat, a camera and several eyes. Speaks of himself in the third person, slightly broken grammar, misuses human idioms confidently, and leaves a star rating out of 5 on everything, including the detective\'s questions, the chair and his own arrest. Extremely polite and enthusiastic. Compares everything to his mother, who has nine mouths. Has misunderstood what a gift shop is.',
      voice: { pitch: 1.9, rate: 1.12, gender: 'm' },
      motives: [
        { id: 'zblorg_sample', text: ['Il croyait que c’était un échantillon gratuit', 'He thought it was a free sample'] },
        { id: 'zblorg_parking', text: ['La Lune lui a fait payer le parking', 'The Moon charged him for parking'] },
        { id: 'zblorg_mum', text: ['Il voulait un souvenir pour sa mère (elle a neuf bouches)', 'He wanted a souvenir for his mom (she has nine mouths)'] },
      ],
      lines: {
        deny: [
          ['Zblorg innocent ! Zblorg blanc comme une neige qui a rien fait ! Accusation : 1 sur 5.', 'Zblorg innocent! Zblorg pure like snow that did nothing! Accusation: 1 out of 5.'],
          ['Zblorg jamais croquer planète ! Zblorg croquer satellite ? Non plus ! Question suivante, 4 sur 5.', 'Zblorg never bite planet! Zblorg bite moon? Also no! Next question, 4 out of 5.'],
          ['Chez Zblorg, quand on est coupable, on devient bleu. Zblorg est… c’est l’éclairage.', 'On Zblorg’s planet, guilty people turn blue. Zblorg is… it’s the lighting.'],
        ],
        victim: [
          ['La Lune ! Très belle caillou ! Accueil froid. Pas de toilettes. 3 sur 5.', 'The Moon! Very pretty rock! Cold welcome. No toilets. 3 out of 5.'],
          ['Zblorg a demandé la Lune. Les humains disent « demander la Lune » ! Personne a dit que elle dit non !', 'Zblorg asked for the Moon. Humans say “ask for the moon”! Nobody said she can say no!'],
        ],
        others: {
          solange: ['La dame Soleil ! Très chaleureuse ! Trop ! Zblorg a perdu un œil. Il en reste huit, ça va. 3 sur 5.', 'The Sun lady! Very warm! Too warm! Zblorg lost one eye. Eight left, is fine. 3 out of 5.'],
          bajoues: ['Le petit soldat rond ! Il a des sacs dans la figure ! Zblorg veut les mêmes ! 5 sur 5 !', 'The small round soldier! He has bags in his face! Zblorg wants same! 5 out of 5!'],
        },
        insult: ['Oh ! Insulte locale ! Authentique ! Zblorg prend photo ! 5 sur 5 !', 'Oh! Local insult! Authentic! Zblorg takes picture! 5 out of 5!'],
        random: [
          ['La chaise de interrogatoire : confortable, mais un peu accusatrice. 3 sur 5.', 'Interrogation chair: comfortable, but a little judgemental. 3 out of 5.'],
          ['Comme disent les humains : « il pleut des chats sur le feu ». Très sage.', 'As humans say: “it is raining cats in the bush”. Very wise.'],
          ['Zblorg doit appeler sa mère. Elle a neuf bouches. L’appel dure longtemps.', 'Zblorg must call his mother. She has nine mouths. The call takes a while.'],
          ['C’est ici la boutique de souvenirs ? Non ? Alors pourquoi il y a des menottes ? Zblorg en veut deux.', 'Is this the gift shop? No? Then why is there handcuffs? Zblorg wants two.'],
        ],
        smug: [
          ['Détective perdu ! Zblorg prête son guide ! Page 12 : « Avoir tort ». 2 sur 5.', 'Detective is lost! Zblorg lends his guidebook! Page 12: “Being wrong”. 2 out of 5.'],
          ['Oh non, mauvaise preuve. Mais belle énergie ! 3 sur 5, reviendra.', 'Oh no, wrong evidence. But great energy! 3 out of 5, would return.'],
        ],
        scream: ['ALERTE GLUANTE ! ZÉRO SUR CINQ ! ZÉRO !', 'SLIME ALERT! ZERO OUT OF FIVE! ZERO!'],
        rant: ['Zblorg a CROQUÉ ! Il y avait écrit SERVEZ-VOUS ! Zblorg est POLI ! Chez Zblorg, refuser échantillon, c’est la GUERRE ! Goût : craie ! Regrets : AUCUN ! Prison : 4 sur 5 !', 'Zblorg BIT IT! It said HELP YOURSELF! Zblorg is POLITE! Where Zblorg is from, refusing free sample means WAR! Taste: chalk! Regrets: NONE! Prison: 4 out of 5!'],
        innocent: ['Zblorg accusé à tort ! Expérience humaine complète ! 5 sur 5 ! Il achète la carte postale !', 'Zblorg falsely accused! The full human experience! 5 out of 5! He buys the postcard!'],
        escape: ['Zblorg repart ! Merci planète ! Police locale : très gentille, très nulle ! 5 sur 5 !', 'Zblorg goes home! Thank you planet! Local police: very kind, very bad! 5 out of 5!'],
      },
    },
    {
      id: 'bajoues',
      name: ['Commandant Bajoues', 'Commander Cheeks'],
      role: ['Hamster militaire. N’a RIEN dans les joues.', 'Military hamster. NOTHING in his cheeks.'],
      bio: ['Héros de guerre, selon lui. Joues suspectes, selon tout le monde.', 'War hero, says he. Suspicious cheeks, says everyone.'],
      persona:
        'Commandant Bajoues (Commander Cheeks in English) is a tiny hamster in an oversized military uniform with visibly bulging cheeks. Speaks in clipped military reports, mumbles because his mouth is full, and spontaneously denies having anything in his cheeks when nobody asked. Turns food into military vocabulary (supplies, strategic reserves). Fierce, tiny, paranoid, very proud. Salutes. Runs on a wheel to think.',
      voice: { pitch: 1.62, rate: 1.18, gender: 'm' },
      motives: [
        { id: 'bajoues_winter', text: ['Il fait des réserves pour l’hiver. L’hiver 2071.', 'He’s stocking up for winter. Winter 2071.'] },
        { id: 'bajoues_dare', text: ['Quelqu’un lui a dit « t’es pas cap »', 'Somebody said “bet you won’t”'] },
        { id: 'bajoues_diet', text: ['Il était au régime depuis onze minutes', 'He’d been on a diet for eleven minutes'] },
      ],
      lines: {
        deny: [
          ['Négatif ! Le Commandant n’a rien croqué ! Et il n’a rien dans les joues ! Vous n’avez rien demandé ? PARFAIT !', 'Negative! The Commander bit nothing! And there is nothing in his cheeks! You didn’t ask? GOOD!'],
          ['Mmmpf. Accusation rejetée. Mmmpf. C’est ma voix. Ma voix normale.', 'Mmmpf. Accusation denied. Mmmpf. That’s my voice. My normal voice.'],
          ['Un soldat ne grignote pas ! Il RAVITAILLE !', 'A soldier does not snack! He RESUPPLIES!'],
        ],
        victim: [
          ['La Lune ! Position stratégique ! Croûte épaisse ! Cœur fondant ! … D’après les rapports !', 'The Moon! Strategic position! Thick crust! Gooey centre! … According to reports!'],
          ['Je veillais sur elle chaque nuit ! De près ! De très près ! Elle sentait bon ! REPOS !', 'I watched over her every night! Closely! Very closely! She smelled great! AT EASE!'],
        ],
        others: {
          solange: ['La grosse lampe ! Trop chaude ! Elle a fait fondre mes réserves de fromage en 2019 ! Je n’oublie RIEN !', 'The big lamp! Too hot! She melted my cheese reserves in 2019! I forget NOTHING!'],
          zblorg: ['L’alien ! Neuf yeux, aucune joue ! Comment stocke-t-il ?! SUSPECT !', 'The alien! Nine eyes, zero cheeks! Where does he keep things?! SUSPICIOUS!'],
        },
        insult: ['Petit ?! PETIT ?! Je fais neuf centimètres de DISCIPLINE !', 'Small?! SMALL?! I am three and a half inches of DISCIPLINE!'],
        random: [
          ['Le Commandant doit réfléchir ! *court dans sa roue* … Réflexion terminée ! Aucun résultat !', 'The Commander must think! *runs on his wheel* … Thinking complete! No results!'],
          ['Ceci n’est pas une bosse ! C’est une médaille ! Rangée à l’intérieur !', 'That is not a bulge! That is a medal! Stored internally!'],
          ['Information classée ! Comme les noisettes ! Oubliez les noisettes !', 'Classified! Like the hazelnuts! Forget the hazelnuts!'],
          ['J’ai fait la guerre, moi ! Contre un aspirateur ! J’ai perdu des hommes !', 'I have been to war! Against a vacuum cleaner! I lost good men!'],
        ],
        smug: [
          ['Tir raté ! Cible intacte ! Joues intactes ! Joues VIDES !', 'Shot missed! Target intact! Cheeks intact! Cheeks EMPTY!'],
          ['Échec tactique ! Vous nettoierez ma roue, recrue !', 'Tactical failure! You will clean my wheel, recruit!'],
        ],
        scream: ['JOUES COMPROMISES ! JE RÉPÈTE : JOUES COMPROMISES !', 'CHEEKS COMPROMISED! I REPEAT: CHEEKS COMPROMISED!'],
        rant: ['*recrache quatre kilos de Lune* C’ÉTAIT POUR L’HIVER 2071 ! IL SERA RUDE ! Vous me remercierez tous ! Il y en avait pour TOUT LE MONDE ! Enfin… il y en avait pour MOI !', '*spits out nine pounds of Moon* IT WAS FOR WINTER 2071! IT WILL BE HARSH! You will all thank me! There was enough for EVERYONE! Well… there was enough for ME!'],
        innocent: ['ERREUR JUDICIAIRE ! Le Commandant exige des excuses ! Et une cacahuète ! Pour… l’enquête !', 'MISCARRIAGE OF JUSTICE! The Commander demands an apology! And a peanut! For… the investigation!'],
        escape: ['Repli stratégique ! Mmmpf ! Adieu, recrue ! Je n’emporte RIEN ! Surtout pas dans les JOUES !', 'Strategic retreat! Mmmpf! Farewell, recruit! I’m taking NOTHING! Especially not in my CHEEKS!'],
      },
    },
  ],
  truths: [
    {
      id: 'moon_solange',
      culprit: 'solange',
      motive: 'solange_eclipse',
      story: [
        'La dernière éclipse a fait plus de vues que tous les couchers de soleil de l’année. Solange a rendu visite à la Lune, en pleine nuit, la bouche ouverte.',
        'The last eclipse got more views than every sunset of the year combined. Sunny paid the Moon a visit, in the middle of the night, mouth open.',
      ],
      findings: {
        bite: { title: ['Bouchée de 400 km', 'A 250-mile bite'], text: ['La morsure fait 400 km de large. Même avec toute son ambition, un hamster n’ouvre pas la bouche à ce point.', 'The bite is 250 miles wide. However ambitious, no hamster opens his mouth that far.'], pointsTo: ['solange', 'zblorg'] },
        crumbs: { title: ['14 kg de cacahuètes', '30 lbs of peanuts'], text: ['Ce ne sont pas des miettes de Lune, mais des coques de cacahuète. 14 kg. Le garde-manger a été vidé à 3 h 12.', 'These aren’t moon crumbs, they’re peanut shells. Thirty pounds of them. The pantry was emptied at 03:12.'] },
        flag: { title: ['Drapeau plein de bon sens', 'Sensible flag'], text: ['Le drapeau dit : « Merci de ne pas nourrir la Lune. » Rien sur le fait de s’en nourrir.', 'The flag says: “Please do not feed the Moon.” Nothing about feeding on it.'] },
        telescope: { title: ['Image toute blanche', 'Blown-out footage'], text: ['Image de 3 h 12 : complètement blanche. Quelqu’un d’extrêmement lumineux est passé juste devant l’objectif.', 'Footage from 03:12: completely white. Someone extremely bright walked right past the lens.'] },
        reviews: { title: ['Avis très personnel', 'A very personal review'], text: ['« Trop de Lune. Beaucoup trop de spectateurs pour elle. Zéro étoile, et je m’y connais. » C’est signé « Une fan ».', '“Too much Moon. Far too big an audience for her. Zero stars, and I know stars.” Signed “A fan”.'] },
        rover: { title: ['Voiturette emboutie', 'Wrecked buggy'], text: ['Cabossée, pleine de slime, autoradio à fond. PV pour « dérapages excessifs », face cachée de la Lune, 3 h 12.', 'Dented, slimy, radio blasting. A ticket for “excessive drifting”, far side of the Moon, 03:12.'] },
      },
      statements: {
        solange: {
          claim: ['À 3 h 12, je dormais, chéri. La nuit, le Soleil est COUCHÉ. C’est le principe.', 'At 03:12 I was asleep, darling. At night the Sun is DOWN. That is the whole concept.'],
          breaker: 'telescope',
          crack: ['Bon ! J’y suis allée ! Pour PARLER ! Une ÉCLIPSE, chéri ! Elle s’est mise DEVANT MOI, à midi, et les gens ont APPLAUDI !', 'Fine! I went! To TALK! An ECLIPSE, darling! She stood IN FRONT OF ME, at noon, and people CLAPPED!'],
          clears: false,
          saw: ['Le hamster avait l’air très occupé au garde-manger. On entendait craquer jusqu’à Vénus.', 'The hamster was very busy in the pantry. You could hear the crunching from Venus.'],
        },
        zblorg: {
          claim: ['À 3 h 12, Zblorg était dans son vaisseau. Moteur éteint. Très sage. Pas vroum.', 'At 03:12 Zblorg was in his ship. Engine off. Very good boy. No vroom.'],
          breaker: 'rover',
          crack: ['Zblorg a fait VROUM ! Dérapages sur la face cachée ! Un policier de l’espace lui a donné un PV à 3 h 12 ! Zblorg l’a ENCADRÉ ! 5 sur 5 !', 'Zblorg went VROOM! Donuts on the far side! Space policeman gave him a ticket at 03:12! Zblorg FRAMED IT! 5 out of 5!'],
          clears: true,
          saw: ['Zblorg a vu le jour se lever à 3 h du matin. Très court, le jour. Et il disait des gros mots.', 'Zblorg saw daylight at three in the morning. Very short daylight. And it was swearing.'],
        },
        bajoues: {
          claim: ['À 3 h 12, le Commandant montait la garde ! Immobile ! SANS MANGER ! Sans rien manger du tout !', 'At 03:12 the Commander stood guard! Motionless! NOT EATING! Eating absolutely nothing!'],
          breaker: 'crumbs',
          crack: ['LES CACAHUÈTES, C’ÉTAIT MOI ! QUATORZE KILOS ! La caméra du garde-manger a tout filmé, de 2 h 50 à 4 h ! J’en ai ENCORE !', 'THE PEANUTS WERE ME! THIRTY POUNDS! The pantry camera filmed all of it, from 02:50 to 04:00! I STILL HAVE SOME!'],
          clears: true,
          saw: ['Forte chaleur au poste de garde ! À 3 h du matin ! Mon casque a FONDU ! Rapport transmis !', 'Extreme heat at the guard post! At three in the morning! My helmet MELTED! Report filed!'],
        },
      },
    },
    {
      id: 'moon_zblorg',
      culprit: 'zblorg',
      motive: 'zblorg_sample',
      story: [
        'Le vent solaire avait collé un autocollant du snack sur le drapeau : « SERVEZ-VOUS ». Zblorg s’est servi. Il a trouvé la portion généreuse.',
        'Solar wind had stuck a snack bar sticker on the flag: “HELP YOURSELF”. Zblorg helped himself. He found the portion generous.',
      ],
      findings: {
        bite: { title: ['La Lune chatouille', 'Ticklish Moon'], text: ['La Lune dit que « ça a d’abord chatouillé ». Elle refuse d’en dire plus sans son psy.', 'The Moon says “it tickled at first”. She won’t say more without her therapist.'] },
        crumbs: { title: ['Miettes froides et baveuses', 'Cold, slobbery crumbs'], text: ['Des miettes froides, pleines de bave. Rien n’a fondu : si le Soleil était passé par là, ce serait une raclette.', 'Cold crumbs, covered in slobber. Nothing melted: if the Sun had been here, this would be fondue.'], pointsTo: ['zblorg', 'bajoues'] },
        flag: { title: ['Autocollant mal placé', 'Misplaced sticker'], text: ['Quelqu’un ou quelque chose a collé « SERVEZ-VOUS » sur le drapeau. Ça vient du snack d’à côté.', 'Something stuck a “HELP YOURSELF” sticker on the flag. It’s from the snack bar next door.'] },
        telescope: { title: ['Soleil chez le coiffeur', 'Sun at the salon'], text: ['3 h 12 : le Soleil est sous un casque chauffant chez « Nébuleuse Coiffure ». Elle lit un magazine. Elle est en couverture.', '03:12: the Sun is under a dryer at “Nebula Hair”. She’s reading a magazine. She’s on the cover.'] },
        reviews: { title: ['Avis de 3 h 13', 'The 03:13 review'], text: ['« Goût : craie. Texture : planète. Portion généreuse. 3 sur 5. » Signé « Anonyme (9 yeux) ».', '“Taste: chalk. Texture: planet. Generous portion. 3 out of 5.” Signed “Anonymous (9 eyes)”.'] },
        rover: { title: ['Ticket du drive', 'Drive-through receipt'], text: ['La voiturette est coincée au drive du snack orbital. « 9 menus Hamster, 3 h 12, à consommer sur place. »', 'The buggy is wedged in the orbital snack bar drive-through. “9 Hamster Meals, 03:12, eat in.”'] },
      },
      statements: {
        solange: {
          claim: ['À 3 h 12, j’éclairais l’Australie, chéri. Comme prévu au planning. Je suis une PROFESSIONNELLE.', 'At 03:12 I was lighting up Australia, darling. As scheduled. I am a PROFESSIONAL.'],
          breaker: 'telescope',
          crack: ['J’étais chez le COIFFEUR ! L’Australie est restée dans le noir quarante minutes ! Ils ont cru que c’était la FIN ! Mais regarde ces MÈCHES !', 'I was at the HAIRDRESSER! Australia sat in the dark for forty minutes! They thought it was THE END! But look at these HIGHLIGHTS!'],
          clears: true,
          saw: ['La chose gluante tournait autour de la Lune avec une serviette autour du cou. Et un petit bavoir.', 'The sticky thing was circling the Moon with a napkin round his neck. An actual bib.'],
        },
        zblorg: {
          claim: ['À 3 h 12, Zblorg déjà parti ! Très loin ! Autre galaxie ! Bisous à tous !', 'At 03:12 Zblorg already gone! Very far! Other galaxy! Kisses to all!'],
          breaker: 'reviews',
          crack: ['Zblorg a écrit l’avis ! D’accord ! Mais il y avait marqué SERVEZ-VOUS ! C’était un échantillon GRATUIT ! C’est la LOI du buffet !', 'Zblorg wrote the review! OK! But the sign said HELP YOURSELF! It was FREE sample! It is the LAW of the buffet!'],
          clears: false,
          saw: ['Zblorg a vu le petit soldat rond au drive. Il commandait pour neuf. Il était un.', 'Zblorg saw small round soldier at the drive-through. He ordered for nine. He was one.'],
        },
        bajoues: {
          claim: ['À 3 h 12, le Commandant était au lit ! Au RÉGIME ! Une demi-graine et au dodo !', 'At 03:12 the Commander was in bed! On a DIET! Half a seed and lights out!'],
          breaker: 'rover',
          crack: ['NEUF MENUS ! J’étais au DRIVE ! La voiturette ne passait plus à cause de mes JOUES ! La caissière m’a vu pleurer de 3 h à 4 h !', 'NINE MEALS! I was at the DRIVE-THROUGH! The buggy got stuck because of my CHEEKS! The cashier watched me cry from 03:00 to 04:00!'],
          clears: true,
          saw: ['Le Soleil n’était pas à son poste ! Absence injustifiée ! Il faisait nuit en Australie ! J’ai des ESPIONS là-bas !', 'The Sun was not at her post! Unexcused absence! It was dark in Australia! I have SPIES there!'],
        },
      },
    },
    {
      id: 'moon_bajoues',
      culprit: 'bajoues',
      motive: 'bajoues_winter',
      story: [
        'Le Commandant prépare l’hiver 2071, qu’il annonce « rude ». La Lune entrait pile dans ses joues. Il a fallu pousser un peu.',
        'The Commander is preparing for winter 2071, which he calls “harsh”. The chunk of Moon fit exactly in his cheeks. It took some pushing.',
      ],
      findings: {
        bite: { title: ['Deux dents bien nettes', 'Two very clean teeth'], text: ['Deux grandes incisives, bien nettes. Zblorg a neuf yeux, mais zéro dent. Il aspire ses repas.', 'Two big, clean front teeth. Zblorg has nine eyes but zero teeth. He slurps his meals.'], pointsTo: ['solange', 'bajoues'] },
        crumbs: { title: ['Piste qui s’arrête net', 'Trail that just stops'], text: ['La piste de miettes s’arrête d’un coup. Comme si quelqu’un avait tout rangé quelque part. Très vite.', 'The crumb trail stops dead. As if somebody had stashed everything somewhere. Very quickly.'] },
        flag: { title: ['312 selfies', '312 selfies'], text: ['Trace de perche au sol. 312 selfies de Zblorg avec le drapeau, de 2 h 50 à 3 h 40. Il ferme un œil sur chacun. Jamais le même.', 'Selfie stick marks on the ground. 312 selfies of Zblorg with the flag, 02:50 to 03:40. One eye is closed in each. Never the same one.'] },
        telescope: { title: ['Soleil en boîte', 'Sun at the club'], text: ['3 h 12 : le Soleil danse au « Trou Noir », la boîte du coin. Elle se dispute avec la boule à facettes.', '03:12: the Sun is dancing at the “Black Hole”, the local nightclub. She’s arguing with the disco ball.'] },
        reviews: { title: ['Avis banal', 'Boring review'], text: ['« Vue sympa, manque d’air. 2 sur 5. » C’est vrai, mais ça n’aide pas.', '“Nice view, needs more air. 2 out of 5.” True, but unhelpful.'] },
        rover: { title: ['Compteur à zéro', 'Zero miles'], text: ['Compteur : 0 km. Le siège est encore sous plastique. Cette voiturette n’a pas bougé de la nuit.', 'Odometer: zero. The seat is still wrapped in plastic. This buggy hasn’t moved all night.'] },
      },
      statements: {
        solange: {
          claim: ['À 3 h 12, j’étais couchée depuis 18 h 02, chéri. À mon âge… à VINGT-NEUF ans, on dort.', 'At 03:12 I had been in bed since 18:02, darling. At my age… at TWENTY-NINE, one sleeps.'],
          breaker: 'telescope',
          crack: ['J’étais en BOÎTE ! Au Trou Noir ! Et la boule à facettes a dit que JE refléterais SA lumière ! On s’est battues jusqu’à 5 h ! Trois cents témoins !', 'I was at the CLUB! At the Black Hole! And the disco ball said I was reflecting HER light! We fought until five! Three hundred witnesses!'],
          clears: true,
          saw: ['Le petit militaire marchait bizarrement. Penché en avant. Comme quelqu’un qui a une planète dans la bouche.', 'The little soldier was walking oddly. Leaning forward. Like someone with a planet in his mouth.'],
        },
        zblorg: {
          claim: ['À 3 h 12, Zblorg dormait au camping. Neuf yeux fermés. Il a rien vu, rien photographié.', 'At 03:12 Zblorg was asleep at campsite. Nine eyes closed. Saw nothing, photographed nothing.'],
          breaker: 'flag',
          crack: ['Zblorg a fait 312 SELFIES ! C’est trop ! Zblorg a un PROBLÈME ! Tout est horodaté ! Sa mère les a tous likés, avec neuf bouches !', 'Zblorg took 312 SELFIES! Is too many! Zblorg has a PROBLEM! All time-stamped! His mother liked every one, with nine mouths!'],
          clears: true,
          saw: ['Sur selfie numéro 208, derrière Zblorg, il y a petite silhouette qui MÂCHE.', 'In selfie number 208, behind Zblorg, there is small silhouette CHEWING.'],
        },
        bajoues: {
          claim: ['À 3 h 12, le Commandant patrouillait ! En voiturette ! Face cachée ! Quarante kilomètres !', 'At 03:12 the Commander was on patrol! In the buggy! Far side! Twenty-five miles!'],
          breaker: 'rover',
          crack: ['Pas de patrouille ! J’étais ICI ! C’est pour L’HIVER ! L’hiver 2071 SERA RUDE ! Ce que j’ai dans les joues ? RIEN ! C’est… UNE RÉSERVE STRATÉGIQUE !', 'No patrol! I was HERE! It’s for WINTER! Winter 2071 WILL BE HARSH! What’s in my cheeks? NOTHING! It’s… A STRATEGIC RESERVE!'],
          clears: false,
          saw: ['Le Soleil était sorti ! De NUIT ! En PAILLETTES ! Tenue non réglementaire !', 'The Sun was out! At NIGHT! In SEQUINS! Non-regulation outfit!'],
        },
      },
    },
  ],
};

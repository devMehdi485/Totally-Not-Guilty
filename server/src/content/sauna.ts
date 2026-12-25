import type { CaseFile } from './types.js';

export const sauna: CaseFile = {
  id: 'sauna',
  free: false,
  title: ['Flaque au sauna', 'Sauna Meltdown'],
  hook: ['Un bonhomme de neige est allé au sauna. Il voulait juste transpirer un peu.', 'A snowman went to the sauna. He just wanted to sweat a little.'],
  place: ['Spa « Au Pore Dilaté »', 'The Happy Pore Spa'],
  time: '15:30',
  victim: {
    name: ['Bernard Flocon', 'Bernard Flake'],
    state: ['Liquide. Il est dans un seau. Il demande de ses nouvelles.', 'Liquid. Lives in a bucket now. Keeps asking how he’s doing.'],
  },
  flash: [
    ['Alerte bien-être : un bonhomme de neige retrouvé très, très détendu.', 'Wellness alert: snowman found extremely, extremely relaxed.'],
    ['« Il ne restait qu’un chapeau et beaucoup d’eau », raconte la femme de ménage, qui a glissé dessus.', '“Just a hat and a lot of water,” says the cleaner, who slipped on him.'],
    ['Trois clients étaient sur place : un sèche-cheveux, une yéti, et le nez de la victime.', 'Three guests were on site: a hairdryer, a yeti, and the victim’s own nose.'],
  ],
  hotspots: [
    { id: 'bucket', name: ['Le seau (c’est Bernard)', 'The bucket (that’s Bernard)'] },
    { id: 'thermostat', name: ['Le thermostat', 'The thermostat'] },
    { id: 'towels', name: ['La pile de serviettes', 'The towel pile'] },
    { id: 'locker', name: ['Le casier n° 7', 'Locker no. 7'] },
    { id: 'register', name: ['Le registre du spa', 'The spa register'] },
    { id: 'hat', name: ['Le chapeau', 'The hat'] },
  ],
  suspects: [
    {
      id: 'turbo',
      name: ['Coach Turbo', 'Coach Turbo'],
      role: ['Sèche-cheveux. Coach de vie. 2 000 watts.', 'Hairdryer. Life coach. 2,000 watts.'],
      bio: ['Il CRIE. Il souffle le chaud et le chaud.', 'He SHOUTS. He blows hot and hot.'],
      persona:
        'Coach Turbo is a hairdryer who is a motivational fitness coach. SHOUTS key words in capitals, turns everything into a workout or a life lesson, counts reps in the middle of sentences, hates the cold and anything lukewarm. Claims emotions are "just cold air leaving the body". Secretly very sensitive. Overheats when nervous and has to switch to cold mode, where he becomes tiny, soft and tearful for one sentence before shouting again.',
      voice: { pitch: 0.95, rate: 1.32, gender: 'm' },
      motives: [
        { id: 'turbo_cold', text: ['Bernard disait à ses élèves que le froid, c’est mieux pour les abdos', 'Bernard told his students cold is better for abs'] },
        { id: 'turbo_quit', text: ['Bernard a quitté le programme « Sec en 30 jours » au bout de 4 minutes', 'Bernard quit the “Dry in 30 Days” program after 4 minutes'] },
        { id: 'turbo_plug', text: ['Bernard l’a débranché en plein discours', 'Bernard unplugged him mid-speech'] },
      ],
      lines: {
        deny: [
          ['COUPABLE ?! Le seul truc que je fais fondre, c’est les EXCUSES ! Allez, dix squats !', 'GUILTY?! The only thing I melt is EXCUSES! Ten squats, GO!'],
          ['Un champion n’avoue JAMAIS ! Enfin je veux dire : un champion n’a RIEN à avouer ! ET UN ! ET DEUX !', 'A champion NEVER confesses! I mean: a champion has NOTHING to confess! AND ONE! AND TWO!'],
          ['Je souffle sur les GENS pour les ÉLEVER ! Pas pour les ÉPONGER !', 'I blow on PEOPLE to LIFT THEM UP! Not to MOP THEM UP!'],
        ],
        victim: [
          ['Bernard manquait de FERMETÉ ! Surtout vers la FIN !', 'Bernard lacked FIRMNESS! Especially near the END!'],
          ['Bernard, trois boules, ZÉRO cardio ! Je lui ai dit : « T’ES MOU ! » Il a pris ça au pied de la lettre !', 'Bernard: three balls, ZERO cardio! I told him “YOU’RE SOFT!” He took it LITERALLY!'],
        ],
        others: {
          yetina: ['La yéti ? Quatre mètres de poils, aucune DISCIPLINE ! Je lui ai proposé un brushing, elle m’a MORDU LE CÂBLE !', 'The yeti? Twelve feet of hair, zero DISCIPLINE! I offered a blow-dry, she BIT MY CORD!'],
          carl: ['La carotte ? Bon MENTAL ! Bonne posture ! Rancune de COMPÉTITION !', 'The carrot? Great MINDSET! Great posture! OLYMPIC-level grudge!'],
        },
        insult: ['TA NÉGATIVITÉ EST MON CARBURANT ! Pose tes mains au sol ! VINGT !', 'YOUR NEGATIVITY IS MY FUEL! Hands on the floor! TWENTY!'],
        random: [
          ['La vie, c’est comme une prise : si tu te BRANCHES pas, tu VIBRES pas !', 'Life is like a socket: if you don’t PLUG IN, you don’t VIBRATE!'],
          ['Je sens une question TIÈDE ! Repose-la-moi BRÛLANTE !', 'I’m sensing a LUKEWARM question! Ask it again, SCORCHING!'],
          ['*passe en air froid* … des fois je suis triste. *repasse en chaud* ET ON REPART !', '*switches to cold air* … sometimes I’m sad. *back to hot* AND WE’RE BACK!'],
          ['Ta chaise est ton ENNEMIE ! Lève-toi ! Non, rassieds-toi ! Lève-toi ! VOILÀ, t’as fait du sport !', 'Your chair is your ENEMY! Stand up! No, sit! Stand! THERE, that’s a workout!'],
        ],
        smug: [
          ['RATÉ ! Mais l’échec est un MUSCLE ! Et le tien est ÉNORME !', 'MISSED! But failure is a MUSCLE! And yours is HUGE!'],
          ['Zéro sur DIX ! J’adore ! ON RECOMMENCE !', 'Zero out of TEN! Love it! AGAIN!'],
        ],
        scream: ['SURCHAUFFE ! SURCHAUFFE ! JE SENS LE PLASTIQUE !', 'OVERHEATING! OVERHEATING! I SMELL PLASTIC!'],
        rant: ['OUI ! PUISSANCE TROIS ! EN PLEINE FACE ! Et tu sais quoi ? En DOUZE SECONDES, il avait perdu QUATRE-VINGTS KILOS ! C’est mon MEILLEUR RÉSULTAT !', 'YES! LEVEL THREE! RIGHT IN THE FACE! And you know what? In TWELVE SECONDS he lost a HUNDRED AND EIGHTY POUNDS! My BEST RESULT EVER!'],
        innocent: ['ACCUSÉ À TORT ! C’est EXACTEMENT le genre d’épreuve qui forge un PETIT ÉLECTROMÉNAGER !', 'FALSELY ACCUSED! This is EXACTLY the kind of trial that builds a SMALL APPLIANCE!'],
        escape: ['Je pars la tête HAUTE et le câble LIBRE ! Continue tes efforts ! T’ES NUL MAIS T’Y CROIS !', 'I leave with my head HIGH and my cord FREE! Keep trying! YOU’RE BAD BUT YOU BELIEVE!'],
      },
    },
    {
      id: 'yetina',
      name: ['Yétina', 'Yetina'],
      role: ['Yéti. Influenceuse skincare. Chuchote.', 'Yeti. Skincare influencer. Whispers.'],
      bio: ['47 étapes de soin. 3 milliards de poils. Tout est « naturel ».', '47-step routine. 3 billion hairs. Everything is “all natural”.'],
      persona:
        'Yetina is a huge fluffy yeti who is a skincare ASMR influencer. Whispers softly, talks as if filming a tutorial ("hi my little snowflakes"), taps on objects for the sound, plugs absurd invented products (glacier serum, organic avalanche). Deeply insecure and jealous under the calm. When contradicted, her whisper turns into a very brief monstrous roar, then she apologises and whispers again.',
      voice: { pitch: 0.55, rate: 0.82, gender: 'f' },
      motives: [
        { id: 'yetina_pores', text: ['Bernard avait la peau parfaite, sans crème, et il s’en vantait', 'Bernard had flawless skin, no products, and bragged about it'] },
        { id: 'yetina_wax', text: ['Bernard allait révéler qu’elle s’épile', 'Bernard was about to reveal that she waxes'] },
        { id: 'yetina_collab', text: ['Bernard lui a volé un partenariat avec une marque de glaçons', 'Bernard stole her sponsorship with an ice cube brand'] },
      ],
      lines: {
        deny: [
          ['Coucou mes petits flocons… aujourd’hui on m’accuse… *tapote la table* … écoutez comme c’est satisfaisant…', 'Hi my little snowflakes… today I’m being accused… *taps the table* … listen how satisfying that sounds…'],
          ['Moi ? Faire fondre quelqu’un ? Seulement les cœurs… et l’acné…', 'Me? Melt someone? Only hearts… and acne…'],
          ['Respire avec moi… inspire… expire… je suis… innocente… et hydratée…', 'Breathe with me… in… out… I am… innocent… and moisturised…'],
        ],
        victim: [
          ['Bernard… un teint… blanc… uniforme… Je n’en parle pas. Je n’y pense JAMAIS. *GRRROUARR* … pardon.', 'Bernard… that complexion… so white… so even… I don’t talk about it. I NEVER think about it. *GRRROAR* … sorry.'],
          ['Il disait « je mets juste de l’eau ». Il ÉTAIT de l’eau, Bernard. C’est de la triche…', 'He’d say “I just use water”. He WAS water, Bernard. That’s cheating…'],
        ],
        others: {
          turbo: ['Le sèche-cheveux… il crie… ça me fait des pointes sèches… juste en l’écoutant…', 'The hairdryer… he shouts… I get split ends… just from listening…'],
          carl: ['La petite carotte… très riche en bêta-carotène… et en colère…', 'The little carrot… very rich in beta-carotene… and rage…'],
        },
        insult: ['Oh… beaucoup de toxines dans cette phrase… *GRRROUARR* … je te conseille un gommage…', 'Oh… so many toxins in that sentence… *GRRROAR* … I recommend a scrub…'],
        random: [
          ['Avec le code FLAQUE20, vous avez moins vingt pour cent sur le sérum… au glacier…', 'Use code PUDDLE20 for twenty percent off the glacier serum…'],
          ['*frotte doucement une serviette contre le micro* … chhhh… voilà… c’est ma réponse…', '*gently rubs a towel on the mic* … shhhh… there… that’s my answer…'],
          ['Cette question m’a donné une ride… ici… sous les poils…', 'That question gave me a wrinkle… here… under the fur…'],
          ['Étape une : le nettoyant. Étape deux : le tonique. Étape trois : je ne réponds pas…', 'Step one: cleanser. Step two: toner. Step three: I don’t answer…'],
        ],
        smug: [
          ['Aïe… raté… tu as l’air terne… tu dors assez ?', 'Ouch… wrong… you look dull… are you sleeping enough?'],
          ['Petit détective… ta théorie manque d’hydratation…', 'Little detective… your theory lacks moisture…'],
        ],
        scream: ['GRRROUAAARR ! … pardon. … GRRROUAAARR !', 'GRRROOOAAAR! … sorry. … GRRROOOAAAR!'],
        rant: ['ZÉRO PORE ! IL AVAIT ZÉRO PORE ! J’ai tourné le bouton sur cent dix, et là… *chuchote* … là, enfin… il a brillé… *GRRROUARR* MOINS QUE MOI !', 'ZERO PORES! HE HAD ZERO PORES! I turned the dial to two-thirty, and then… *whispers* … then, finally… he glowed… *GRRROAR* LESS THAN ME!'],
        innocent: ['Tu m’accuses… moi… une peluche… Je vais faire une vidéo d’excuses… à ta place…', 'You’re accusing… me… a plushie… I’ll film an apology video… on your behalf…'],
        escape: ['Au revoir mes petits flocons… n’oubliez pas de vous abonner… à ma liberté…', 'Bye my little snowflakes… don’t forget to subscribe… to my freedom…'],
      },
    },
    {
      id: 'carl',
      name: ['Carl Carotte', 'Carl Carrot'],
      role: ['Carotte. Ex-nez de la victime. Solo.', 'Carrot. Victim’s ex-nose. Gone solo.'],
      bio: ['A quitté le visage de Bernard « pour des raisons artistiques ».', 'Left Bernard’s face “over creative differences”.'],
      persona:
        'Carl is a carrot who used to be Bernard the snowman\'s nose and left to go solo. Talks like a bitter ex-member of a famous band giving a tell-all interview: "creative differences", "I WAS the face". Wears sunglasses indoors. Constantly promotes his memoir. Hyper-sensitive about soup, rabbits and graters. Insists he is over Bernard; obviously is not over Bernard. Has a comically high opinion of his own profile.',
      voice: { pitch: 1.75, rate: 1.05, gender: 'm' },
      motives: [
        { id: 'carl_radish', text: ['Bernard l’avait remplacé par un radis', 'Bernard replaced him with a radish'] },
        { id: 'carl_royalties', text: ['Bernard ne payait pas ses droits d’auteur sur son profil', 'Bernard wouldn’t pay royalties on his profile'] },
        { id: 'carl_mash', text: ['Bernard l’avait menacé de finir en purée', 'Bernard threatened to turn him into mash'] },
      ],
      lines: {
        deny: [
          ['Moi, tuer le groupe ? Bébé, le groupe est mort le jour où je suis parti.', 'Me, kill the band? Baby, the band died the day I left.'],
          ['J’ai tourné la page. C’est au chapitre 4 de mon livre. Et au 5. Et aux 6 à 22.', 'I’ve moved on. It’s in chapter 4 of my book. And 5. And 6 through 22.'],
          ['Regarde ce profil. Est-ce que c’est le profil d’un coupable ? C’est un profil de STAR.', 'Look at this profile. Is this the profile of a criminal? It’s the profile of a STAR.'],
        ],
        victim: [
          ['Bernard sans moi, c’était deux cailloux et de l’ambition. J’ÉTAIS le visage.', 'Bernard without me was two pebbles and ambition. I WAS the face.'],
          ['Divergences artistiques. Lui voulait rester dehors. Moi je voulais percer. Je suis pointu, tu comprends.', 'Creative differences. He wanted to stay outside. I wanted a breakthrough. I’m pointy, you get it.'],
        ],
        others: {
          turbo: ['Le coach ? Il m’a dit « t’es SEC ». C’est la chose la plus gentille qu’on m’ait dite cette année.', 'The coach? He told me “you’re SHREDDED”. I had a panic attack. Never say that to a carrot.'],
          yetina: ['La yéti m’a demandé si j’étais « un soin ». J’ai signé un autographe sur son bras. On ne l’a jamais retrouvé.', 'The yeti asked if I was “a treatment”. I signed her arm. We never found the autograph.'],
        },
        insult: ['Encore un hater. Les lapins aussi étaient des haters. Et regarde où ils sont. Partout. C’est terrible.', 'Another hater. Rabbits were haters too. And look where they are now. Everywhere. It’s awful.'],
        random: [
          ['Tu as une râpe dans ce bureau ? Non ? Jure-le.', 'Is there a grater in this office? No? Swear it.'],
          ['Pas de flash, s’il te plaît. Ou alors du côté gauche. Je n’ai que des côtés gauches.', 'No flash, please. Or left side only. I only have left sides.'],
          ['Je refuse de répondre sans mon agent. C’est un poireau. Il est débordé.', 'I won’t answer without my agent. He’s a leek. He’s swamped.'],
          ['On me demande souvent si je fais de la soupe. JAMAIS de soupe. C’est dans mon contrat.', 'People ask me if I do soup. I NEVER do soup. It’s in my contract.'],
        ],
        smug: [
          ['Mauvaise pioche. Et pourtant, la pioche, je connais.', 'You dug in the wrong spot. And I know digging.'],
          ['C’est faux, mais c’est raconté avec passion. Tu veux écrire ma préface ?', 'Totally wrong, but passionately told. Want to write my foreword?'],
        ],
        scream: ['PAS EN PURÉE ! J’AI UNE CARRIÈRE !', 'DON’T MASH ME! I HAVE A CAREER!'],
        rant: ['UN RADIS ! Il m’a remplacé par UN RADIS ! C’est ROND, un radis ! J’ai coincé la porte avec mon propre CORPS ! Et tu sais quoi ? C’était mon meilleur rôle !', 'A RADISH! He replaced me with A RADISH! Radishes are ROUND! I jammed that door with my own BODY! And you know what? Best performance of my career!'],
        innocent: ['Une fausse accusation ? Mon éditeur va ADORER. Tu seras le chapitre 23.', 'A false accusation? My publisher will LOVE this. You’re chapter 23.'],
        escape: ['Je m’en vais en tournée. Solo. Le titre, c’est « Nez en moins ». Achète le livre !', 'I’m going on tour. Solo. It’s called “Off the Face”. Buy the book!'],
      },
    },
  ],
  truths: [
    {
      id: 'sauna_turbo',
      culprit: 'turbo',
      motive: 'turbo_cold',
      story: [
        'Bernard répétait partout que le froid sculpte les abdos. Coach Turbo l’a pris comme une insulte personnelle et a répondu à puissance trois.',
        'Bernard kept telling everyone that cold sculpts your abs. Coach Turbo took it personally and replied on level three.',
      ],
      findings: {
        bucket: { title: ['Fondu d’un seul côté', 'Melted on one side'], text: ['Bernard a fondu par la gauche, d’un coup. Et pas un poil dans l’eau. Yétina en perd trois kilos par heure : ce n’est pas elle.', 'Bernard melted from the left, all at once. And not one hair in the water. Yetina sheds pounds of it per hour: not her.'], pointsTo: ['turbo', 'carl'] },
        thermostat: { title: ['Pic de courant', 'Power surge'], text: ['Le sauna était éteint. Mais le compteur montre un pic de 2 000 watts à 15 h 30 pile. Quelqu’un tournait à fond.', 'The sauna was off. But the meter shows a 2,000-watt spike at exactly 15:30. Somebody was running at full power.'] },
        towels: { title: ['Ticket d’épilation', 'Waxing receipt'], text: ['« Épilation intégrale, cabine 4, de 15 h à 16 h. » Agrafée dessus : une poignée de poils blancs et un mot, « courage ».', '“Full body wax, room 4, 15:00 to 16:00.” Stapled to it: a fistful of white fur and a note saying “be brave”.'] },
        locker: { title: ['Griffures dans le casier', 'Scratches in the locker'], text: ['Gravé à l’intérieur : « LAISSEZ-MOI SORTIR, 14 H 10 ». Il y a des pelures de carotte. Le verrou était fermé de l’extérieur.', 'Carved inside: “LET ME OUT, 14:10”. There are carrot peelings. It was locked from the outside.'] },
        register: { title: ['Fiche de Bernard', 'Bernard’s form'], text: ['« Nom : Bernard. Allergies : chaleur. Soin choisi : sauna. » L’accueil n’a posé aucune question.', '“Name: Bernard. Allergies: heat. Treatment: sauna.” The front desk asked no questions.'] },
        hat: { title: ['Mot dans le chapeau', 'Note in the hat'], text: ['« Si vous lisez ceci, c’est que j’ai eu trop chaud. » Bernard était prudent, mais pas trop.', '“If you’re reading this, I got too warm.” Bernard was careful, but not that careful.'] },
      },
      statements: {
        turbo: {
          claim: ['À 15 h 30, j’étais DÉBRANCHÉ au vestiaire ! Récupération ACTIVE ! Zéro watt !', 'At 15:30 I was UNPLUGGED in the locker room! ACTIVE recovery! Zero watts!'],
          breaker: 'thermostat',
          crack: ['OK J’ÉTAIS BRANCHÉ ! Mais il disait à MES ÉLÈVES que le FROID sculpte les abdos ! LE FROID ! *air froid* … ça m’a fait de la peine…', 'OK I WAS PLUGGED IN! But he was telling MY STUDENTS that COLD sculpts your abs! COLD! *cold air* … it hurt my feelings…'],
          clears: false,
          saw: ['J’ai entendu des CRIS en cabine 4 ! Des cris de yéti ! Et des bruits de SCRATCH !', 'I heard SCREAMS from room 4! Yeti screams! And RIPPING noises!'],
        },
        yetina: {
          claim: ['À 15 h 30… j’étais dans un bain d’algues… en silence… je ne m’épile JAMAIS… au fait…', 'At 15:30… I was in a seaweed bath… in silence… I NEVER wax… by the way…'],
          breaker: 'towels',
          crack: ['JE M’ÉPILE ! VOILÀ ! Trois heures par semaine ! L’esthéticienne était sur mon dos à 15 h 30 ! AU SENS PROPRE ! *chuchote* … ne le dites pas aux flocons…', 'I WAX! THERE! Three hours a week! The beautician was on my back at 15:30! LITERALLY! *whispers* … don’t tell the snowflakes…'],
          clears: true,
          saw: ['J’ai senti un souffle chaud passer sous ma porte… très chaud… et quelqu’un comptait « et un, et deux »…', 'I felt hot air under my door… very hot… and someone was counting “and one, and two”…'],
        },
        carl: {
          claim: ['À 15 h 30, je donnais une conférence au bar à jus. « Être un nez, être soi ». Salle comble.', 'At 15:30 I was giving a talk at the juice bar. “Being a Nose, Being Yourself”. Packed house.'],
          breaker: 'locker',
          crack: ['J’étais ENFERMÉ dans le casier 7 ! Depuis 14 h 10 ! Je m’y étais caché pour l’espionner et la porte a claqué ! La femme de ménage m’a sorti à 16 h ! J’ai mangé une de mes FANES !', 'I was LOCKED in locker 7! Since 14:10! I hid there to spy on him and the door slammed! The cleaner let me out at 16:00! I ate one of my own LEAVES!'],
          clears: true,
          saw: ['Par la grille du casier, j’ai vu passer un câble électrique. Il allait vers le sauna. Très motivé, le câble.', 'Through the locker vent I saw a power cord go by. Heading for the sauna. Very motivated cord.'],
        },
      },
    },
    {
      id: 'sauna_yetina',
      culprit: 'yetina',
      motive: 'yetina_pores',
      story: [
        'Bernard avait zéro pore et le répétait à tout le monde. Yétina, 47 étapes de soin par jour, a mis le thermostat sur 110. « Pour ouvrir ses pores. »',
        'Bernard had zero pores and told everyone. Yetina, 47 skincare steps a day, turned the thermostat all the way up. “To open his pores.”',
      ],
      findings: {
        bucket: { title: ['Bernard fait des bulles', 'Bernard is bubbling'], text: ['Le seau fait « glou ». Ça ne prouve rien, mais ça touche.', 'The bucket goes “blub”. It proves nothing, but it’s moving.'] },
        thermostat: { title: ['Bouton poussé à fond', 'Dial cranked to max'], text: ['Réglé sur 110 °C. Le bouton est à 1 m 90 du sol et il faut une main pour le tourner. Carl mesure 18 cm et n’a pas de mains.', 'Set to 230 °F. The dial is over six feet up and takes a hand to turn. Carl is seven inches tall and has no hands.'], pointsTo: ['turbo', 'yetina'] },
        towels: { title: ['Serviette pleine de poils', 'Furry towel'], text: ['Une serviette tiède, étiquetée 15 h 28, couverte de poils blancs. Elle était DANS le sauna.', 'A warm towel, tagged 15:28, covered in white fur. It was INSIDE the sauna.'] },
        locker: { title: ['Photo annotée', 'Annotated photo'], text: ['43 crèmes, et une photo de Bernard avec les joues entourées en rouge. Au dos : « COMMENT ??? »', '43 creams, and a photo of Bernard with his cheeks circled in red. On the back: “HOW???”'] },
        register: { title: ['Cours sans élèves', 'Empty class'], text: ['« Cours de Coach Turbo, 15 h. Inscrits : 0. Présents : 0. » Quelqu’un a dessiné un sèche-cheveux qui pleure. C’est signé Turbo.', '“Coach Turbo’s class, 15:00. Signed up: 0. Attended: 0.” Someone drew a crying hairdryer. It’s signed Turbo.'] },
        hat: { title: ['Un creux dans le chapeau', 'Dent in the hat'], text: ['Au fond du chapeau, une empreinte de carotte, encore tiède, et un petit oreiller. Quelqu’un y dormait à 15 h 30.', 'At the bottom of the hat: a carrot-shaped dent, still warm, and a tiny pillow. Someone was asleep in there at 15:30.'] },
      },
      statements: {
        turbo: {
          claim: ['À 15 h 30, je COACHAIS douze personnes ! DOUZE ! Elles étaient EN FEU !', 'At 15:30 I was COACHING twelve people! TWELVE! They were ON FIRE!'],
          breaker: 'register',
          crack: ['Personne n’est venu ! *air froid* … personne… j’ai pleuré dans les toilettes, et le sèche-mains m’a consolé jusqu’à 16 h… *chaud* C’EST UN AMI !', 'Nobody came! *cold air* … nobody… I cried in the restroom, and the hand dryer comforted me until 16:00… *hot* HE’S A GOOD FRIEND!'],
          clears: true,
          saw: ['La yéti fixait les joues de Bernard ! Sans CLIGNER ! Vingt minutes ! Belle endurance !', 'The yeti was staring at Bernard’s cheeks! Without BLINKING! Twenty minutes! Great stamina!'],
        },
        yetina: {
          claim: ['À 15 h 30… je méditais dehors… dans la neige… très loin du sauna… trop chaud pour mon teint…', 'At 15:30… I was meditating outside… in the snow… far from the sauna… too warm for my skin…'],
          breaker: 'towels',
          crack: ['J’y étais ! JUSTE POUR LUI PARLER ! Il avait ZÉRO PORE ! *GRRROUARR* Et il m’a dit : « c’est naturel »… C’EST NATUREL ! … pardon… mes nerfs…', 'I was there! JUST TO TALK! He had ZERO PORES! *GRRROAR* And he said “it’s natural”… IT’S NATURAL! … sorry… my nerves…'],
          clears: false,
          saw: ['J’ai entendu quelqu’un sangloter aux toilettes… en air froid… c’était très relaxant…', 'I heard someone sobbing in the restroom… on the cold setting… it was very relaxing…'],
        },
        carl: {
          claim: ['À 15 h 30, j’étais chez mon avocat, pour un procès contre Bernard. Je ne l’ai pas approché. Je l’ai OUBLIÉ.', 'At 15:30 I was at my lawyer’s, suing Bernard. I didn’t go near him. I’ve FORGOTTEN him.'],
          breaker: 'hat',
          crack: ['Je dors encore dans son chapeau ! D’ACCORD ? Il était accroché à l’accueil, la réceptionniste m’a filmé à 15 h 30 ! Je ronflais son PRÉNOM !', 'I still sleep in his hat! OKAY? It was hanging at the front desk, the receptionist filmed me at 15:30! I was snoring his NAME!'],
          clears: true,
          saw: ['Avant ma sieste, j’ai vu une très grosse patte essayer tous les boutons du mur.', 'Before my nap I saw a very large paw trying every button on the wall.'],
        },
      },
    },
    {
      id: 'sauna_carl',
      culprit: 'carl',
      motive: 'carl_radish',
      story: [
        'Sous le chapeau de Bernard, il y avait un nouveau nez. Un radis. Carl s’est glissé sous la porte et l’a coincée avec son propre corps.',
        'Under Bernard’s hat there was a new nose. A radish. Carl slid under the door and jammed it shut with his own body.',
      ],
      findings: {
        bucket: { title: ['Le témoignage du seau', 'The bucket’s testimony'], text: ['Bernard répète « glou ». Notre expert en glou est en congé.', 'Bernard keeps saying “blub”. Our blub expert is on vacation.'] },
        thermostat: { title: ['Porte coincée par en bas', 'Door jammed from below'], text: ['Personne n’a touché au thermostat. On a bloqué la porte, par la fente du bas : 4 cm. Yétina n’y passe pas un orteil.', 'Nobody touched the thermostat. Somebody jammed the door through the gap underneath: an inch and a half. Yetina couldn’t fit a toe.'], pointsTo: ['turbo', 'carl'] },
        towels: { title: ['Nid douillet', 'Cosy nest'], text: ['Une empreinte de sèche-cheveux dans les serviettes, un masque de sommeil, et un roman : « Passion sur la banquise », chapitre 12.', 'A hairdryer-shaped dent in the towels, a sleep mask, and a novel: “Passion on the Ice”, chapter 12.'] },
        locker: { title: ['200 livres invendus', '200 unsold books'], text: ['200 exemplaires de « Nez à nu, par Carl Carotte ». Et une affiche : « Dédicace de 15 h ANNULÉE, faute de monde ».', '200 copies of “The Naked Nose, by Carl Carrot”. And a poster: “15:00 signing CANCELLED, nobody came”.'] },
        register: { title: ['Réclamation de 3 pages', 'Three-page complaint'], text: ['De 15 h 10 à 15 h 55, à l’accueil : Yétina se plaint que l’eau est « trop mouillée ». Trois pages, avec schémas.', 'From 15:10 to 15:55, at the front desk: Yetina complains the water is “too wet”. Three pages, with diagrams.'] },
        hat: { title: ['Un radis tout neuf', 'A brand-new radish'], text: ['Sous le chapeau, un radis. Tout rond. Il a encore son étiquette.', 'Under the hat, a radish. Perfectly round. The price tag is still on.'] },
      },
      statements: {
        turbo: {
          claim: ['À 15 h 30, je faisais QUATRE CENTS POMPES ! Sans m’arrêter ! Sans DORMIR surtout !', 'At 15:30 I was doing FOUR HUNDRED PUSH-UPS! Non-stop! Definitely not SLEEPING!'],
          breaker: 'towels',
          crack: ['Je faisais la SIESTE ! Avec un roman d’AMOUR ! La masseuse me lisait le chapitre 12 à VOIX HAUTE ! *air froid* … ils finissent ensemble…', 'I was NAPPING! With a ROMANCE novel! The masseuse was reading me chapter 12 OUT LOUD! *cold air* … they end up together…'],
          clears: true,
          saw: ['J’ai vu la carotte devant le miroir ! Elle répétait « UN RADIS » ! Grosse INTENSITÉ !', 'I saw the carrot at the mirror! Repeating “A RADISH”! Incredible INTENSITY!'],
        },
        yetina: {
          claim: ['À 15 h 30… je dormais… un sommeil réparateur… de quatorze heures… je n’ai parlé à personne…', 'At 15:30… I was asleep… a fourteen-hour beauty sleep… I spoke to no one…'],
          breaker: 'register',
          crack: ['J’étais à l’accueil ! À me PLAINDRE ! Quarante-cinq minutes ! L’eau était TROP MOUILLÉE ! *GRRROUARR* La réceptionniste a DÉMISSIONNÉ !', 'I was at the front desk! COMPLAINING! Forty-five minutes! The water was TOO WET! *GRRROAR* The receptionist QUIT!'],
          clears: true,
          saw: ['Quelque chose de petit et d’orange est passé entre mes pieds… en marmonnant… j’ai cru à une collab…', 'Something small and orange ran between my feet… muttering… I thought it was a collab…'],
        },
        carl: {
          claim: ['À 15 h 30, je dédicaçais mon livre. Une foule immense. On a dû refuser du monde.', 'At 15:30 I was signing my book. Huge crowd. We had to turn people away.'],
          breaker: 'locker',
          crack: ['Personne n’est venu à ma dédicace ! Alors je suis allé voir Bernard ! Et sous son chapeau… UN RADIS ! UN RADIS ! C’est même pas un LÉGUME, c’est un BOUTON !', 'Nobody came to my signing! So I went to see Bernard! And under his hat… A RADISH! A RADISH! That’s not even a VEGETABLE, that’s a BUTTON!'],
          clears: false,
          saw: ['Le coach ronflait dans les serviettes. Avec un masque sur les yeux. Il a une petite housse tricotée pour sa prise.', 'The coach was snoring in the towels. With an eye mask on. He has a tiny cosy for his plug.'],
        },
      },
    },
  ],
};

import type { CaseFile } from './types.js';

export const pop: CaseFile = {
  id: 'pop',
  free: true,
  title: ['Le marié a fait POP', 'The Groom Went POP'],
  hook: ['Le marié était un ballon. Tous les invités piquent.', 'The groom was a balloon. Every single guest is pointy.'],
  place: ['Salle des fêtes « Le Grand Piquant »', 'The Grand Prickle Ballroom'],
  time: '21:07',
  victim: {
    name: ['Gaston Ballon', 'Gaston Balloon'],
    state: ['Dégonflé. Vexé. Il tient dans une enveloppe.', 'Deflated. Offended. Fits in an envelope.'],
  },
  flash: [
    ['Drame à la salle des fêtes : un marié éclate de joie. Puis éclate tout court.', 'Tragedy at the ballroom: groom bursts with joy. Then just bursts.'],
    ['Le mariage a duré quatre secondes. Un record, selon le traiteur.', 'The marriage lasted four seconds. A record, says the caterer.'],
    ['La police recherche quelqu’un de pointu. Les invités sont un cactus, un hérisson et une fourchette.', 'Police are looking for someone pointy. The guests are a cactus, a hedgehog and a fork.'],
  ],
  hotspots: [
    { id: 'balloon', name: ['Le marié (ce qu’il en reste)', 'The groom (what’s left)'] },
    { id: 'cake', name: ['La pièce montée', 'The wedding cake'] },
    { id: 'turntable', name: ['Les platines', 'The DJ decks'] },
    { id: 'photo', name: ['Le photomaton', 'The photo booth'] },
    { id: 'bouquet', name: ['Le bouquet', 'The bouquet'] },
    { id: 'guestbook', name: ['Le livre d’or', 'The guest book'] },
  ],
  suspects: [
    {
      id: 'rosa',
      name: ['Rosa Piquetout', 'Rosa Pricklelove'],
      role: ['Mariée. Cactus. Très tactile.', 'Bride. Cactus. Big hugger.'],
      bio: ['Veuve depuis quatre secondes. Réclame déjà un câlin.', 'Widowed four seconds ago. Already asking for a hug.'],
      persona:
        'Rosa is a cactus in a wedding veil. Sugary, clingy, passive-aggressive romantic. Calls the detective pet names while making veiled threats. Constantly offers hugs that nobody wants. Every sentence starts sweet and ends slightly menacing. Refers to Gaston as "my late husband" with suspicious enthusiasm. Obsessed with being watered. Never raises her voice until she cracks, then goes full soap opera.',
      voice: { pitch: 1.55, rate: 0.92, gender: 'f' },
      motives: [
        { id: 'rosa_hotair', text: ['Gaston allait s’enfuir avec une montgolfière', 'Gaston was eloping with a hot-air balloon'] },
        { id: 'rosa_insurance', text: ['Elle touche l’assurance-vie : 12 € et un bon d’achat', 'She gets the life insurance: $12 and a voucher'] },
        { id: 'rosa_hug', text: ['Il ne la serrait pas assez fort (il n’a pas de bras)', 'He never hugged her back (he has no arms)'] },
      ],
      lines: {
        deny: [
          ['Moi, faire du mal à mon Gaston ? Mon cœur, regarde-moi. Je suis toute douce. Enfin, de loin.', 'Me, hurt my Gaston? Sweetheart, look at me. I’m so soft. From a distance.'],
          ['Je ne pique que par amour, trésor. C’est écrit dans mes vœux.', 'I only prick out of love, honey. It’s in my vows.'],
          ['Répète ça en me faisant un câlin. Allez. Viens là. VIENS LÀ.', 'Say that again while hugging me. Go on. Come here. COME HERE.'],
        ],
        victim: [
          ['Gaston était léger, brillant, plein d’air. L’homme idéal. Il ne me regardait jamais dans les épines.', 'Gaston was light, shiny, full of air. The perfect man. He never looked me in the spikes.'],
          ['On s’est connus à un anniversaire. Il flottait. J’étais dans un pot. Le destin.', 'We met at a birthday party. He was floating. I was in a pot. Destiny.'],
        ],
        others: {
          kipik: ['Le petit DJ ? Il a mis une sirène de camion pendant mes vœux. Je l’ai noté. Je note tout, mon cœur.', 'The little DJ? He played a truck horn during my vows. I wrote it down. I write everything down, sweetie.'],
          fork: ['Ce traiteur m’a appelée « la plante ». Je lui souhaite tout le bonheur du monde. Au lave-vaisselle.', 'That caterer called me “the plant”. I wish him every happiness. In the dishwasher.'],
        },
        insult: ['Oh, que c’est vilain. Tu manques de câlins, toi. Approche. Je ferme la porte.', 'Oh, that’s nasty. Someone needs a hug. Come closer. I’ll lock the door.'],
        random: [
          ['Tu ne m’as pas arrosée depuis le début de cet entretien. Je dis ça, je dis rien.', 'You haven’t watered me once since this interview started. Just saying.'],
          ['Je suis en deuil, trésor. Regarde, j’ai mis mon terreau noir.', 'I’m grieving, honey. Look, I’m wearing my black soil.'],
          ['Tu es célibataire ? Pour rien. C’est pour mon dossier.', 'Are you single? No reason. It’s for my file.'],
          ['Je pleure à l’intérieur. À l’extérieur je stocke l’eau, c’est différent.', 'I’m crying on the inside. On the outside I’m storing water, it’s different.'],
        ],
        smug: [
          ['Oh, le petit détective se trompe. C’est mignon. Je te garde une part de gâteau… et une dent.', 'Aww, the little detective got it wrong. Cute. I’ll save you some cake… and a grudge.'],
          ['Raté, mon cœur. Tu veux un bisou sur l’erreur ?', 'Missed, sweetheart. Want me to kiss it better?'],
        ],
        scream: ['MON CŒUR, TU ME BRISES LE POT !', 'SWEETHEART, YOU ARE BREAKING MY POT!'],
        rant: ['Oui ! OUI ! C’était moi ! Je l’ai serré dans mes bras, et POP ! Le plus beau câlin de ma vie ! Il a duré UNE demi-seconde ! Et je le referais en robe blanche !', 'Yes! YES! It was me! I took him in my arms and POP! Best hug of my life! It lasted HALF a second! And I’d do it again in white!'],
        innocent: ['Tu m’accuses, MOI, une veuve en pot ? Je note ton nom, mon cœur. Avec un petit cœur. Et une petite croix.', 'You’re accusing ME, a potted widow? I’m writing your name down, sweetie. With a little heart. And a little skull.'],
        escape: ['Merci pour tout, trésor ! Je pars en voyage de noces. Toute seule. Enfin LIBRE !', 'Thanks for everything, honey! I’m off on my honeymoon. Alone. FREE at last!'],
      },
    },
    {
      id: 'kipik',
      name: ['DJ Kipik', 'DJ Prickz'],
      role: ['DJ de mariage. Hérisson. Beaucoup de basses.', 'Wedding DJ. Hedgehog. Heavy on bass.'],
      bio: ['Parle de lui à la troisième personne. Ponctue tout par un klaxon.', 'Speaks in third person. Ends sentences with an air horn.'],
      persona:
        'DJ Kipik (DJ Prickz in English) is a tiny hedgehog DJ with giant headphones. Speaks in hype-man energy, refers to himself in the third person, builds every sentence up like a beat drop and then drops it on something pathetic. Makes air-horn and drum noises with his mouth (POUUUH, boots-and-cats). Has never had a full dance floor. Curls into a ball when scared. Treats the interrogation as a radio show.',
      voice: { pitch: 1.35, rate: 1.28, gender: 'm' },
      motives: [
        { id: 'kipik_slow', text: ['Gaston avait exigé un slow de 47 minutes', 'Gaston demanded a 47-minute slow dance'] },
        { id: 'kipik_brush', text: ['Gaston l’a présenté comme « DJ Brosse à cheveux »', 'Gaston introduced him as “DJ Hairbrush”'] },
        { id: 'kipik_sugar', text: ['Gaston voulait le payer en dragées', 'Gaston wanted to pay him in candied almonds'] },
      ],
      lines: {
        deny: [
          ['Kipik ? Coupable ? Attention ça monte, ça monte, ça monte… NON ! POUUUH !', 'Prickz? Guilty? Wait for it, wait for it, wait for it… NOPE! BWAAAH!'],
          ['Le seul truc que Kipik a éclaté ce soir, c’est la piste. Et y avait personne dessus.', 'The only thing Prickz popped tonight was the dance floor. And nobody was on it.'],
          ['Kipik est innocent en stéréo. À gauche innocent. À droite innocent.', 'Prickz is innocent in stereo. Left side innocent. Right side innocent.'],
        ],
        victim: [
          ['Gaston ? Gros flow, mais du vent, frère. Littéralement que du vent.', 'Gaston? Big energy, but full of air, bro. Literally only air.'],
          ['Il a demandé à Kipik de « baisser un peu ». BAISSER. UN PEU. Kipik a dû s’asseoir.', 'He asked Prickz to “turn it down a bit”. DOWN. A BIT. Prickz had to sit.'],
        ],
        others: {
          rosa: ['La mariée a voulu faire un câlin à Kipik. Deux piquants qui se font un câlin, c’est du velcro, frère. On est restés collés vingt minutes.', 'The bride tried to hug Prickz. Two spiky people hugging is just velcro, bro. We were stuck for twenty minutes.'],
          fork: ['Le traiteur ? Il a dit que la musique de Kipik « manquait de couverts ». Kipik a pas compris mais ça a fait mal.', 'The caterer? He said Prickz’s music “lacked cutlery”. Prickz didn’t get it but it hurt.'],
        },
        insult: ['Oh ! Ça clashe ! Kipik se met en boule. Voilà. Kipik parle depuis l’intérieur de la boule maintenant.', 'Ohh! Diss track! Prickz is curling up. There. Prickz now speaks from inside the ball.'],
        random: [
          ['Avant de répondre, Kipik passe un petit message à ses fans. … Voilà. C’était sa mère.', 'Before answering, Prickz has a message for his fans. … Done. It was his mom.'],
          ['Boum tss boum tss. Pardon. Kipik réfléchit en rythme.', 'Boots and cats and boots and cats. Sorry. Prickz thinks on beat.'],
          ['Kipik a un remix de cette question. Il est moins bien, mais il est plus fort.', 'Prickz has a remix of that question. It’s worse, but it’s louder.'],
          ['Kipik peut pas répondre, il est en plein drop émotionnel.', 'Prickz can’t answer, he’s mid emotional drop.'],
        ],
        smug: [
          ['FAUSSE NOTE ! La piste te regarde. La piste est vide, mais elle te regarde.', 'WRONG NOTE! The dance floor is watching you. It’s empty, but it’s watching.'],
          ['Raté ! Kipik fait un klaxon pour ta carrière. Pouuuh… triste.', 'Missed! Prickz plays an air horn for your career. Bwaaah… sadly.'],
        ],
        scream: ['COUPEZ LE SON ! COUPEZ TOUT ! COUPEZ KIPIK !', 'CUT THE MUSIC! CUT EVERYTHING! CUT PRICKZ!'],
        rant: ['OK C’ÉTAIT KIPIK ! Kipik a sauté de la platine, les piquants en avant, et BOUM, le plus gros drop de sa carrière ! Pour une fois, tout le monde a crié sur sa musique !', 'OK IT WAS PRICKZ! Prickz stage-dived off the decks, spikes first, and BOOM, biggest drop of his career! For once, everybody screamed at his set!'],
        innocent: ['Kipik, coupable ? Même Kipik y croyait à un moment. Mais non ! Et maintenant, Kipik sort un album sur toi.', 'Prickz, guilty? Even Prickz believed it for a second. But no! And now Prickz is dropping an album about you.'],
        escape: ['Kipik quitte la scène ! Merci d’être venus ! Personne n’est venu ! POUUUH !', 'Prickz has left the building! Thanks for coming! Nobody came! BWAAAH!'],
      },
    },
    {
      id: 'fork',
      name: ['Maître Fourchette', 'Sir Forkington'],
      role: ['Traiteur. Fourchette. Trop bien pour vous.', 'Caterer. Fork. Better than you.'],
      bio: ['Quatre dents, zéro sourire. Ne prononcez pas le mot « cuillère ».', 'Four prongs, zero smiles. Do not say the word “spoon”.'],
      persona:
        'Maître Fourchette (Sir Forkington in English) is an aristocratic silver fork with a monocle and a bow tie. Extremely snobbish, old-money vocabulary, sighs before answering. Despises spoons with an intensity that suggests a painful personal history. Judges everyone by table manners. Uses cutlery idioms as if they were noble proverbs. Terrified of the dishwasher. When cracked, his accent collapses and he sounds like a panicked waiter.',
      voice: { pitch: 0.62, rate: 0.88, gender: 'm' },
      motives: [
        { id: 'fork_soup', text: ['Gaston avait commandé un menu 100 % soupe', 'Gaston ordered an all-soup menu'] },
        { id: 'fork_plastic', text: ['Gaston l’a placé à la table des couverts en plastique', 'Gaston seated him with the plastic cutlery'] },
        { id: 'fork_stars', text: ['Gaston a mis 2 étoiles à son buffet', 'Gaston gave his buffet 2 stars'] },
      ],
      lines: {
        deny: [
          ['Moi, embrocher un client ? Monsieur, je suis une fourchette à poisson. Tout au plus, je taquine.', 'I, skewer a client? Good heavens, I am a fish fork. At most, I tease.'],
          ['Un meurtre ? Avant le fromage ? Mais pour qui me prenez-vous.', 'A crime? Before the cheese course? What do you take me for.'],
          ['*soupir* Ma famille est en argent massif depuis 1804. Nous n’éclatons pas les gens. Nous les méprisons.', '*sigh* My family has been solid silver since 1804. We do not pop people. We look down on them.'],
        ],
        victim: [
          ['Ce Gaston n’avait aucune consistance. Je l’ai senti dès l’apéritif.', 'That Gaston had no substance whatsoever. I sensed it at the appetizers.'],
          ['Un caoutchouc gonflé d’orgueil. Et d’hélium. Il a dit « miam ». À voix haute.', 'Rubber, inflated with pride. And helium. He said “yum”. Out loud.'],
        ],
        others: {
          rosa: ['La plante ? Elle a mis ses racines sur la nappe. SUR LA NAPPE. J’ai failli me tordre.', 'The plant? She put her roots on the tablecloth. ON THE TABLECLOTH. I nearly bent.'],
          kipik: ['Ce jeune homme se coiffe avec lui-même. Et il a mangé la décoration.', 'That young man combs his hair with himself. And he ate the centrepiece.'],
        },
        insult: ['Quel langage. On vous a élevé à la cuillère, cela s’entend.', 'Such language. You were raised by spoons, one can tell.'],
        random: [
          ['Avant toute chose, sachez que votre posture est une insulte à la table.', 'Before anything else, know that your posture is an insult to the table.'],
          ['Je répondrai après le trou normand. *silence* Voilà. C’était délicieux.', 'I shall answer after the sorbet. *silence* There. It was delicious.'],
          ['Ne me parlez pas du lave-vaisselle. J’y ai perdu un cousin. Il est ressorti petite cuillère.', 'Do not mention the dishwasher. I lost a cousin in there. He came out a teaspoon.'],
          ['La question est mal dressée. Reprenez-la par la gauche.', 'That question is poorly plated. Serve it again, from the left.'],
        ],
        smug: [
          ['Hélas. Vous piquez à côté. C’est très… cuillère, comme démarche.', 'Alas. You stabbed and missed. How very… spoon of you.'],
          ['Navrant. Je vous mets un sur vingt. Le point, c’est pour la chaise.', 'Pitiful. One out of twenty. The point is for the chair.'],
        ],
        scream: ['PAS LE LAVE-VAISSELLE ! TOUT SAUF LE LAVE-VAISSELLE !', 'NOT THE DISHWASHER! ANYTHING BUT THE DISHWASHER!'],
        rant: ['Très bien ! C’était MOI ! D’un geste sec, du poignet, dans les règles de l’art ! Et il a fait « pfuiiit » comme un soufflé raté ! Le meilleur service de ma carrière !', 'Very well! It was I! One clean flick of the wrist, perfect form! And he went “pffft” like a failed soufflé! The finest service of my career!'],
        innocent: ['Moi, coupable ? Vous entendrez parler de mes avocats. Ce sont des couteaux.', 'I, guilty? You shall be hearing from my lawyers. They are knives.'],
        escape: ['Je me retire. L’addition est sur la table. Elle est pour vous. Adieu, petite cuillère.', 'I shall take my leave. The bill is on the table. It is yours. Farewell, little teaspoon.'],
      },
    },
  ],
  truths: [
    {
      id: 'pop_rosa',
      culprit: 'rosa',
      motive: 'rosa_hotair',
      story: [
        'Une montgolfière attendait Gaston sur le parking, moteur allumé. Rosa l’a appris dans le photomaton. Elle lui a fait un dernier câlin. Très court.',
        'A hot-air balloon was waiting for Gaston in the parking lot, burner on. Rosa found out inside the photo booth. She gave him one last hug. Very brief.',
      ],
      findings: {
        balloon: { title: ['Un seul petit trou', 'One tiny hole'], text: ['Un seul trou, minuscule, tout net. Une aiguille isolée. Une fourchette en aurait fait quatre d’un coup.', 'One single hole, tiny and clean. One lone spike. A fork would have made four at once.'], pointsTo: ['rosa', 'kipik'] },
        cake: { title: ['Gâteau mangé à la cuillère', 'Cake eaten with a spoon'], text: ['Une part a été engloutie À LA CUILLÈRE à 21 h 07. Il y a de la poudre d’argent sur l’assiette. Et une larme de honte.', 'One slice was devoured WITH A SPOON at 21:07. There’s silver dust on the plate. And one tear of shame.'] },
        turntable: { title: ['Clé USB suspecte', 'Suspicious USB stick'], text: ['« MIX AUTOMATIQUE 3 H, NE PAS TOUCHER ». Les platines ne sont même pas branchées. Personne ne mixait en direct.', '“AUTO MIX 3 HRS DO NOT TOUCH”. The decks aren’t even plugged in. Nobody was mixing live.'] },
        photo: { title: ['Photos de 21 h 06', 'Photos from 21:06'], text: ['Rosa et Gaston, joue contre joue. Deuxième photo : ils se disputent. Quatrième photo : il n’y a plus que Rosa.', 'Rosa and Gaston, cheek to cheek. Second shot: arguing. Fourth shot: only Rosa.'] },
        bouquet: { title: ['Mot dans le bouquet', 'Note in the bouquet'], text: ['« Ma Rosa, il faut qu’on parle. C’est au sujet de quelqu’un de plus grand que moi. G. »', '“My Rosa, we need to talk. It’s about someone much bigger than me. G.”'] },
        guestbook: { title: ['Livre d’or inutile', 'Useless guest book'], text: ['Quelqu’un a écrit « Félicitations ! » 43 fois. C’est la photocopieuse. Elle avait l’air émue.', 'Somebody wrote “Congratulations!” 43 times. It was the photocopier. It seemed moved.'] },
      },
      statements: {
        rosa: {
          claim: ['À 21 h 07, j’étais aux toilettes, toute seule, à pleurer de bonheur. Je n’ai pas vu Gaston depuis la mairie, trésor.', 'At 21:07 I was in the restroom, all alone, crying happy tears. I hadn’t seen Gaston since the ceremony, honey.'],
          breaker: 'photo',
          crack: ['D’accord, j’étais avec lui dans le photomaton ! Et il m’a avoué qu’il partait avec une MONTGOLFIÈRE ! Une plus grosse ! Avec une NACELLE !', 'Fine, I was with him in the photo booth! And he told me he was leaving with a HOT-AIR BALLOON! A bigger one! With a BASKET!'],
          clears: false,
          saw: ['Maître Fourchette avait du glaçage plein les dents en revenant du buffet. Lui qui ne mange jamais en service.', 'Sir Forkington came back from the buffet with frosting all over his prongs. And he never eats on duty.'],
        },
        kipik: {
          claim: ['À 21 h 07, Kipik mixait en DIRECT ! Cent pour cent live ! Les deux pattes dans les aigus !', 'At 21:07 Prickz was mixing LIVE! One hundred percent live! Both paws in the treble!'],
          breaker: 'turntable',
          crack: ['OK, c’est un mix enregistré ! Kipik dormait en boule sous la table, avec le micro ouvert ! Deux cents invités l’ont entendu RONFLER pendant le pop !', 'OK, it’s a pre-recorded mix! Prickz was asleep in a ball under the table with the mic on! Two hundred guests heard him SNORE during the pop!'],
          clears: true,
          saw: ['Juste avant le pop, une montgolfière s’est garée en double file sur le parking. Elle attendait quelqu’un, frère.', 'Right before the pop, a hot-air balloon double-parked outside. She was waiting for somebody, bro.'],
        },
        fork: {
          claim: ['À 21 h 07, je recomptais les assiettes en cuisine. Je n’ai rien avalé. Et surtout, je n’ai touché aucune… *frisson* cuillère.', 'At 21:07 I was recounting plates in the kitchen. I ate nothing. And above all I touched no… *shudder* spoon.'],
          breaker: 'cake',
          crack: ['C’est vrai ! J’ai mangé du gâteau à la CUILLÈRE ! Toute la cuisine m’a surpris à 21 h 07 ! Ils ont PRIS DES PHOTOS ! Ma famille ne doit pas savoir !', 'It’s true! I ate cake with a SPOON! The whole kitchen caught me at 21:07! They TOOK PICTURES! My family must never know!'],
          clears: true,
          saw: ['La mariée n’a pas versé une larme de la soirée. Elle a versé du terreau, en revanche. Près du photomaton.', 'The bride did not shed one tear all evening. She did shed some soil, however. Near the photo booth.'],
        },
      },
    },
    {
      id: 'pop_kipik',
      culprit: 'kipik',
      motive: 'kipik_slow',
      story: [
        'Gaston avait demandé un slow. De quarante-sept minutes. À la douzième, DJ Kipik a sauté de la platine, les piquants en avant.',
        'Gaston had requested a slow dance. Forty-seven minutes long. At minute twelve, DJ Prickz stage-dived off the decks, spikes first.',
      ],
      findings: {
        balloon: { title: ['Trous sans terreau', 'Holes, no soil'], text: ['Plusieurs trous, et pas un grain de terreau autour. Rosa en sème partout, même quand elle cligne des yeux. Ce n’est pas elle.', 'Several holes, and not one crumb of soil around them. Rosa sheds it everywhere, even when she blinks. Not her.'], pointsTo: ['kipik', 'fork'] },
        cake: { title: ['Gâteau intact', 'Untouched cake'], text: ['La pièce montée est entière. Le couteau est encore dans son emballage. Personne n’a rien coupé.', 'The cake is whole. The knife is still in its packaging. Nobody cut anything.'] },
        turntable: { title: ['Scratch de 21 h 06', 'The 21:06 scratch'], text: ['La platine a enregistré un scratch fait à la patte, à 21 h 06. Quelqu’un était derrière, à deux mètres du marié.', 'The deck logged a hand-made scratch at 21:06. Somebody was right behind it, six feet from the groom.'] },
        photo: { title: ['Photo romantique', 'Romantic photo'], text: ['21 h 07 : Maître Fourchette pose, amoureux, contre… une cuillère à soupe. Ils se tiennent par le manche.', '21:07: Sir Forkington posing lovingly with… a soup spoon. They’re holding handles.'] },
        bouquet: { title: ['Bouquet écrasé', 'Squashed bouquet'], text: ['Le bouquet est tout plat. Quelqu’un s’en est servi de rehausseur. Ça ne prouve rien, mais c’est adorable.', 'The bouquet is flat. Somebody used it as a booster seat. It proves nothing, but it’s adorable.'] },
        guestbook: { title: ['Demande spéciale', 'Special request'], text: ['De la main de Gaston : « Cher DJ, un slow, SVP. 47 minutes. Sans refrain. » Souligné trois fois.', 'In Gaston’s handwriting: “Dear DJ, one slow song please. 47 minutes. No chorus.” Underlined three times.'] },
      },
      statements: {
        rosa: {
          claim: ['À 21 h 07, je coupais le gâteau, mon cœur. Comme une épouse parfaitement normale.', 'At 21:07 I was cutting the cake, sweetheart. Like a perfectly normal wife.'],
          breaker: 'cake',
          crack: ['Bon ! J’étais sur le parking, je répétais mon discours de DIVORCE ! Au cas où ! Le voiturier a tout écouté, il a même applaudi à 21 h 07 !', 'Fine! I was in the parking lot rehearsing my DIVORCE speech! Just in case! The valet heard it all, he even clapped at 21:07!'],
          clears: true,
          saw: ['Le petit DJ grinçait des dents pendant le slow. En rythme, d’accord, mais il grinçait.', 'The little DJ was grinding his teeth during the slow dance. On beat, sure, but grinding.'],
        },
        kipik: {
          claim: ['À 21 h 07, Kipik était aux toilettes ! Loin des platines ! Très loin ! Le mix tournait tout seul, frère !', 'At 21:07 Prickz was in the restroom! Far from the decks! Super far! The mix was running on its own, bro!'],
          breaker: 'turntable',
          crack: ['OK ! Kipik était aux platines ! Mais QUARANTE-SEPT MINUTES de slow ! Sans refrain ! Tu sais ce que ça fait à un artiste ?! Kipik voyait des ESCARGOTS !', 'OK! Prickz was at the decks! But a FORTY-SEVEN MINUTE slow song! No chorus! Do you know what that does to an artist?! Prickz was seeing SNAILS!'],
          clears: false,
          saw: ['Le traiteur a filé au photomaton avec quelqu’un de très… arrondi. Kipik dit ça, Kipik dit rien.', 'The caterer sneaked into the photo booth with someone very… rounded. Prickz is just saying.'],
        },
        fork: {
          claim: ['À 21 h 07, je n’avais pas quitté mon buffet. Seul. Digne. Vertical.', 'At 21:07 I had not left my buffet. Alone. Dignified. Vertical.'],
          breaker: 'photo',
          crack: ['Elle s’appelle Louise ! C’est une CUILLÈRE À SOUPE ! Nous étions dans le photomaton à 21 h 07, et je l’AIME ! Voilà ! Ma mère va fondre !', 'Her name is Louise! She is a SOUP SPOON! We were in the photo booth at 21:07 and I LOVE her! There! My mother will melt!'],
          clears: true,
          saw: ['J’ai croisé la mariée dehors. Elle parlait toute seule et disait « partage des biens ». Fort bien articulé, d’ailleurs.', 'I passed the bride outside. She was talking to herself, saying “division of assets”. Beautiful diction, I must say.'],
        },
      },
    },
    {
      id: 'pop_fork',
      culprit: 'fork',
      motive: 'fork_soup',
      story: [
        'Entrée : soupe. Plat : soupe. Dessert : soupe froide. Pour une fourchette, c’était une déclaration de guerre. Maître Fourchette a répondu d’un coup de poignet.',
        'Starter: soup. Main: soup. Dessert: cold soup. To a fork, that was a declaration of war. Sir Forkington replied with a flick of the wrist.',
      ],
      findings: {
        balloon: { title: ['Percé en hauteur', 'Popped up high'], text: ['Le trou est tout en haut, à 1 m 40 du sol. Même sur la pointe des pattes, un hérisson n’y arrive pas.', 'The hole is way up top, four and a half feet high. Even on tippy-paws, no hedgehog reaches that.'], pointsTo: ['rosa', 'fork'] },
        cake: { title: ['Menu plein de rage', 'Rage menu'], text: ['Le menu est planté dans le gâteau : « Soupe. Soupe. Re-soupe. » Quelqu’un a barré le mot « soupe » jusqu’à trouer le papier.', 'The menu is stuck in the cake: “Soup. Soup. More soup.” Somebody crossed out “soup” so hard the paper tore.'] },
        turntable: { title: ['Platines abandonnées', 'Abandoned decks'], text: ['Un mot sur les platines : « Je reviens, il y a un BALLON dans la salle. » L’encre tremble. Le casque traîne sous une table.', 'A note on the decks: “BRB, there’s a BALLOON in the room.” Shaky ink. The headphones are under a table.'] },
        photo: { title: ['Photos de célibataire', 'Singles photos'], text: ['De 21 h 05 à 21 h 10 : Rosa, seule, quatorze poses. Elle tient une pancarte « De nouveau disponible ».', 'From 21:05 to 21:10: Rosa, alone, fourteen poses. She’s holding a sign that says “Back on the market”.'] },
        bouquet: { title: ['Bouquet en plastique', 'Plastic bouquet'], text: ['Les fleurs sont en plastique. Comme le sourire de la moitié des invités.', 'The flowers are plastic. Like half the smiles in the room.'] },
        guestbook: { title: ['Message de 21 h 06', 'The 21:06 entry'], text: ['Écrit à 21 h 06, au bord de la piste, à l’encre et à la vinaigrette : « Ce mariage manque de tenue. Et de fourchettes. »', 'Written at 21:06, right by the dance floor, in ink and vinaigrette: “This wedding lacks class. And forks.”'] },
      },
      statements: {
        rosa: {
          claim: ['À 21 h 07, j’étais sagement à table, je finissais ma soupe. Je suis une femme simple, trésor.', 'At 21:07 I was sitting nicely at my table, finishing my soup. I’m a simple woman, honey.'],
          breaker: 'photo',
          crack: ['Je faisais des photos pour un site de RENCONTRES ! Pendant mon mariage ! Quatorze poses ! Tout est horodaté ! On n’est jamais trop prévoyante !', 'I was taking pictures for a DATING site! At my own wedding! Fourteen poses! All time-stamped! A girl has to plan ahead!'],
          clears: true,
          saw: ['Quand la soupe est arrivée, le traiteur a tremblé du manche. J’ai trouvé ça très intime.', 'When the soup came out, the caterer’s handle was shaking. I found it very intimate.'],
        },
        kipik: {
          claim: ['À 21 h 07, Kipik mettait le FEU derrière les platines ! Demande à la foule ! Enfin… demande au serveur !', 'At 21:07 Prickz was setting the decks ON FIRE! Ask the crowd! Well… ask the waiter!'],
          breaker: 'turntable',
          crack: ['Kipik a la PHOBIE DES BALLONS ! Voilà ! DJ de mariage, et il a peur des ballons ! Il était sous la table six, avec trois mamies qui lui tenaient la patte !', 'Prickz has a PHOBIA OF BALLOONS! There! A wedding DJ, scared of balloons! He was under table six with three grandmas holding his paw!'],
          clears: true,
          saw: ['De sous la table, Kipik a vu passer des chaussures très cirées, très vite, vers la piste.', 'From under the table, Prickz saw some very shiny shoes go by, very fast, toward the dance floor.'],
        },
        fork: {
          claim: ['À 21 h 07, je lustrais l’argenterie au cellier. Porte close. À l’autre bout du bâtiment.', 'At 21:07 I was polishing silver in the pantry. Door shut. At the far end of the building.'],
          breaker: 'guestbook',
          crack: ['Soit ! J’étais près de la piste ! Mais TROIS SERVICES DE SOUPE, monsieur ! TROIS ! On m’a demandé de rester « en décoration » ! MOI !', 'So be it! I was by the dance floor! But THREE COURSES OF SOUP! THREE! I was asked to stay on “as decoration”! ME!'],
          clears: false,
          saw: ['Le hérisson a hurlé en voyant le ballon, puis il a disparu sous une nappe. Sans même demander la permission.', 'The hedgehog shrieked at the sight of the balloon, then vanished under a tablecloth. Without so much as asking.'],
        },
      },
    },
  ],
};

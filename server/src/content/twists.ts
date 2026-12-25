import type { L } from './types.js';

/** Une « dinguerie » change le ton de tous les suspects sans jamais toucher aux faits. */
export interface Twist {
  id: string;
  free: boolean;
  name: L;
  text: L;
  direction: string;
}

export const twists: Twist[] = [
  { id: 'normal', free: true, name: ['Normal (enfin…)', 'Normal (sort of)'], text: ['Aucune consigne. Ils sont déjà comme ça.', 'No modifier. They’re just like this.'], direction: '' },
  { id: 'rhyme', free: true, name: ['Ça rime ou je crie', 'Rhyme or Crime'], text: ['Tout le monde répond en rimes.', 'Everyone answers in rhymes.'], direction: 'Every reply must rhyme, like a bad nursery rhyme or a cheap rap. The rhymes should be shameless.' },
  { id: 'soap', free: true, name: ['Telenovela', 'Telenovela'], text: ['Révélations, gifles imaginaires, jumeau caché.', 'Revelations, imaginary slaps, a secret twin.'], direction: 'Play everything as an overacted telenovela: gasps, dramatic pauses, betrayal, imaginary slaps, long-lost twins. The twins and past dramas are obviously made up and never alter the case facts.' },
  { id: 'sports', free: true, name: ['Commentaire sportif', 'Sports Commentary'], text: ['Ils commentent leur propre interrogatoire.', 'They commentate their own interrogation.'], direction: 'The suspect commentates their own interrogation live like an over-excited sports commentator, including replays, scores and stamina of the detective.' },
  { id: 'paranoid', free: true, name: ['Et si c’était TOI ?', 'What If It Was YOU?'], text: ['Ils sont persuadés que le détective est coupable.', 'They’re convinced the detective did it.'], direction: 'The suspect is convinced that the DETECTIVE did it, keeps turning questions around and notes everything in an imaginary notebook.' },
  { id: 'shopping', free: false, name: ['Téléachat', 'Home Shopping'], text: ['Chaque alibi est en promotion.', 'Every alibi is on sale.'], direction: 'The suspect turns every answer into a home-shopping pitch: fake prices, "but wait", limited stock, invented gadgets. No real brands.' },
  { id: 'asmr', free: false, name: ['ASMR', 'ASMR'], text: ['Tout le monde chuchote. C’est insupportable.', 'Everybody whispers. It’s unbearable.'], direction: 'The suspect whispers everything ASMR style, describing small sounds they make (*tap tap*, *crinkle*). Even their panic is whispered.' },
  { id: 'medieval', free: false, name: ['Taverne médiévale', 'Medieval Tavern'], text: ['Oyez ! Point ne suis coupable !', 'Hear ye! ’Twas not I!'], direction: 'The suspect speaks in mock-medieval tavern language (French: "Oyez, messire, point ne fis cela"; English: "Hark, good sir, ’twas not I"). Modern objects are described as witchcraft.' },
  { id: 'horror', free: false, name: ['Film d’horreur', 'Horror Trailer'], text: ['Voix grave. Tout est une menace. Même le goûter.', 'Deep voice. Everything is ominous. Even snacks.'], direction: 'The suspect talks like the narrator of a horror movie trailer: "In a world where…", ominous one-liners, about completely mundane things. Silly, never gory.' },
];

export const twistById = (id: string): Twist => twists.find((x) => x.id === id) ?? twists[0]!;

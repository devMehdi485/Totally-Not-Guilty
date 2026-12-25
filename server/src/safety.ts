import type { Lang } from './content/index.js';
import { fold } from './engine.js';

/**
 * Premier filtre, volontairement simple : contenu sexuel, haineux ou de détresse.
 * Le modèle a en plus ses propres consignes ; ce filtre évite de payer un appel pour rien
 * et protège aussi les réponses affichées pendant un live.
 */
const BLOCK = [
  // sexuel
  /\b(porn\w*|sexe\w*|sexuel\w*|sexy|sex|nude\w*|penis|vagin\w*|couille\w*|chatte|nichon\w*|boobs?|dick|cock|pussy|blowjob\w*|fellation|orgasm\w*|masturb\w*|hentai|pedo\w*)\b/,
  // haineux
  /\b(nigg\w*|negre\w*|bougnoul\w*|youpin\w*|feuj\w*|fagg?ot\w*|tapette\w*|pede\w*|gouine\w*|tranny|kike|chink|hitler|nazi\w*)\b/,
];
const DISTRESS = /\b(suicid\w*|me tuer|kill myself|kms|envie de mourir|want to die|self harm|mutil\w*)\b/;

/** Faux amis : « Who bit the Moon? » parle de « bite », et Carl Carotte a peur des râpes. */
const BLOCK_BY_LANG = { fr: /\b(bites?|viol|violer)\b/, en: /\brap(e|ed|es|ist|ing)\b/ };

export type Check = 'ok' | 'blocked' | 'distress';

export function check(text: string, lang: Lang): Check {
  const q = fold(text);
  if (DISTRESS.test(q)) return 'distress';
  if (BLOCK_BY_LANG[lang].test(q)) return 'blocked';
  return BLOCK.some((r) => r.test(q)) ? 'blocked' : 'ok';
}

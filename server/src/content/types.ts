/** Texte localisé : [français, anglais]. */
export type L = readonly [fr: string, en: string];
export type Lang = 'fr' | 'en';
export const t = (l: L, lang: Lang): string => (lang === 'fr' ? l[0] : l[1]);

export interface Motive {
  id: string;
  text: L;
}

/** Répliques écrites à la main : exemples de ton pour l'IA et moteur de secours. */
export interface Lines {
  deny: L[];
  victim: L[];
  others: Record<string, L>;
  insult: L;
  random: L[];
  smug: L[];
  scream: L;
  rant: L;
  innocent: L;
  escape: L;
}

export interface Suspect {
  id: string;
  name: L;
  role: L;
  bio: L;
  persona: string;
  voice: { pitch: number; rate: number; gender: 'f' | 'm' };
  motives: [Motive, Motive, Motive];
  lines: Lines;
}

export interface Finding {
  title: L;
  text: L;
  /** Suspects compatibles avec cet indice matériel. Absent : l'indice n'élimine personne. */
  pointsTo?: string[];
}

export interface Statement {
  /** Version officielle, donnée dès l'ouverture de l'interrogatoire. */
  claim: L;
  /** La seule preuve qui démonte cette version. */
  breaker: string;
  /** Ce que le suspect lâche une fois coincé. */
  crack: L;
  /** Vrai si la révélation met le suspect hors de cause. */
  clears: boolean;
  /** Ce qu'il a vu d'un autre suspect. Toujours vrai. */
  saw: L;
}

export interface Truth {
  id: string;
  culprit: string;
  motive: string;
  story: L;
  findings: Record<string, Finding>;
  statements: Record<string, Statement>;
}

export interface CaseFile {
  id: string;
  free: boolean;
  title: L;
  hook: L;
  place: L;
  time: string;
  victim: { name: L; state: L };
  flash: [L, L, L];
  suspects: [Suspect, Suspect, Suspect];
  hotspots: { id: string; name: L }[];
  truths: [Truth, Truth, Truth];
}

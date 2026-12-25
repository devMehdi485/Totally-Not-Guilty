import { randomInt } from 'node:crypto';
import { cases, getSuspect, getTruth, t, twistById, twists } from './content/index.js';
import type { CaseFile, Lang, Truth } from './content/index.js';

export const MAX_QUESTIONS = 12;
export const MISS_COST = 2;

export type Emotion = 'calm' | 'smug' | 'angry' | 'nervous' | 'panic' | 'sad' | 'happy';
export interface LogLine {
  who: 'detective' | 'suspect';
  text: string;
  emotion?: Emotion;
}
export interface SuspectState {
  opened: boolean;
  cracked: boolean;
  testified: boolean;
  stress: number;
  log: LogLine[];
}
export interface Verdict {
  accused: string;
  culprit: string;
  correct: boolean;
  motiveOk: boolean;
  evidenceOk: boolean;
  score: number;
  rank: 'S' | 'A' | 'B' | 'C' | 'D';
  xp: number;
  newTruth: boolean;
}
export interface GameState {
  questionsLeft: number;
  found: string[];
  suspects: Record<string, SuspectState>;
  /** Suite des MYTHO : vrai si réussi. Sert au rapport en emojis. */
  mythos: boolean[];
  /** Réaction attendue après un MYTHO ou un verdict, jouée par /react. */
  pending?: { suspectId: string; mode: 'crack' | 'smug' | 'verdict'; evidenceId?: string };
  verdict?: Verdict;
}
export interface Game {
  id: string;
  userId: string;
  caseId: string;
  truthId: string;
  twistId: string;
  lang: Lang;
  daily: string | null;
  state: GameState;
}

export class RuleError extends Error {
  constructor(public code: string, public status: 400 | 402 | 403 | 404 | 409 | 429 = 409) {
    super(code);
  }
}

export function newState(c: CaseFile): GameState {
  return {
    questionsLeft: MAX_QUESTIONS,
    found: [],
    mythos: [],
    suspects: Object.fromEntries(
      c.suspects.map((s) => [s.id, { opened: false, cracked: false, testified: false, stress: 10, log: [] }]),
    ),
  };
}

/** Vérité jamais trouvée trois fois sur quatre, sinon au hasard : la dernière n'est pas devinable par élimination. */
export function pickTruth(c: CaseFile, solved: string[], rnd: (n: number) => number = randomInt): Truth {
  const fresh = c.truths.filter((x) => !solved.includes(x.id));
  const pool = fresh.length && rnd(4) > 0 ? fresh : c.truths;
  return pool[rnd(pool.length)]!;
}

/** Même crime pour tout le monde un jour donné. */
export function dailyPick(day: string): { caseId: string; truthId: string; twistId: string } {
  let h = 2166136261;
  for (const ch of `tng:${day}`) h = Math.imul(h ^ ch.charCodeAt(0), 16777619) >>> 0;
  h = Math.imul(h ^ (h >>> 13), 0x5bd1e995) >>> 0;
  const free = cases.filter((c) => c.free);
  const c = free[h % free.length]!;
  const wild = twists.filter((x) => x.id !== 'normal');
  return { caseId: c.id, truthId: c.truths[(h >>> 8) % c.truths.length]!.id, twistId: wild[(h >>> 16) % wild.length]!.id };
}

const suspectState = (g: Game, id: string): SuspectState => {
  const s = Object.hasOwn(g.state.suspects, id) ? g.state.suspects[id] : undefined;
  if (!s) throw new RuleError('unknown_suspect', 404);
  return s;
};
const mustPlay = (g: Game) => {
  if (g.state.verdict) throw new RuleError('game_over');
};

export function search(g: Game, c: CaseFile, hotspot: string): void {
  mustPlay(g);
  if (!c.hotspots.some((h) => h.id === hotspot)) throw new RuleError('unknown_hotspot', 404);
  if (!g.state.found.includes(hotspot)) g.state.found.push(hotspot);
}

export function open(g: Game, c: CaseFile, suspectId: string): void {
  mustPlay(g);
  const s = suspectState(g, suspectId);
  if (s.opened) return;
  s.opened = true;
  const st = getTruth(c, g.truthId).statements[suspectId]!;
  s.log.push({ who: 'suspect', text: t(st.claim, g.lang), emotion: 'smug' });
}

/** Une question coûte 1. Renvoie vrai si le suspect doit livrer son témoignage maintenant. */
export function ask(g: Game, c: CaseFile, suspectId: string, text: string): { testify: boolean } {
  mustPlay(g);
  if (g.state.questionsLeft <= 0) throw new RuleError('no_questions');
  const s = suspectState(g, suspectId);
  open(g, c, suspectId);
  g.state.questionsLeft--;
  s.log.push({ who: 'detective', text });
  const asked = s.log.filter((l) => l.who === 'detective').length;
  const testify = !s.testified && (asked >= 3 || asksAboutOthers(c, suspectId, text));
  if (testify) s.testified = true;
  return { testify };
}

const WITNESS = /\b(vu|vue|vus|entendu|remarqu|croise|temoin|autres?|quelqu ?un|seen|saw|see|hear|heard|notice|witness|others?|someone|anyone|who else)/;
export const fold = (s: string) =>
  s.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/[’'œ-]/g, (m) => (m === 'œ' ? 'oe' : ' '));

export function asksAboutOthers(c: CaseFile, suspectId: string, text: string): boolean {
  const q = fold(text);
  if (WITNESS.test(q)) return true;
  return mentionedSuspect(c, suspectId, text) !== undefined;
}

/** Autre suspect cité dans la question, par son nom ou par ce qu'il est. */
export function mentionedSuspect(c: CaseFile, suspectId: string, text: string): string | undefined {
  const words = new Set(fold(text).split(/[^a-z0-9]+/));
  for (const o of c.suspects) {
    if (o.id === suspectId) continue;
    const names = [...o.name, ...o.role.map((r) => r.split('.')[0]!), ...o.role]
      .flatMap((n) => fold(n).split(/[^a-z0-9]+/))
      .filter((w) => w.length > 3 && !STOP.has(w));
    if (names.some((n) => words.has(n)) || ALIASES[o.id]?.some((a) => words.has(a))) return o.id;
  }
  return undefined;
}
const STOP = new Set(['tres', 'very', 'pour', 'vous', 'than', 'better', 'tout', 'dans', 'rien', 'nothing', 'terrible', 'mariage', 'wedding', 'victim', 'victime', 'heavy', 'beaucoup', 'note', 'trop', 'bien', 'gone', 'commandant', 'maitre', 'coach', 'vie', 'life', 'liar', 'ment', 'mal', 'three', 'trois', 'runs', 'rates', 'everything', 'cheeks', 'joues']);
const ALIASES: Record<string, string[]> = {
  rosa: ['cactus', 'mariee', 'bride'], kipik: ['dj', 'herisson', 'hedgehog'], fork: ['fourchette', 'fork', 'traiteur', 'caterer'],
  turbo: ['coach', 'hairdryer', 'turbo'], yetina: ['yeti'], carl: ['carotte', 'carrot', 'nez', 'nose'],
  solange: ['soleil', 'sun'], zblorg: ['alien', 'touriste', 'tourist'], bajoues: ['hamster', 'commandant', 'commander'],
  plumeone: ['pigeon', 'don'], mamie: ['mamie', 'granny', 'grandma', 'vieille'], fredo: ['frigo', 'fridge', 'fredo', 'freddy'],
};

/** Le cœur du jeu. Seule la preuve prévue par la vérité démonte le mensonge. */
export function challenge(g: Game, c: CaseFile, suspectId: string, evidenceId: string): boolean {
  mustPlay(g);
  const s = suspectState(g, suspectId);
  if (!s.opened) throw new RuleError('not_opened');
  if (s.cracked) throw new RuleError('already_cracked');
  if (!g.state.found.includes(evidenceId)) throw new RuleError('evidence_not_found', 400);
  if (g.state.questionsLeft <= 0) throw new RuleError('no_questions');
  const ok = getTruth(c, g.truthId).statements[suspectId]!.breaker === evidenceId;
  g.state.mythos.push(ok);
  if (ok) {
    s.cracked = true;
    s.stress = 100;
  } else {
    g.state.questionsLeft = Math.max(0, g.state.questionsLeft - MISS_COST);
    s.stress = Math.max(5, s.stress - 25);
  }
  g.state.pending = { suspectId, mode: ok ? 'crack' : 'smug', evidenceId };
  return ok;
}

export function accuse(g: Game, c: CaseFile, suspectId: string, motiveId: string, evidenceId: string, solved: string[]): Verdict {
  mustPlay(g);
  suspectState(g, suspectId);
  const truth = getTruth(c, g.truthId);
  const correct = truth.culprit === suspectId;
  const motiveOk = correct && truth.motive === motiveId;
  const evidenceOk = correct && truth.statements[truth.culprit]!.breaker === evidenceId;
  const hits = g.state.mythos.filter(Boolean).length;
  const misses = g.state.mythos.length - hits;
  const raw = correct
    ? 500 + (motiveOk ? 150 : 0) + (evidenceOk ? 150 : 0) + hits * 80 + g.state.questionsLeft * 10 - misses * 50
    : hits * 40;
  const score = Math.max(correct ? 300 : 0, raw);
  const rank = !correct ? 'D' : score >= 950 ? 'S' : score >= 800 ? 'A' : score >= 620 ? 'B' : 'C';
  const newTruth = correct && !solved.includes(truth.id);
  const v: Verdict = {
    accused: suspectId, culprit: truth.culprit, correct, motiveOk, evidenceOk, score, rank, newTruth,
    xp: Math.round(score / 10) + (newTruth ? 50 : 0) + 10,
  };
  g.state.verdict = v;
  g.state.pending = { suspectId, mode: 'verdict' };
  return v;
}

/** Rapport à partager. Ne révèle jamais le coupable. */
export function emojiReport(g: Game, c: CaseFile, url: string): string {
  const v = g.state.verdict!;
  const fr = g.lang === 'fr';
  const mark = (b: boolean) => (b ? '🟩' : '🟥');
  const lies = g.state.mythos.map((m) => (m ? '🤥💥' : '🤥💨')).join(' ') || '🤥 0';
  return [
    `👀 TOTALLY NOT GUILTY${g.daily ? ` · ${fr ? 'Crime du jour' : 'Daily Crime'} ${g.daily}` : ''}`,
    `${t(c.title, g.lang)} · ${fr ? 'Rang' : 'Rank'} ${v.rank}`,
    `${mark(v.correct)} ${fr ? 'coupable' : 'culprit'} ${mark(v.motiveOk)} ${fr ? 'mobile' : 'motive'} ${mark(v.evidenceOk)} ${fr ? 'preuve' : 'evidence'}`,
    lies,
    url,
  ].join('\n');
}

/** Tout ce que le client a le droit de savoir. Le coupable n'apparaît qu'après le verdict. */
export function publicGame(g: Game, c: CaseFile, url: string) {
  const truth = getTruth(c, g.truthId);
  const L = g.lang;
  const twist = twistById(g.twistId);
  const v = g.state.verdict;
  return {
    id: g.id,
    caseId: g.caseId,
    lang: L,
    daily: g.daily,
    twist: { id: twist.id, name: t(twist.name, L), text: t(twist.text, L) },
    questionsLeft: g.state.questionsLeft,
    maxQuestions: MAX_QUESTIONS,
    mythos: g.state.mythos,
    found: g.state.found.map((h) => {
      const f = truth.findings[h]!;
      return { id: h, name: t(c.hotspots.find((x) => x.id === h)!.name, L), title: t(f.title, L), text: t(f.text, L) };
    }),
    suspects: c.suspects.map((s) => {
      const st = g.state.suspects[s.id]!;
      const f = truth.statements[s.id]!;
      return {
        id: s.id, opened: st.opened, cracked: st.cracked, stress: st.stress, log: st.log,
        claim: st.opened ? t(f.claim, L) : null,
        crack: st.cracked ? t(f.crack, L) : null,
        cleared: st.cracked && f.clears,
        saw: st.testified ? t(f.saw, L) : null,
      };
    }),
    verdict: v
      ? {
          ...v,
          motive: t(getSuspect(c, truth.culprit)!.motives.find((m) => m.id === truth.motive)!.text, L),
          evidence: truth.statements[truth.culprit]!.breaker,
          story: t(truth.story, L),
          escape: v.correct ? null : t(getSuspect(c, truth.culprit)!.lines.escape, L),
          report: emojiReport(g, c, url),
        }
      : null,
  };
}

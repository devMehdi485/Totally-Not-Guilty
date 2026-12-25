import { cereal } from './cereal.js';
import { moon } from './moon.js';
import { pop } from './pop.js';
import { sauna } from './sauna.js';
import type { CaseFile, Suspect, Truth } from './types.js';

export * from './types.js';
export * from './twists.js';

export const cases: CaseFile[] = [pop, sauna, moon, cereal];

export function getCase(id: string): CaseFile | undefined {
  return cases.find((c) => c.id === id);
}
export function getTruth(c: CaseFile, id: string): Truth {
  const x = c.truths.find((y) => y.id === id);
  if (!x) throw new Error(`Vérité inconnue : ${id}`);
  return x;
}
export function getSuspect(c: CaseFile, id: string): Suspect | undefined {
  return c.suspects.find((s) => s.id === id);
}

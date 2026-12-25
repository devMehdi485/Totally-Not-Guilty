import assert from 'node:assert/strict';
import { test } from 'node:test';
import { cases, twists } from '../src/content/index.js';
import type { L } from '../src/content/index.js';
import { check } from '../src/safety.js';

const all = (x: unknown, path = ''): [string, L][] => {
  if (Array.isArray(x)) {
    if (x.length === 2 && x.every((y) => typeof y === 'string')) return [[path, x as unknown as L]];
    return x.flatMap((y, i) => all(y, `${path}[${i}]`));
  }
  if (x && typeof x === 'object') return Object.entries(x).flatMap(([k, v]) => (k === 'pointsTo' ? [] : all(v, `${path}.${k}`)));
  return [];
};

for (const c of cases) {
  const ids = c.suspects.map((s) => s.id);

  test(`${c.id} : trois suspects, trois vérités, chacun coupable une fois`, () => {
    assert.equal(new Set(ids).size, 3);
    assert.deepEqual(c.truths.map((x) => x.culprit).sort(), [...ids].sort());
    assert.equal(c.hotspots.length, 6);
    for (const s of c.suspects) assert.deepEqual(Object.keys(s.lines.others).sort(), ids.filter((i) => i !== s.id).sort());
  });

  for (const tr of c.truths) {
    test(`${tr.id} : l'enquête est résoluble et jamais triviale`, () => {
      const spots = c.hotspots.map((h) => h.id);
      assert.deepEqual(Object.keys(tr.findings).sort(), [...spots].sort(), 'une trouvaille par objet');
      assert.deepEqual(Object.keys(tr.statements).sort(), [...ids].sort());

      // La scène seule laisse exactement deux suspects, dont le coupable.
      const left = Object.values(tr.findings).reduce((acc, f) => (f.pointsTo ? acc.filter((i) => f.pointsTo!.includes(i)) : acc), ids);
      assert.equal(left.length, 2, `la scène devrait laisser 2 suspects, reste : ${left}`);
      assert.ok(left.includes(tr.culprit));

      // Chaque mensonge a sa preuve, et une preuve ne sert qu'à un mensonge.
      const breakers = ids.map((i) => tr.statements[i]!.breaker);
      assert.equal(new Set(breakers).size, 3);
      for (const b of breakers) assert.ok(spots.includes(b));

      // Craquer innocente les innocents, jamais le coupable.
      for (const i of ids) assert.equal(tr.statements[i]!.clears, i !== tr.culprit, `${i}.clears`);

      const culprit = c.suspects.find((s) => s.id === tr.culprit)!;
      assert.ok(culprit.motives.some((m) => m.id === tr.motive), 'le mobile appartient au coupable');
    });
  }

  test(`${c.id} : textes complets, courts et propres dans les deux langues`, () => {
    for (const [path, l] of all(c)) {
      for (const [i, lang] of (['fr', 'en'] as const).entries()) {
        const s = l[i]!;
        assert.ok(s.trim().length > 0, `${path} vide (${lang})`);
        assert.ok(s.length <= 300, `${path} trop long (${s.length})`);
        assert.equal(check(s, lang), 'ok', `${path} bloqué par le filtre : ${s}`);
      }
    }
  });
}

test('chaque dinguerie payante ou gratuite a une consigne, sauf la normale', () => {
  assert.equal(new Set(twists.map((x) => x.id)).size, twists.length);
  for (const x of twists) assert.equal(x.direction === '', x.id === 'normal');
});

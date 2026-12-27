import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import test from 'node:test';
import { Box3, MeshBasicMaterial, Group } from 'three';
import { Shapes } from './shapes.js';
import { signLines, things } from './things.js';

const stories = new URL('../../lib/features/games/moscow/', import.meta.url);
const read = (path) => readFileSync(new URL(path, stories), 'utf8');

test('every object of the errands has a model, and every model an object', () => {
  const [, names] = read('stories.dart').match(/enum Thing \{([^}]*)\}/);
  assert.deepEqual(
    Object.keys(things).sort(),
    names
      .split(',')
      .map((s) => s.trim())
      .filter(Boolean)
      .sort(),
  );
});

test('an object stands on the pavement and is neither lost on it nor taller than its label', () => {
  const material = new MeshBasicMaterial();
  for (const [name, draw] of Object.entries(things)) {
    const root = new Group(),
      s = new Shapes(material);
    draw(s);
    s.create(root, false);
    const { min, max } = new Box3().setFromObject(root);
    assert.ok(min.y > -0.06 && min.y < 0.12, `${name} starts at ${min.y}`);
    assert.ok(max.y > 0.42 && max.y < 1.4, `${name} is ${max.y} high`);
    assert.ok(max.x - min.x > 0.3 && max.x - min.x < 0.95, `${name} is ${max.x - min.x} wide`);
  }
});

test('a street sign is cut between words into lines that fit', () => {
  assert.deepEqual(signLines('ЗАПАСНОЙ ВЫХОД'), ['ЗАПАСНОЙ ВЫХОД']);
  assert.deepEqual(signLines('КАССА ЗАКРЫТА ДО ПЯТИ'), ['КАССА ЗАКРЫТА', 'ДО ПЯТИ']);
  const districts = [
    'iskra',
    'etangs',
    'marche',
    'brique',
    'orbite',
    'gare',
    'foire',
    'sokolniki',
    'quai',
  ];
  let signs = 0;
  for (const district of districts) {
    for (const [, , text] of read(`stories/${district}.dart`).matchAll(
      /Errand\.read\(\s*'([^']*)',\s*'([^']*)'/g,
    )) {
      signs++;
      const lines = signLines(text);
      assert.ok(lines.length <= 4, text);
      assert.ok(
        lines.every((line) => line.length <= 18),
        text,
      );
    }
  }
  assert.ok(signs > 25, `${signs} signs read`);
});

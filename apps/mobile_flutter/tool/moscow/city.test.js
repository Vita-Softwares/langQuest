import assert from 'node:assert/strict';
import test from 'node:test';
import { DirectionalLight, HemisphereLight, MeshBasicMaterial, Scene } from 'three';

// The scene draws its signs and sky on canvases. Node has none, and this test
// only asks that everything can be built, so every drawing call is ignored.
const ignore = new Proxy(function () {}, {
  get: (_, key) => (key === Symbol.toPrimitive ? () => 0 : ignore),
  set: () => true,
  apply: () => ignore,
});
globalThis.document ??= {
  createElement: () => ({ width: 0, height: 0, getContext: () => ignore }),
};
const { buildCity, clearCity } = await import('./city.js');

// What Dart sends for a street, with nothing in particular going on.
const street = {
  zone: 0,
  inside: false,
  light: 0,
  weather: 0,
  festival: 0,
  shops: [0, 0, 0],
  services: [],
  signs: ['', '', ''],
  latin: false,
  decor: 0,
  time: 1,
  item: '',
  text: '',
  goal: null,
};
function build(state) {
  const scene = new Scene(),
    lamp = () => new DirectionalLight();
  const city = buildCity(
    scene,
    new MeshBasicMaterial(),
    new MeshBasicMaterial(),
    lamp(),
    new HemisphereLight(),
    lamp(),
    state,
  );
  const player = { position: { x: 0, y: 0, z: 0 } };
  city.animate(state, 0, 0, 0, 4, () => false, player, null);
  return { scene, city };
}

// A district that cannot be built leaves the learner on the flat street drawn
// by Flutter, for the whole visit and without a word: a single misnamed
// constant in the café of the first district was enough.
test('every district can be built, by day and by night, in both alphabets, indoors and out', () => {
  for (let zone = 0; zone < 9; zone++)
    for (const change of [
      {},
      { latin: true, light: 2, weather: 2 },
      {
        light: 1,
        weather: 1,
        festival: 1,
        shops: [1, 2, 3],
        signs: ['ЧАЙ', 'ГЛИНА', 'ВОЛНА'],
        decor: 3,
      },
      { inside: true },
    ]) {
      const state = { ...street, zone, ...change };
      let built;
      assert.doesNotThrow(
        () => (built = build(state)),
        `district ${zone} ${JSON.stringify(change)}`,
      );
      assert.ok(built.city.root.children.length > 0, `district ${zone} is empty`);
      clearCity(built.city);
    }
});

test('an errand shows its object or its sign, and changes it without rebuilding the street', () => {
  const { city } = build({ ...street, zone: 1 });
  const player = { position: { x: 0, y: 0, z: 0 } },
    before = new Set(city.root.children);
  const look = (change) => {
    city.animate({ ...street, zone: 1, ...change }, 0, 0, 0, 4, () => false, player, null);
    return city.root.children.filter((child) => !before.has(child));
  };
  const [ball, ...others] = look({ item: 'ball', goal: [2.3, 1.9] });
  assert.ok(ball?.visible);
  assert.equal(others.length, 0);
  assert.deepEqual([ball.position.x, ball.position.z], [2.3, -1.9]);

  const [sign, ...rest] = look({ text: 'ВХОД ВО ДВОР', goal: [2.3, 1.9] });
  assert.ok(sign?.visible);
  assert.notEqual(sign, ball);
  assert.equal(rest.length, 0, 'the ball is gone');
  assert.equal(sign.position.y, 0, 'a sign is planted');

  assert.equal(
    look({}).filter((child) => child.visible).length,
    0,
    'nothing is left once it is done',
  );
});

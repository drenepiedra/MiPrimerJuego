// Arquero del Campo: casco de hierro, embozo azul, peto de cuero y arco largo.
// Pixel art a 96x68, guardado a x2. node tools/pixel/arquero.js y build_sprite_frames.gd
const { Cel, hex, lerp, add, frame, joint, reach, step, sheet } = require("./lib.js");

const C = {
  o: hex("#130f14"), k: hex("#1e1a22"), K: hex("#322c38"), j: hex("#4a4350"),
  h: hex("#4c4a50"), H: hex("#75727a"), I: hex("#9f9ca0"), J: hex("#cbc8c6"),
  b: hex("#16324f"), B: hex("#1f527f"), A: hex("#3a7db0"),
  s: hex("#b9754f"), S: hex("#eeb27c"), Z: hex("#ffd9a4"),
  l: hex("#3f2a1e"), L: hex("#67432b"), M: hex("#8f5c34"), N: hex("#b57c44"),
  f: hex("#9b948f"), F: hex("#e6e1da"), w: hex("#8a5a22"), W: hex("#c18a34"), V: hex("#d9a648"),
};
const HOT = hex("#7fc4e8");
const BLACK = [C.k, C.K, C.j], GLOVE = [C.l, C.L, C.M], WOOD = [C.w, C.W, C.V];

const HEAD = [
  "...hHHHHh...",
  "..hHIIIHHh..",
  ".hHIJIHHHHh.",
  ".hHIIHHHHHh.",
  ".hHHHHHHHHHh",
  ".hhhhhhIHhhh",
  ".hHhkkkIHkk.",
  ".hHsSkSIHk..",
  ".hbsSSSSZS..",
  ".bBBsSSsS...",
  ".bBABbbbBb..",
  "bBBAABBBBb..",
  ".bBBBAABb...",
  "..bbBBBb....",
];
const DOWN = HEAD.map((r, j) => (j === 7 ? ".hHsssSIHs.." : r)); // ojos cerrados
const QUIVER = [
  "..fF..Ff.",
  "fFFfFFFf.",
  "FfFFfFFFf",
  ".FFfFfFF.",
  "..flLlf..",
  "..lLMLl..",
  "...lLMLl.",
  "...lLMLl.",
  "....lLLl.",
];
const TORSO = [
  "..lLLMMLLl...",
  ".lkLMMNNMLl..",
  ".lkkLMNNMMl..",
  ".lLkkMMNMMl..",
  ".lLMkkHMMLl..",
  "..lLMkkMMLl..",
  "..lLLMkkLl...",
  "..lLMMLkkl...",
  "..kkkkkkkk...",
  "..kkkVWkkk...",
  ".bBBbbbBBBb..",
  ".bBABbbBABb..",
  "bBBBb.bBBABb.",
  ".bbb...bbbb..",
];
const PAD = [
  "..hHHh..",
  ".hHIIHh.",
  "hHIJIIHh",
  "hHIIIHHh",
  "hhHHHHh.",
  ".hHIIHh.",
  "..hhhh..",
];
const KNEE = [".hHh.", "hHIIh", "hHIHh", ".hHh."];
const BOOT = [
  "lMMMMLl..",
  "lLMNMMLl.",
  ".lLLLLl..",
  "..lLLl...",
  "..lLMLl..",
  ".lLMMNMLl",
  "lLLLLLLLl",
];
const HAND = [".lLl.", "lLMMl", "lLMLl", ".lll."];

const pose = (o = {}) => ({
  hip: [0, -19], lean: 0, head: [0, 0], ff: [9, 0], fb: [-9, 0], grip: [11, -17], ang: 68, hand: [-12, -18],
  pull: -1, arrow: false, ph: 0, wind: 0, ko: false, walk: false, burn: 0, ...o,
});

function poses() {
  const out = [];
  for (let i = 0; i < 4; i++) { // 0-3 reposo
    const b = [0, 0, 1, 1][i];
    out.push(pose({ hip: [0, -19 + b], head: [0, i === 1 ? 1 : 0], grip: [11, -17 + b], hand: [-12, -18 + b], ph: i / 4 }));
  }
  for (let i = 0; i < 6; i++) { // 4-9 anda
    const u = i / 6, b = Math.round(Math.cos(u * 4 * Math.PI));
    out.push(pose({ walk: true, hip: [0, -19 + (b > 0 ? 1 : 0)], lean: 3, ff: step(u, 9, 4), fb: step(u + 0.5, 9, 4), grip: [12, -17 + b], ang: 72, hand: [Math.round(-9 - 3 * Math.cos(2 * Math.PI * u)), -18], ph: u, wind: 1 }));
  }
  const firm = { ff: [11, 0], fb: [-10, 0], hip: [-1, -18] };
  out.push(pose({ ...firm, grip: [12, -19], ang: 50, hand: [-9, -39] })); // 10 saca la flecha
  out.push(pose({ ...firm, grip: [15, -26], ang: 14, pull: 5, arrow: true }));
  out.push(pose({ ...firm, lean: -1, grip: [16, -29], ang: 0, pull: 13, arrow: true, ph: 0.1 }));
  out.push(pose({ ...firm, lean: -1, grip: [16, -29], ang: 0, pull: 19, arrow: true, ph: 0.2 }));
  out.push(pose({ ...firm, lean: -1, grip: [17, -29], ang: 0, hand: [-9, -31], ph: 0.4, wind: 0.6 })); // 14-15 suelta
  out.push(pose({ ...firm, grip: [16, -27], ang: 14, hand: [-10, -27], ph: 0.6 }));
  out.push(pose({ hip: [-2, -19], lean: -4, head: [-1, 1], grip: [10, -20], ang: 40, hand: [-14, -25], ko: true, wind: -1 })); // 16 golpe
  out.push(pose({ hip: [-1, -14], lean: 2, head: [1, 2], ff: [9, 0], fb: [-12, 0], grip: [14, -9], ang: 80, hand: [-9, -10], ko: true })); // 17-21 cae
  for (const k of [0, 0.3, 0.55, 0.8]) out.push(pose({ hip: [-1, -10], lean: 6, head: [3, 4], ff: [9, 0], fb: [-13, 0], grip: [16, -5], ang: 84, hand: [4, -6], ko: true, burn: k }));
  return out;
}

function leg(c, from, foot, side) {
  const an = add(foot, [0, -6]), kn = joint(from, an, 8, 7.5, side);
  c.limb(from, kn, 3.4, 2.8, BLACK);
  c.limb(kn, an, 2.6, 2.4, BLACK);
  c.stamp(BOOT, C, foot[0] - (side < 0 ? 4 : 5), foot[1] - 7, { flip: side > 0 });
  c.stamp(KNEE, C, kn[0] - 2.5, kn[1] - 2);
}

function arm(c, from, hand) {
  const to = reach(from, hand, 16.5), e = joint(from, to, 8.5, 8.5, 1);
  c.limb(from, e, 2.7, 2.3, BLACK);
  c.limb(e, to, 2.2, 1.8, BLACK);
  c.limb([lerp(e[0], to[0], 0.5), lerp(e[1], to[1], 0.5)], to, 2.7, 1.9, GLOVE);
  c.stamp(HAND, C, to[0] - 2.5, to[1] - 2);
}

// Arco rigido: la vara es siempre la misma curva; solo la cuerda va a la mano.
function bow(c, p, hand) {
  const f = frame({ o: p.grip, ang: p.ang }), at = (v) => [1.6 - 8.5 * v * v + (Math.abs(v) > 0.86 ? (Math.abs(v) - 0.86) * 18 : 0), v * 18];
  const top = f.out([-6, -17]), low = f.out([-6, 17]), nock = p.pull >= 0 ? hand : null;
  for (const [a, b] of nock ? [[top, nock], [low, nock]] : [[top, low]]) c.line1(a, b, C.F);
  c.begin();
  for (let i = 0; i <= 90; i++) {
    const v = i / 45 - 1, q = f.out(at(v)), col = Math.abs(v) < 0.14 ? C.l : Math.abs(v) > 0.92 ? C.V : Math.abs(v) > 0.5 ? C.W : C.w;
    c.set(q[0], q[1], col);
    if (Math.abs(v) < 0.9) { const r = f.out(add(at(v), [-1, 0])); c.set(r[0], r[1], Math.abs(v) < 0.14 ? C.L : C.V); }
  }
  c.end(C.o);
  if (p.arrow) {
    const tip = f.out([7, 0]);
    c.line1(nock, tip, C.V);
    c.line1(f.out([5, -1]), f.out([9, 0]), C.J); c.line1(f.out([5, 1]), f.out([9, 0]), C.J);
    c.line1(nock, add(nock, [2, 0]), C.F);
  }
}

function draw(c, p) {
  const [hx, hy] = p.hip, sh = [hx + p.lean, hy - 11], f = frame({ o: p.grip, ang: p.ang });
  const hand = p.pull >= 0 ? f.out([-p.pull, 0]) : p.hand;
  c.stamp(QUIVER, C, sh[0] - 12, sh[1] - 8);
  arm(c, add(sh, [-4, 1]), hand);
  leg(c, [hx - 3, hy + 1], p.fb, p.walk ? -1 : 1);
  leg(c, [hx + 3, hy + 1], p.ff, -1);
  c.stamp(TORSO, C, hx - 6, hy - 11, { shear: p.lean });
  const s = Math.round(Math.sin(2 * Math.PI * p.ph));
  if (p.wind) c.limb(add(sh, [-5, 0]), add(sh, [-10 - 3 * p.wind, 5 + s - Math.abs(p.wind)]), 1.6, 0.8, [C.b, C.B, C.A]);
  c.stamp(p.ko ? DOWN : HEAD, C, sh[0] - 5 + p.head[0], sh[1] - 13 + p.head[1]);
  bow(c, p, hand);
  if (p.pull >= 0) c.stamp(HAND, C, hand[0] - 2.5, hand[1] - 2);
  arm(c, add(sh, [5, 2]), p.grip);
  c.stamp(PAD, C, sh[0] + 1, sh[1] - 1);
  c.outline();
  if (p.burn) c.dissolve(p.burn, HOT);
}

module.exports = { poses, draw };
if (require.main === module) sheet(process.argv[2] || "assets/enemies/campo/arquero.png", poses(), 6, () => new Cel(96, 68, 48, 60, C.o), draw);

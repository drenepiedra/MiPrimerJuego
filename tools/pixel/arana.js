// Araña del Bosque de Seda: vientre con marca de calavera, ojos en racimo y ocho
// patas que se apoyan por turnos. Pixel art a 60x40, guardado a x2.
// node tools/pixel/arana.js y build_zone_frames.gd
const { Cel, hex, lerp, add, joint, step, sheet } = require("./lib.js");

const C = {
  o: hex("#110a18"), k: hex("#1e1430"), K: hex("#35224e"), L: hex("#573a78"), M: hex("#8460a4"), N: hex("#b796d0"),
  r: hex("#7a1830"), R: hex("#cc2e3e"), S: hex("#ff7a5a"), w: hex("#b8a894"), W: hex("#f6eed8"), y: hex("#ffe680"),
};
const ABDOMEN = [
  "......kkkkk.......",
  "....kKLLLLKKk.....",
  "...KLLMMMLLLKk....",
  "..KLMMNNMMRRLKk...",
  ".kLLMNNMRRRRRRKk..",
  ".KLMMNMRSRRRRRRKk.",
  ".KLMMMLRkkRRkkRKk.",
  "kKLLMMLRkkRRkkRKk.",
  "kKLLLLLRRRkkRRRKk.",
  "wKKLLLLLRkRRkRKKk.",
  "WwKKLLLLLRkRkKKk..",
  ".WwkKKLLLKKKKkk...",
  "..w.kkKKKKKkk.....",
  "......kkkkk.......",
];
const HEAD = [
  "...kkKKk.....",
  ".kKLLMMLKk...",
  "kKLMMNMMRKk..",
  "KLLMMLLRyRRk.",
  "KLLLLLRyRRyR.",
  "kKLLLKKRRyRRk",
  ".kKKLKKkRRRk.",
  "..kkKKKkkkkk.",
];
const FANGS = ["wWw.wWw", ".Ww..Ww", ".W....W"], WIDE = ["wWw..wWw", "wW....Ww", "W......W", "W......W"];

const pose = (o = {}) => ({ x: 0, y: 0, lean: 0, walk: -1, spread: 1, curl: 0, lift: 0, open: false, eyes: 1, ph: 0, burn: 0, ...o });

function poses() {
  const out = [];
  for (let i = 0; i < 4; i++) out.push(pose({ y: [0, 0, 1, 1][i], ph: i / 4, open: i === 2 })); // 0-3
  for (let i = 0; i < 8; i++) out.push(pose({ y: -1 + (i % 4 < 2 ? 0 : 1), walk: i / 8, ph: i / 8 })); // 4-11
  out.push(pose({ x: -1, y: 2, lean: -2, spread: 1.06, open: true })); // 12-13 se encoge
  out.push(pose({ x: -3, y: 3, lean: -4, spread: 1.1, open: true, eyes: 2 }));
  out.push(pose({ x: 3, y: -4, lean: -5, spread: 0.9, lift: 6, open: true, eyes: 2 })); // 14-15 salto
  out.push(pose({ x: 3, y: -3, lean: 2, spread: 1.05, lift: 3, open: true, eyes: 2 }));
  out.push(pose({ x: -3, y: -1, lean: -3, spread: 0.94, open: true, eyes: 0 })); // 16
  [0, 0, 0.2, 0.4, 0.6, 0.8].forEach((k, i) => out.push(pose({ y: [3, 5, 5, 5, 5, 5][i], curl: [0.5, 1, 1, 1, 1, 1][i], eyes: 0, burn: k }))); // 17-22
  return out;
}

const FEET = [[22, 26], [11, 15], [-8, -3], [-24, -19]]; // cerca, lejos

function leg(c, p, i, near) {
  const hip = [p.x + 5 - i * 2.6, -12 + p.y];
  let f = [FEET[i][near ? 0 : 1] * p.spread + p.x * 0.4, near ? 0 : -4];
  if (p.walk >= 0) f = add(f, step(p.walk + (i % 2) * 0.5 + (near ? 0 : 0.5), 4, 4));
  if (p.lift) f = add(f, [-p.lift * 0.6 * Math.sign(f[0]) * (i < 2 ? -0.5 : 1), -p.lift]);
  if (p.curl) f = [lerp(f[0], hip[0] + (i < 2 ? 4 : -4), p.curl), lerp(f[1], hip[1] + 3, p.curl)];
  const out = Math.sign(f[0] - hip[0]) || 1;
  // Las de los extremos asoman la rodilla por fuera del cuerpo; las otras salen por debajo.
  const wide = i === 0 || i === 3;
  const kn = p.curl > 0.7 ? add(hip, [out * 9, 2 - i]) : [f[0] + (wide ? -out * 3 : out * 1.5), hip[1] + (wide ? -5 : 1) + (near ? 0 : -2) - p.lift * 0.3];
  const ramp = near ? [C.K, C.L, C.M] : [C.k, C.k, C.K];
  const sep = near ? C.o : C.o;
  c.limb(hip, kn, 1.7, 1.4, ramp, { sep });
  c.limb(kn, f, 1.4, 0.7, ramp, { sep, pat: (s) => (s > Math.hypot(f[0] - kn[0], f[1] - kn[1]) - 4 ? (near ? C.R : C.r) : null) });
  c.set(kn[0], kn[1] - 1, near ? C.S : C.r); c.set(kn[0], kn[1], near ? C.R : C.r);
}

function draw(c, p) {
  const y = -15 + p.y;
  for (let i = 0; i < 4; i++) leg(c, p, i, false);
  for (let i = 3; i >= 0; i--) leg(c, p, i, true);
  c.stamp(ABDOMEN, C, p.x - 18, y - 8 + Math.round(p.lean * -0.5) + (p.ph > 0.4 && p.ph < 0.9 ? 1 : 0));
  const H = [p.x + 1, y - 2 + Math.round(p.lean * 0.6)];
  c.stamp(p.open ? WIDE : FANGS, C, H[0] + (p.open ? 5 : 6), H[1] + 7);
  const eyes = p.eyes === 0 ? { ...C, y: C.r } : p.eyes === 2 ? { ...C, y: C.W, r: C.R } : C;
  c.stamp(HEAD, eyes, H[0], H[1]);
  c.outline();
  if (p.burn) c.dissolve(p.burn, C.N);
}

module.exports = { poses, draw };
if (require.main === module) sheet(process.argv[2] || "assets/enemies/zonas/arana.png", poses(), 8, () => new Cel(60, 40, 31, 33, C.o), draw);

// Madre de Seda, jefa del Bosque: dama de kimono rojo y seis ojos sobre un cuerpo de
// araña con una calavera en el vientre. Pixel art a 176x144, guardado a x2.
// node tools/pixel/madre_seda.js y build_zone_frames.gd
const { Cel, hex, lerp, add, joint, reach, step, sheet } = require("./lib.js");

const C = {
  o: hex("#100916"), k: hex("#1a1226"), K: hex("#2f2140"), L: hex("#4d3764"), M: hex("#76578e"),
  a: hex("#241738"), A: hex("#432c60"), B: hex("#664688"), D: hex("#9470b2"), E: hex("#c6a6da"),
  r: hex("#5a1230"), R: hex("#97203a"), S: hex("#cc3a44"), T: hex("#ee6a56"),
  w: hex("#b9a3b0"), W: hex("#eadfe0"), X: hex("#fffaf4"), y: hex("#ff3b46"),
  g: hex("#94601e"), G: hex("#d99c36"), H: hex("#ffe28a"), h: hex("#ff5a5a"), n: hex("#26304e"), N: hex("#46628c"),
  b: hex("#a89880"), t: hex("#cfe0e4"),
};
const NEAR = [C.A, C.B, C.D], FAR = [C.a, C.a, C.A], RED = [C.R, C.S, C.T], RED_B = [C.r, C.R, C.S];

const HEAD = [
  "....h...h...h...h......",
  ".....G..G..G..G........",
  "..h...G.G.G.G...h......",
  "...GG..kGGGk..GG.......",
  ".....GkKKLKKkG.........",
  "......kKLMKKKk.........",
  ".....kKLMKKKKKk........",
  "....kkGHGGHGGHkk.......",
  "...kKKLLKKKKKKKKk......",
  "..kKKLMKKKKKKKKKKk.....",
  "..kKLMKKkwWWWWkKKk.....",
  ".kKKLKKkWWXXXWWWkKk....",
  ".kKLKKkWWXyXXyXWWkk....",
  ".kKLKKkWXXXXXXXXWk.....",
  ".kKLKKkWkkkXXkkkk......",
  ".kKLKKkWXyyXXXyyW......",
  ".kKKLKkwWXXXXXXXW......",
  ".kKKLKkwWyXXXXyXw......",
  "..kKLKKkwWXXSSXw.......",
  "..kKKLKkkwWXXXw........",
  "..kKKLKKk.wWWw.........",
  "...kKKLKKk.............",
  "...kKKKLKk.............",
];
const TORSO = [
  "....rRRSWWWWSSr.....",
  "..rRRSSTWwwWTSSRr...",
  ".rRRSSTTTWWTTSSSRr..",
  ".rRSSTTTTWTTSSSSRr..",
  ".rRSSSTTWWTTSSSSSr..",
  ".rRRSSSTWTTSSSSRr...",
  "..rRRSSWWTSSSSRr....",
  "..rRRSSWTSSSSSRr....",
  "...rRRSSSSSSRRr.....",
  "...gggggggggggg.....",
  "...gGGHHGGGHHGg.....",
  "...gnnnnGGnnnng.....",
  "...gnNNGHHGNNng.....",
  "...gnnnnGGnnnng.....",
  "...gGGHHGGGHHGg.....",
  "...gggggggggggg.....",
];
const SKIRT = [
  "......rRSSTTSSSSSRr.........",
  ".....rRSSTTSSSSSSSRr........",
  "....rRRSSTTSSSSSSSSRr.......",
  "....rRSSTTSSSWWSSSSSRr......",
  "...rRSSTTSSSWHWWSSSSSRr.....",
  "...rRSSTTSSSSWWSSSTSSSRr....",
  "..rRRSTTSSSSSSSSSSTTSSSRr...",
  "..rRSSTTSSSSSSSSSSSTTSSSRr..",
  ".rRRSTTSSRSSSSSWWSSSTTSSRr..",
  ".rRSSTTSSRSSSSWHWWSSSTSSSRr.",
  ".rRSTTSSSRRSSSSWWSSRSSTSSRr.",
  "rRRSTTSSRRrSSSSSSSSRSSTSSSRr",
  "rRSSTSSRRr.RSSSSSSRRrSSTSSRr",
  "rGGGGGRr...rGGGGGRr..rGGGGRr",
  ".rGHGRr.....rGHGRr....rGHRr.",
  "..rRr........rRr.......rr...",
];
const SKULL = [
  "...RRSSSSSSRR....",
  "..RSSTTTTTSSSR...",
  ".RSSTTTTTTTSSSR..",
  ".RSTTTTTTTTTSSR..",
  "RSSTkkkTTkkkSSSR.",
  "RSTkkkkkTkkkkkSR.",
  "RSTkkkkkTkkkkkSR.",
  "RSSTkkkTTTkkkSSR.",
  ".RSSTTTkkTTTSSR..",
  "..RSSTTkkTTSSR...",
  "...RSTTTTTTSR....",
  "...RSkTkTkTkR....",
  "....RSRSRSRR.....",
];
const SPINNER = ["...bWWb", "..bWXWb", ".bWXWb.", "bWWWb..", ".bb...."];

const pose = (o = {}) => ({
  x: 0, y: 0, lean: 1, head: [0, 0], af: [40, -64], ab: [2, -56], leg: null, walk: -1, spread: 1, lift: 0, curl: 0,
  threads: false, eyes: 1, ph: 0, wind: 0, burn: 0, belly: 0, ...o,
});

function poses() {
  const out = [], T = 2 * Math.PI;
  for (let i = 0; i < 6; i++) { // 0-5 respira
    const b = [0, 0, 1, 2, 1, 0][i];
    out.push(pose({ y: b, belly: [0, 1, 1, 0, -1, -1][i], af: [40, -64 + b], head: [0, i === 2 || i === 3 ? 1 : 0], ph: i / 6 }));
  }
  for (let i = 0; i < 8; i++) out.push(pose({ y: -1 + Math.round(Math.sin((T * i) / 4)), walk: i / 8, lean: 3, af: [41, -62], ph: i / 8, wind: 0.7, belly: i % 4 < 2 ? 0 : 1 })); // 6-13
  // 14-16 alza la pata de delante; 17-19 la clava.
  out.push(pose({ x: -2, lean: -1, leg: [[40, -58], [52, -36]], af: [30, -78] }));
  out.push(pose({ x: -4, y: 1, lean: -3, leg: [[36, -72], [58, -60]], af: [30, -84], eyes: 2 }));
  out.push(pose({ x: -5, y: 2, lean: -4, leg: [[34, -78], [60, -76]], af: [29, -86], eyes: 2 }));
  out.push(pose({ x: 5, y: 3, lean: 6, leg: [[48, -42], [66, -8]], af: [48, -54], eyes: 2, wind: 1.4 }));
  out.push(pose({ x: 7, y: 5, lean: 7, head: [1, 1], leg: [[52, -34], [68, 0]], af: [49, -50], eyes: 2, wind: 1 }));
  out.push(pose({ x: 5, y: 4, lean: 5, leg: [[50, -34], [66, 0]], af: [46, -54], wind: 0.4 }));
  // 20-23 alza los brazos y tensa hilos.
  [[-1, [34, -84], [2, -80]], [-2, [38, -100], [2, -98]], [-3, [40, -108], [2, -107]], [-3, [40, -110], [3, -108]]].forEach(([l, af, ab], i) =>
    out.push(pose({ y: -i, lean: l, af, ab, threads: i > 0, eyes: i > 1 ? 2 : 1, ph: i / 5, head: [0, -1] })));
  out.push(pose({ x: 4, y: 2, lean: 6, af: [52, -70], ab: [44, -60], eyes: 2, wind: 1.2 })); // 24-25 lanza
  out.push(pose({ x: 3, y: 2, lean: 5, af: [52, -62], ab: [42, -54], wind: 0.6 }));
  out.push(pose({ y: 9, lean: 4, spread: 1.05, af: [38, -52], ab: [2, -48], eyes: 2 })); // 26-27 se agacha
  out.push(pose({ y: 15, lean: 6, spread: 1.1, head: [1, 1], af: [38, -46], ab: [0, -44], eyes: 2 }));
  out.push(pose({ x: 2, y: -6, lean: 3, spread: 0.86, lift: 12, af: [36, -84], ab: [-2, -74], eyes: 2, wind: 0.6 })); // 28-29 salta
  out.push(pose({ x: 2, y: -6, lean: 2, spread: 0.74, lift: 16, af: [36, -88], ab: [-4, -80], eyes: 2, wind: -0.4, ph: 0.4 }));
  out.push(pose({ x: -5, y: -1, lean: -6, head: [-3, 1], af: [36, -78], ab: [-8, -68], eyes: 0, wind: -1 })); // 30
  // 31-38 se le doblan las patas y se deshace en hilos.
  [[4, 0, 0], [12, 0.2, 0], [19, 0.45, 0], [22, 0.6, 0], [22, 0.6, 0.2], [22, 0.6, 0.4], [22, 0.6, 0.6], [22, 0.6, 0.82]].forEach(([y, curl, burn], i) =>
    out.push(pose({ y, curl, burn, lean: Math.min(9, 2 + i * 2), head: [Math.min(3, i), Math.min(5, i)], af: [40, -58 + y + Math.min(14, i * 5)], ab: [4, -50 + y], eyes: 0 })));
  return out;
}

// Cuerpo de tonos planos con el borde de cada banda limpio.
function ball(c, x0, y0, rx, ry, ramp) {
  c.begin();
  c.scan(x0 - rx, y0 - ry, x0 + rx, y0 + ry, (x, y, px, py) => {
    const u = (px - x0) / rx, v = (py - y0) / ry;
    if (u * u + v * v > 1) return;
    const k = Math.hypot(u + 0.34, v + 0.46);
    // Pelillos en el borde de las bandas.
    const h = (x * 7 + y * 3) % 5 === 0 ? 0.07 : 0;
    c.set(x, y, ramp[k + h < 0.24 ? 4 : k + h < 0.52 ? 3 : k + h < 0.9 ? 2 : k + h < 1.2 ? 1 : 0]);
  });
  c.end();
}

const FEET = [[48, 54], [26, 32], [-12, -4], [-50, -40]]; // cerca, lejos
function leg(c, p, i, near) {
  const hip = [p.x + 15 - i * 5, -32 + p.y + (near ? 2 : 0)], ramp = near ? NEAR : FAR;
  let f = [FEET[i][near ? 0 : 1] * p.spread, near ? 0 : -7], kn = null;
  if (near && i === 0 && p.leg) [kn, f] = p.leg;
  else {
    if (p.walk >= 0) f = add(f, step(p.walk + (i % 2) * 0.5 + (near ? 0 : 0.5), 7, 8));
    if (p.lift) f = add(f, [0, -p.lift]);
    if (p.curl) f = [lerp(f[0], hip[0] + Math.sign(f[0]) * 18, p.curl), f[1]];
    const out = Math.sign(f[0] - hip[0]), wide = i === 0 || i === 3;
    kn = [f[0] - (wide ? out * 8 : out * -2), Math.min(-12, hip[1] - (wide ? 14 : 6) - (near ? 0 : 5) + p.y * 0.2 + p.curl * 10)];
  }
  const mid = [lerp(kn[0], f[0], 0.55), lerp(kn[1], f[1], 0.55)];
  c.limb(hip, kn, 3.6, 2.9, ramp);
  c.limb(kn, mid, 2.9, 2.4, ramp);
  c.limb(mid, f, 2.4, 0.7, near ? RED : [C.r, C.r, C.R]);
  c.limb(add(kn, [-1, 0]), add(kn, [1, 0]), 3, 3, near ? [C.g, C.G, C.H] : [C.r, C.g, C.g]);
}

function arm(c, from, hand, near) {
  const up = hand[1] < from[1] - 8, to = reach(from, hand, 25), e = joint(from, to, 13, 13, near === up ? 1 : up ? -1 : 1);
  const ramp = near ? RED : RED_B;
  c.limb(e, to, 2, 1.6, [C.w, C.W, C.X]);
  // Manga larga: cuelga del antebrazo y termina en una cinta dorada.
  const m = [lerp(e[0], to[0], 0.7), lerp(e[1], to[1], 0.7)];
  c.limb(from, e, 3.6, 4.2, ramp);
  c.limb(e, m, 4.2, 4, ramp, { sep: null });
  c.limb(m, add(m, [-2, 11]), 4, 2.6, ramp, { sep: null, pat: (s) => (s > 9 ? C.G : null) });
  c.begin();
  const d = Math.sign(to[0] - e[0]) || 1;
  [[0, 0], [1, 0], [2, 0], [0, 1], [1, 1], [0, -1], [1, -1]].forEach(([x, y]) => c.set(to[0] + x * d, to[1] + y, y > 0 ? C.w : C.X));
  [[3, -2], [4, 0], [3, 2], [1, -3]].forEach(([x, y]) => { c.set(to[0] + x * d, to[1] + y, C.X); c.set(to[0] + (x + 1) * d, to[1] + y + Math.sign(y), C.y); });
  c.end();
  return to;
}

function draw(c, p) {
  for (let i = 0; i < 4; i++) leg(c, p, i, false);
  const bx = -28 + p.x, by = -45 + p.y - Math.round(p.lean * 0.3);
  c.stamp(SPINNER, C, bx - 27, by + 12);
  ball(c, p.x + 9, -33 + p.y, 17, 10, [C.k, C.a, C.A, C.B, C.D]);
  ball(c, bx, by, 25 + p.belly, 22 + p.belly, [C.k, C.a, C.A, C.B, C.D]);
  c.stamp(SKULL, { ...C, k: C.k }, bx - 5, by - 9, { sep: C.a });
  for (let i = 3; i >= 0; i--) if (!(i === 0 && p.leg)) leg(c, p, i, true);
  // La dama.
  const w = [p.x + 18, -38 + p.y], sh = [w[0] + p.lean, w[1] - 15];
  for (let i = 0; i < 4; i++) { // melena
    const s = Math.round(1.4 * Math.sin(2 * Math.PI * (p.ph + i * 0.2)));
    c.limb(add(sh, [-6, -10]), add(sh, [-11 + i * 2 - 6 * p.wind + s, 8]), 4, 3, [C.k, C.K, C.L], { sep: C.k });
    c.limb(add(sh, [-11 + i * 2 - 6 * p.wind + s, 8]), add(sh, [-14 + i * 3 - 11 * p.wind + s, 23 - 2 * i - 4 * Math.abs(p.wind)]), 3, 0.6, [C.k, C.K, C.L], { sep: null });
  }
  const back = arm(c, add(sh, [-6, 3]), p.ab, false);
  c.stamp(SKIRT, C, w[0] - 14 - Math.round(p.wind), w[1] - 2, { shear: Math.round(p.wind) });
  c.stamp(TORSO, C, w[0] - 9, w[1] - 15, { shear: p.lean });
  const eyes = p.eyes === 0 ? { ...C, y: C.w } : p.eyes === 2 ? { ...C, y: hex("#ff2a3a"), X: C.X } : C;
  c.stamp(HEAD, eyes, sh[0] - 9 + p.head[0], sh[1] - 20 + p.head[1]);
  if (p.leg) leg(c, p, 0, true);
  const front = arm(c, add(sh, [7, 4]), p.af, true);
  c.outline();
  if (p.threads) {
    const line = (a, b, sag) => { let q = a; for (let i = 1; i <= 10; i++) { const t = i / 10, n = [lerp(a[0], b[0], t), lerp(a[1], b[1], t) + sag * Math.sin(Math.PI * t)]; c.line1(q, n, i % 3 ? C.t : C.X, false); q = n; } };
    for (const s of [-7, -3, 2]) line(back, front, s + 2 * Math.sin(p.ph * 6));
    for (const [h, d] of [[back, -1], [front, 1]]) for (const x of [4, 13]) line(h, [h[0] + d * x, -132], 0);
  }
  if (p.burn) c.dissolve(p.burn, C.X);
}

module.exports = { poses, draw };
if (require.main === module) sheet(process.argv[2] || "assets/enemies/zonas/madre_seda.png", poses(), 8, () => new Cel(176, 144, 84, 133, C.o), draw);

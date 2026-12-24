// Dama de Nieve, jefa de las Cumbres: melena azul, corona de hielo y kimono blanco que
// se deshace en jirones sin tocar el suelo. Pixel art a 144x140, guardado a x2.
// node tools/pixel/dama_nieve.js y build_zone_frames.gd
const { Cel, hex, lerp, add, joint, reach, sheet } = require("./lib.js");

const C = {
  o: hex("#0c1028"), k: hex("#141c48"), K: hex("#243674"), L: hex("#3f5cae"), M: hex("#7398dc"),
  w: hex("#8aa6d2"), W: hex("#c4d9f0"), X: hex("#f6fbff"), s: hex("#a9c0e4"), e: hex("#38ccff"), E: hex("#c8fbff"),
  c: hex("#34589e"), D: hex("#6c9cda"), b: hex("#1e2c66"), B: hex("#365098"), i: hex("#4796dc"), I: hex("#92dcfa"), J: hex("#eefdff"),
};
const HAIR = [C.k, C.K, C.L], SLEEVE = [C.w, C.W, C.X], SLEEVE_B = [C.c, C.w, C.W];
const ICE = ["#2f62b4", "#58ace8", "#a4e6fb", "#f4ffff"].map(hex);

const HEAD = [
  ".......J...J...J......",
  "..J....J..iJ...J...J..",
  "..iJ..iJI.iJI.iJI.iJ..",
  "...iIiiIIiIIIiiIIiI...",
  "....cIDIIDIEIDIIDc....",
  ".....kKKLLKKKKKkk.....",
  "....kKLLMLKKKKKKKk....",
  "...kKLMMLKKKKKKKKKk...",
  "...kKLMLKKKKkkkKKKk...",
  "..kKLMLKKKkWWXXkKKKk..",
  "..kKLLKKKkWXXXXXkKKk..",
  "..kKLLKKkWXXXXXXXkKk..",
  "..kKLKKKkWkkkXXkkkkk..",
  "..kKLKKKkWkeEXXkeEkk..",
  "..kKLLKKkWXeeXXXeek...",
  "..kKLLKKkwWXXXXXXWk...",
  "..kKKLLKKwWXXXXXXw....",
  "..kKKLLKKkwWXXccXw....",
  "...kKKLLKKkwWXXXw.....",
  "...kKKKLLKk.wWWw......",
  "....kKKKLKk...........",
  "....kkKKLKk...........",
];
const TORSO = [
  "....wWWXcDDcXWw...",
  "..wWWXXXcDcXXXWw..",
  ".wWWXXXXXcDXXXXWw.",
  ".wWXXXXXcDXXXXXWw.",
  ".wWXXXXcDXXXXXWw..",
  "..wWXXXcDXXXXWw...",
  "..wWXXcDXXXXWw....",
  "...wWXcDXXXWw.....",
  "...wWWDXXXWWw.....",
  "...bbbbbbbbbb.....",
  "...bBDDDDDDBb.....",
  "...bBDIJJIDBb.....",
  "...bBDJIIJDBb.....",
  "...bBDIJJIDBb.....",
  "...bBDDDDDDBb.....",
  "...bbbbbbbbbb.....",
];
const FLAKE = ["..D..", "D.D.D", ".DID.", "D.D.D", "..D.."];

const pose = (o = {}) => ({
  x: 0, y: 0, lean: 1, head: [0, 0], af: [26, -53], ab: [-22, -49], wind: 0, eyes: 1, ph: 0, stars: 0, blow: 0, burn: 0, trail: null, ...o,
});

function poses() {
  const out = [], T = 2 * Math.PI;
  for (let i = 0; i < 8; i++) { // 0-7 flota
    const s = Math.sin((T * i) / 8);
    out.push(pose({ y: Math.round(2 * s), af: [26, -53 + Math.round(2 * s)], ab: [-22, -49 + Math.round(s)], ph: i / 8, wind: 0.15 * s }));
  }
  [[0, [27, -66], [-21, -64]], [-1, [28, -84], [-22, -82]], [-2, [26, -92], [-21, -91]], [-2, [25, -94], [-20, -93]]].forEach(([l, af, ab], i) => // 8-11 alza los brazos
    out.push(pose({ y: -i, lean: l, af, ab, eyes: i ? 2 : 1, stars: i, ph: i / 5, head: [0, i > 1 ? -1 : 0] })));
  out.push(pose({ x: -1, lean: -2, af: [22, -70], ab: [-19, -52], ph: 0.1 })); // 12-15 coge aire y sopla
  out.push(pose({ x: -2, lean: -3, head: [-1, -1], af: [20, -74], ab: [-19, -56], ph: 0.2, eyes: 2 }));
  out.push(pose({ x: 3, lean: 5, head: [2, 1], af: [32, -62], ab: [-22, -60], ph: 0.3, eyes: 2, blow: 1, wind: 1.1 }));
  out.push(pose({ x: 3, lean: 5, head: [2, 1], af: [32, -61], ab: [-23, -61], ph: 0.5, eyes: 2, blow: 2, wind: 1.2 }));
  out.push(pose({ x: 3, lean: 5, af: [34, -72], ab: [-22, -58], eyes: 2, wind: 1.2, trail: [-150, -20], ph: 0.1 })); // 16-18 barre
  out.push(pose({ x: 5, lean: 7, head: [1, 1], af: [37, -50], ab: [-23, -62], eyes: 2, wind: 1.5, trail: [-90, 24], ph: 0.3, stars: 1 }));
  out.push(pose({ x: 4, lean: 5, af: [33, -44], ab: [-22, -56], wind: 0.8, ph: 0.4 }));
  [0.2, 0.42, 0.64, 0.86].forEach((k, i) => out.push(pose({ lean: 1, af: [24, -52 - 3 * i], ab: [-19, -50 - 3 * i], ph: i / 6, burn: k }))); // 19-22 se esfuma
  [0.8, 0.56, 0.3, 0].forEach((k, i) => out.push(pose({ lean: 0, af: [24, -64 + 4 * i], ab: [-20, -62 + 4 * i], ph: i / 6, burn: k, eyes: 2 }))); // 23-26 aparece
  out.push(pose({ x: -4, y: -1, lean: -6, head: [-3, 1], af: [18, -66], ab: [-30, -58], eyes: 0, wind: -1.1 })); // 27
  [0, 0, 0, 0.14, 0.3, 0.46, 0.64, 0.84].forEach((k, i) => // 28-35 se apaga
    out.push(pose({ y: Math.min(8, i * 3), lean: Math.min(5, i * 2), head: [Math.min(3, i), Math.min(5, i * 2)], af: [21, -44 + Math.min(12, i * 4)], ab: [-15, -42 + Math.min(12, i * 4)], eyes: 0, ph: i / 8, burn: k })));
  return out;
}

function arm(c, from, hand, near) {
  const to = reach(from, hand, 25), e = joint(from, to, 13, 13, near ? 1 : -1);
  const ramp = near ? SLEEVE : SLEEVE_B, m = [lerp(e[0], to[0], 0.72), lerp(e[1], to[1], 0.72)];
  c.limb(e, to, 1.9, 1.6, [C.s, C.X, C.X]);
  c.limb(from, e, 3.8, 4.6, ramp);
  c.limb(e, m, 4.6, 4.6, ramp, { sep: null });
  // La manga cuelga en pico, con ribete azul.
  c.limb(m, add(m, [-2, 16]), 4.6, 2.8, ramp, { sep: null, pat: (s, v) => (s > 14 ? C.D : s > 12.6 ? C.c : Math.floor(s) === 8 && Math.abs(v) < 0.4 ? C.D : null) });
  c.begin();
  const d = Math.sign(to[0] - e[0]) || 1;
  [[0, 0], [1, 0], [2, 0], [0, 1], [1, 1], [0, -1], [1, -1], [3, -1], [4, -2], [3, 1], [4, 1], [2, -2], [2, -3]].forEach(([x, y]) => c.set(to[0] + x * d, to[1] + y, y > 0 ? C.s : C.X));
  c.end();
  return to;
}

// Falda: se abre hacia abajo en pliegues planos y acaba en jirones de hielo.
function robe(c, w, p) {
  const H = 46;
  const mid = (y) => { const t = y / H; return w[0] - 13 * p.wind * t * t + 1.4 * Math.sin(2 * Math.PI * (p.ph - t * 0.6)) * t; };
  const half = (y) => { const t = y / H; return 7 + 10.5 * Math.pow(t, 0.75); };
  c.begin();
  c.scan(-60, w[1], 60, w[1] + H, (x, y, px, py) => {
    const d = py - w[1]; if (d < 0) return;
    const h = half(d), v = (px - mid(d)) / h;
    if (Math.abs(v) > 1) return;
    const n = Math.floor((v + 1) * 3.5), f = (v + 1) * 3.5 - n; // siete jirones
    const long = H - [9, 3, 7, 0, 5, 2, 10][n] - 13 * Math.pow(Math.abs(f - 0.5) * 2, 1.6) + 1.5 * Math.sin(2 * Math.PI * (p.ph + n * 0.3));
    if (d > long) return;
    const near = long - d;
    let k = f < 0.2 ? 0 : f < 0.5 && n < 5 ? 2 : n > 4 ? (f < 0.7 ? 1 : 0) : f > 0.86 ? 1 : 2;
    if (d < 10 && k === 0) k = 1;
    c.set(x, y, near < 3 ? C.D : near < 7 ? [C.D, C.I, C.J][k] : [C.w, C.W, C.X][k]);
  });
  c.end();
  [[-5, 15], [5, 20], [-3, 28], [8, 31]].forEach(([x, y]) => {
    const q = [Math.round(mid(y) + x) - 2, Math.round(w[1] + y) - 2];
    FLAKE.forEach((row, j) => [...row].forEach((ch, i) => { if (C[ch]) c.set(q[0] + i, q[1] + j, C[ch]); }));
  });
}

const star = (c, x, y, n) => { for (let i = -n; i <= n; i++) { c.set(x + i, y, i ? C.I : C.J, false); c.set(x, y + i, i ? C.I : C.J, false); } };

function draw(c, p) {
  const w = [p.x, -48 + p.y], sh = [w[0] + p.lean, w[1] - 15], hd = add(sh, p.head);
  if (p.trail) c.arc(add(sh, [2, 6]), p.trail[0], p.trail[1], 48, 15, ICE);
  for (let i = 0; i < 5; i++) { // melena larguisima
    const s = 2 * Math.sin(2 * Math.PI * (p.ph + i * 0.17));
    const m = add(sh, [-10 - i - 8 * p.wind, 14]), e = add(sh, [-20 + i * 3 + s - 20 * p.wind, 48 - i * 4 - 10 * Math.abs(p.wind)]);
    c.limb(add(hd, [-7, -10]), m, 4.6, 4, HAIR, { sep: C.k });
    c.limb(m, e, 4, 0.6, HAIR, { sep: null });
  }
  const back = arm(c, add(sh, [-6, 3]), add([p.x, p.y], p.ab), false);
  robe(c, w, p);
  c.stamp(TORSO, C, w[0] - 8, w[1] - 15, { shear: p.lean });
  const rows = p.eyes === 0 ? HEAD.map((r, j) => (j === 13 ? "..kKLKKKkWXXXXXXXXkk.." : j === 14 ? "..kKLLKKkWkkkXXkkkk..." : r)) : HEAD;
  c.stamp(rows, p.eyes === 2 ? { ...C, e: C.E } : C, hd[0] - 9, hd[1] - 19);
  const front = arm(c, add(sh, [7, 4]), add([p.x, p.y], p.af), true);
  c.outline();
  for (let i = 0; i < p.stars; i++) { star(c, front[0] + [1, 8, -6][i], front[1] - [7, 2, 11][i], 2 - (i % 2)); star(c, back[0] + [0, -8, 6][i], back[1] - [7, 3, 11][i], 2 - (i % 2)); }
  for (let i = 0; i < p.blow * 9; i++) { // aliento
    const h = (n) => { const q = Math.sin((i + 1) * 57.1 + n * 23.9) * 9973; return q - Math.floor(q); }, u = h(1);
    const x = hd[0] + 10 + u * 34, y = hd[1] - 2 + (h(2) - 0.5) * (4 + 26 * u);
    if (i % 4 === 0) star(c, Math.round(x), Math.round(y), 1); else c.line1([x, y], [x + 2 + (i % 3), y], i % 2 ? C.J : C.I, false);
  }
  if (p.burn) c.dissolve(p.burn, C.J);
}

module.exports = { poses, draw };
if (require.main === module) sheet(process.argv[2] || "assets/enemies/zonas/dama_nieve.png", poses(), 8, () => new Cel(144, 140, 70, 128, C.o), draw);

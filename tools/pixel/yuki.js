// Yuki de las Cumbres Blancas: espiritu pequeño de nieve, melena larga, kimono que
// se deshace en jirones y agujas de hielo alrededor. Pixel art a 56x56, guardado a x2.
// node tools/pixel/yuki.js y build_zone_frames.gd
const { Cel, hex, add, joint, reach, sheet } = require("./lib.js");

const C = {
  o: hex("#101430"), k: hex("#1a2150"), K: hex("#2d3c80"), L: hex("#4f6cb8"), M: hex("#86a8e0"),
  w: hex("#9db8dc"), W: hex("#d4e6f6"), X: hex("#ffffff"), s: hex("#b9cdea"), S: hex("#eaf5ff"), e: hex("#3fd0ff"), p: hex("#8fb0e8"),
  c: hex("#3a62b0"), D: hex("#6fa6e2"), i: hex("#4a9ade"), I: hex("#9ae0fa"), J: hex("#f0fdff"), r: hex("#e07a9a"),
};
const HEAD = [
  "......I.........",
  "....kKKIKk......",
  "...kKLLMKKk.....",
  "..kKLLMKKKKk....",
  ".kKKLKKKKKKKk...",
  ".kKKKKKsSSSKk...",
  ".kKKKKsSSSSSk...",
  "kKKLKKSSSSSSS...",
  "kKKLKKSeXSSeX...",
  "kKLKKKSeeSSee...",
  "kKLKKkSrSSSSr...",
  ".kLKKksSSppS....",
  ".kKLKKkssSs.....",
];
const BODY = [
  "....wWDDWXw.....",
  "...wWWXDDXXw....",
  "...wWXXDDXXw....",
  "...ccDDDDDcc....",
  "...cDDIJIDDc....",
  "...ccDDDDDcc....",
  "...wWWXXXXWw....",
  "..wWWXXXXXXw....",
  "..wWWXXWXXXWw...",
  ".wWWXXXWXXXXw...",
  ".wWXXXWXXWXXWw..",
  "wWWXXWWXXWXXXw..",
  "wWXXWwWXXwWXXWw.",
  "wWXw.wWXw.wWXXw.",
  ".Ww..wXw...wWXw.",
  ".w...wW.....wXw.",
  "......w......Ww.",
  "..............w.",
];
const pose = (o = {}) => ({ y: 0, x: 0, lean: 0, hand: [11, -16], back: [-9, -14], ring: 1, eyes: 1, blow: false, wind: 0, ph: 0, burn: 0, ...o });

function poses() {
  const out = [], T = 2 * Math.PI;
  for (let i = 0; i < 8; i++) { // 0-7 flota
    const s = Math.sin((T * i) / 8);
    out.push(pose({ y: Math.round(1.6 * s), hand: [10, -15 + Math.round(s)], ph: i / 8, wind: Math.round(0.6 * s) }));
  }
  // 8-10 alza los brazos y las agujas se abren.
  out.push(pose({ y: -1, lean: -1, hand: [15, -23], back: [-13, -22], ring: 1.1, ph: 0.06 }));
  out.push(pose({ y: -2, lean: -1, hand: [14, -28], back: [-13, -27], ring: 1.25, eyes: 2, ph: 0.12 }));
  out.push(pose({ y: -2, lean: -2, hand: [13, -30], back: [-13, -29], ring: 1.35, eyes: 2, ph: 0.18 }));
  // 11-12 sopla hacia delante.
  out.push(pose({ x: 2, lean: 3, hand: [17, -18.5], back: [-11, -16], ring: 0, eyes: 2, blow: true, wind: 2 }));
  out.push(pose({ x: 1, lean: 2, hand: [16, -18.5], back: [-10, -15], ring: 0, blow: true, wind: 1, ph: 0.3 }));
  out.push(pose({ x: -2, y: -1, lean: -4, hand: [11, -24], back: [-13, -19], ring: 0.8, eyes: 0, wind: -2 })); // 13 golpe
  [0, 0.16, 0.32, 0.48, 0.64, 0.82].forEach((k, i) => out.push(pose({ y: Math.min(3, i), lean: -2, hand: [9, -13], back: [-10, -12], ring: 0, eyes: 0, burn: k }))); // 14-19
  return out;
}

function sleeve(c, from, hand, near) {
  const to = reach(from, hand, 11.8), e = joint(from, to, 6, 6, near === hand[1] < -18 ? 1 : -1);
  const ramp = near ? [C.w, C.W, C.X] : [C.c, C.w, C.W];
  c.limb(from, e, 2.2, 2.6, ramp);
  c.limb(e, to, 2.4, 2.9, ramp, { sep: near ? C.w : C.c });
  // La manga cuelga desde la muñeca.
  c.limb(to, add(to, [0, 5]), 2.3, 0.8, ramp, { sep: null });
  c.set(to[0] + 2, to[1] - 1, C.S); c.set(to[0] + 3, to[1] - 1, C.S); c.set(to[0] + 2, to[1], C.s);
}

function needles(c, p, back) {
  if (!p.ring) return;
  for (let i = 0; i < 5; i++) {
    const a = 2 * Math.PI * (i / 5 + p.ph / 5 * 1), y = Math.sin(a);
    if (y < 0 !== back) continue;
    const q = [Math.round(Math.cos(a) * 19 * p.ring) + p.x, Math.round(-18 + y * 7 * p.ring)];
    c.begin();
    [[0, -4, "J"], [0, -3, "J"], [-1, -2, "I"], [0, -2, "J"], [-1, -1, "I"], [0, -1, "J"], [1, -1, "i"], [-1, 0, "I"], [0, 0, "I"], [1, 0, "i"], [0, 1, "i"], [0, 2, "i"]].forEach(([x, Y, k]) => c.set(q[0] + x, q[1] + Y, C[k]));
    c.end();
  }
}

function draw(c, p) {
  const b = [p.x, -20 + p.y], sh = [b[0] + p.lean, b[1]];
  needles(c, p, true);
  // Melena que cae por la espalda.
  for (let i = 0; i < 3; i++) {
    const s = Math.round(Math.sin(2 * Math.PI * (p.ph + i * 0.2)));
    c.limb(add(sh, [-4 + i, -5]), add(sh, [-8 - 2 * p.wind + i * 2 + s, 11 - i * 2]), 2.6, 0.6, [C.k, C.K, C.L], { sep: C.k });
  }
  sleeve(c, add(sh, [-4, 2]), add([p.x, p.y], p.back), false);
  c.stamp(BODY, C, b[0] - 7 - p.wind, b[1], { shear: p.lean + p.wind });
  const rows = HEAD.map((r, j) => {
    if (p.eyes === 0 && (j === 8 || j === 9)) return j === 8 ? "kKKLKKSSSSSSS..." : "kKLKKKSkkSSkk...";
    if (p.eyes === 2 && j === 7) return "kKKLKKkkSSSkk...";
    if (p.blow && j === 11) return ".kLKKksSSSkk....";
    return r;
  });
  c.stamp(rows, C, sh[0] - 7, sh[1] - 12);
  sleeve(c, add(sh, [5, 3]), add([p.x, p.y], p.hand), true);
  needles(c, p, false);
  c.outline();
  if (p.blow) for (let i = 0; i < 9; i++) c.set(sh[0] + 9 + i * 1.8, sh[1] - 1 + [0, -2, 1, -1, 2, -3, 0, 3, -1][i], [C.J, C.I][i % 2], false);
  if (p.burn) c.dissolve(p.burn, C.J);
}

module.exports = { poses, draw };
if (require.main === module) sheet(process.argv[2] || "assets/enemies/zonas/yuki.png", poses(), 8, () => new Cel(56, 56, 28, 46, C.o), draw);

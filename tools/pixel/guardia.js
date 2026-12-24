// Guardia helado de las Cumbres Blancas: armadura escarchada, casco con agujas de
// hielo, manto de piel y espada larga de hielo. Pixel art a 108x80, guardado a x2.
// node tools/pixel/guardia.js y build_zone_frames.gd
const { Cel, hex, lerp, add, frame, joint, reach, step, sheet } = require("./lib.js");

const C = {
  o: hex("#0d1122"), k: hex("#141b34"), s: hex("#26386a"), S: hex("#3f629e"), T: hex("#6594cc"), U: hex("#a9d0ee"),
  i: hex("#3f8fd0"), I: hex("#86d6f6"), J: hex("#e6fbff"),
  f: hex("#7f94c0"), F: hex("#bccfe8"), G: hex("#f4faff"),
  n: hex("#2a2442"), N: hex("#443c62"), M: hex("#655a86"), g: hex("#a87e3a"), h: hex("#f0d080"), e: hex("#7ff4ff"),
};
const CLOTH = [C.n, C.N, C.M], STEEL = [C.s, C.S, C.T], LIT = [C.S, C.T, C.U];
const SLASH = ["#2f5fb0", "#5aaee6", "#a6e8fb", "#f2feff"].map(hex);

const HEAD = [
  "........J...........",
  ".......IJ....J......",
  "..J....iI...IJ......",
  "..IJ...iIJ..iI...J..",
  "..iIJ..iIJ.iIJ..IJ..",
  "...iIJ.sSSSSiIJiIJ..",
  "....isSSTUUUTTSiI...",
  "....sSTTUUUTTTTS....",
  "...sSSTUUTTTTTTTS...",
  "..sSSTTTTTTTTTTTS...",
  ".sSSSSsssssssSTTUUU.",
  ".sTsSsskkkkkkkkssss.",
  ".sSsSskkeJkkkeJk....",
  ".sTsSskkkekkkkek....",
  ".sSssSsSTTUTTTSk....",
  "..sSsssSkTkTkTks....",
  "...ss..sSSTTTSs.....",
  ".........ssss.......",
];
const FUR = [
  "....GF..GG..G.......",
  "..fGFGGFGGGFGGGf....",
  ".fFGGGFGGFGGGFGGFf..",
  "fFGFGGGGFGGGGGFGGFf.",
  "fFFGFGGFGGFGGGFGGFf.",
  ".fFfFFGFfFFGFfFGFf..",
  "..f.fFFf.fFFf.fFf...",
  ".....ff...ff...f....",
];
const CHEST = [
  "..sSSTTTTSSs..",
  "..sSSTUUTTSs..",
  "..ssssssssss..",
  "..sSSTUUTTSs..",
  "..sSSTTTTTSs..",
  "..ssssssssss..",
  "...sSTUUTSs...",
  "...sSTTTTSs...",
  "...nnnnnnnn...",
  "...nghhgghn...",
];
const SODE = [
  "..sSTTSs...",
  ".sSTUUUTSs.",
  ".sSSTTUUUTs",
  "ssssssSTTTs",
  "sSTUUUsssss",
  ".sSTTUUUTSs",
  ".iIsssTTTs.",
  "..iJ.iIsss.",
  "...I..J.iJ.",
];
const FAULD = [
  "sSTUUTTSs",
  "sSTTTTTSs",
  "sssssssss",
  "sSTUUTTSs",
  "sSTTTTTSs",
  "sssssssss",
  "iIJiIJiIJ",
  ".I..J..I.",
];
const HIPS = [
  ".sSTTTs.",
  "sSTUUTTs",
  "ssssssss",
  "sSTUUUTs",
  "sSSTTTTs",
  "iIJiIJIi",
  ".J..I...",
];
const FOOT = [".sSTs.....", "sSTTTSs...", "sSSTTTTTSs", "fFGGGGGGGf"];
const HAND = [".ST.", "sTUT", "sSTT", ".ss."];

const pose = (o = {}) => ({
  hip: [0, -20], lean: 1, head: [0, 0], ff: [13, 0], fb: [-12, 0], grip: [12, -25], ang: -58, flip: false,
  trail: null, eyes: 1, ph: 0, wind: 0, walk: false, burn: 0, ...o,
});

function poses() {
  const out = [];
  for (let i = 0; i < 6; i++) { // 0-5 en guardia
    const b = [0, 0, 1, 1, 1, 0][i];
    out.push(pose({ hip: [0, -20 + b], head: [0, [0, 1, 1, 0, 0, 0][i]], grip: [12, -25 + b], ph: i / 6 }));
  }
  for (let i = 0; i < 8; i++) { // 6-13 avanza con la espada baja atras
    const u = i / 8, b = Math.cos(u * 4 * Math.PI) > 0 ? 1 : 0;
    out.push(pose({ walk: true, hip: [0, -21 + b], lean: 3, ff: step(u, 11, 4), fb: step(u + 0.5, 11, 4), grip: [6, -18 + b], ang: 158, flip: true, ph: u, wind: 0.8 }));
  }
  out.push(pose({ hip: [-1, -19], lean: 0, grip: [8, -33], ang: -92 })); // 14-16 alza
  out.push(pose({ hip: [-3, -18], lean: -2, grip: [3, -40], ang: -122, eyes: 2 }));
  out.push(pose({ hip: [-4, -17], lean: -3, grip: [0, -42], ang: -142, eyes: 2 }));
  const cut = { ff: [19, 0], fb: [-17, 0], eyes: 2 };
  out.push(pose({ ...cut, hip: [3, -17], lean: 5, grip: [20, -29], ang: -26, trail: [-145, -26], wind: 1.2 })); // 17-19 tajo
  out.push(pose({ ...cut, hip: [4, -16], lean: 6, head: [1, 1], grip: [18, -20], ang: 20, trail: [-90, 20], wind: 1.2 }));
  out.push(pose({ ...cut, hip: [4, -16], lean: 5, grip: [16, -16], ang: 30, wind: 0.5, eyes: 1 }));
  out.push(pose({ hip: [-2, -20], lean: -4, head: [-1, 1], ff: [11, 0], fb: [-12, 0], grip: [8, -26], ang: -100, eyes: 0, wind: -1 })); // 20 golpe
  out.push(pose({ hip: [-1, -15], lean: 2, head: [1, 2], ff: [11, 0], fb: [-14, 0], grip: [14, -14], ang: 18, eyes: 0 })); // 21-27 cae
  for (const k of [0, 0, 0.2, 0.4, 0.58, 0.8]) out.push(pose({ hip: [-1, -11], lean: 4, head: [2, 4], ff: [10, 0], fb: [-15, 0], grip: [15, -8], ang: 9, eyes: 0, burn: k }));
  return out;
}

function leg(c, from, foot, side) {
  const an = add(foot, [0, -4]), kn = joint(from, an, 9.5, 9.5, side);
  c.limb(from, kn, 4.2, 3.4, CLOTH);
  c.limb(kn, an, 3.2, 2.2, side < 0 ? LIT : STEEL);
  c.limb(add(kn, [-1, 0]), add(kn, [1, 0]), 2.9, 2.9, side < 0 ? LIT : STEEL);
  c.stamp(FOOT, C, foot[0] - (side < 0 ? 4 : 6), foot[1] - 4, { flip: side > 0 });
}

function arm(c, from, hand, near) {
  const to = reach(from, hand, 18), e = joint(from, to, 9.2, 9.2, 1);
  c.limb(from, e, 2.9, 2.6, CLOTH);
  c.limb(e, to, 2.9, 2.3, near ? LIT : STEEL, { pat: (s) => (Math.floor(s) === 5 ? C.s : null) });
  c.stamp(HAND, C, to[0] - 2, to[1] - 2);
}

function sword(c, p) {
  const t = { o: p.grip, ang: p.ang, flip: p.flip };
  // Hoja de hielo recta: filo claro abajo, lomo hondo y vetas.
  c.poly(t, [[3, -2.6], [34, -2.6], [41, 0.6], [35, 2.6], [3, 2.6]], (x, y) => {
    if (y > 1 || x > 37) return C.J;
    if (y > -0.6) return Math.floor(x) % 9 < 2 ? C.J : C.I;
    return Math.floor(x + y * 2) % 11 === 3 ? C.I : C.i;
  });
  c.poly(t, [[-8, -1.2], [2, -1.2], [2, 1.2], [-8, 1.2]], (x) => (Math.floor(x + 8) % 3 === 1 ? C.g : C.n));
  c.poly(t, [[1.2, -4], [3.4, -4], [3.4, 4], [1.2, 4]], (x) => (x > 2.2 ? C.h : C.g));
}

function cape(c, sh, p) {
  [[-7, 33, 3.4], [-4, 28, 3], [-1, 36, 3.2]].forEach(([x, long, r], i) => {
    const sway = Math.round(1.3 * Math.sin(2 * Math.PI * (p.ph + i * 0.25)));
    const top = add(sh, [x, 0]), mid = add(sh, [x - 4 - 6 * p.wind, long * 0.5 - 2 * Math.abs(p.wind)]);
    const tip = add(sh, [x - 6 + sway - 12 * p.wind, Math.min(-sh[1] - 2, long * (1 - 0.24 * Math.abs(p.wind)))]);
    c.limb(top, mid, r, r + 0.4, [C.f, C.F, C.F]);
    c.limb(mid, tip, r + 0.2, 0.6, [C.f, C.F, C.F], { sep: null });
  });
}

function draw(c, p) {
  const [hx, hy] = p.hip, sh = [hx + p.lean, hy - 11], f = frame({ o: p.grip, ang: p.ang, flip: p.flip });
  const w = Math.round(p.wind);
  if (p.trail) c.arc(add(sh, [0, 2]), p.trail[0], p.trail[1], 45, 12, SLASH);
  cape(c, sh, p);
  arm(c, add(sh, [-5, 2]), f.out([-5, 0]), false);
  leg(c, [hx - 3, hy + 1], p.fb, p.walk ? -1 : 1);
  leg(c, [hx + 3, hy + 1], p.ff, -1);
  c.stamp(HIPS, C, hx - 11 - w, hy, { shear: 2 });
  c.stamp(HIPS, C, hx + 3 - w, hy, { flip: true, shear: -2 });
  c.stamp(FAULD, C, hx - 4 - w, hy - 1, { shear: w });
  c.stamp(CHEST, C, hx - 7, hy - 11, { shear: p.lean });
  c.stamp(FUR, C, sh[0] - 11, sh[1] - 2, { sep: C.f });
  const eyes = p.eyes === 0 ? [".sSsSskkkkkkkkkk....", ".sTsSskkkkkkkkkk...."] : p.eyes === 2 ? [".sSsSskeJJkkeJJk....", ".sTsSskkeekkkeek...."] : null;
  c.stamp(HEAD.map((r, j) => (eyes && (j === 12 || j === 13) ? eyes[j - 12] : r)), C, sh[0] - 9 + p.head[0], sh[1] - 17 + p.head[1]);
  sword(c, p);
  arm(c, add(sh, [5, 3]), p.grip, true);
  c.stamp(SODE, C, sh[0] + 1, sh[1]);
  c.outline();
  if (p.burn) c.dissolve(p.burn, C.J);
}

module.exports = { poses, draw };
if (require.main === module) sheet(process.argv[2] || "assets/enemies/zonas/guardia.png", poses(), 8, () => new Cel(108, 80, 54, 73, C.o), draw);

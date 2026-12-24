// Herrero de Las Forjas: oni barrigon con mandil de cuero, cinta en la frente y
// mazo con la cara al rojo. Pixel art a 116x92, guardado a x2.
// node tools/pixel/herrero.js y build_zone_frames.gd
const { Cel, hex, lerp, add, frame, joint, reach, step, sheet } = require("./lib.js");

const C = {
  o: hex("#170b10"), k: hex("#22131a"), r: hex("#6a2026"), R: hex("#a3372e"), S: hex("#d25a38"), T: hex("#f08f52"),
  b: hex("#36231f"), B: hex("#5e3d2b"), D: hex("#875d3a"), w: hex("#a5988e"), W: hex("#f4efe2"),
  g: hex("#45414e"), G: hex("#716d7c"), H: hex("#a5a3ac"), y: hex("#ffe070"),
  n: hex("#231d30"), N: hex("#3a324a"), M: hex("#574d6a"),
  i: hex("#2b2937"), I: hex("#4b4a5c"), J: hex("#78788e"), K: hex("#adb0c2"), q: hex("#b07a2c"), Q: hex("#eebc54"),
};
const EMBER = ["#a4241c", "#ea5a22", "#ffa838", "#fff0a8"].map(hex);
const SKIN = [C.r, C.R, C.S], LITSKIN = [C.R, C.S, C.T], PANTS = [C.n, C.N, C.M];

const HEAD = [
  "..W............W...",
  ".wW............Ww..",
  ".wWw..RSSTT...wWw..",
  "..wWwRSSTTTTSwWw...",
  "...wwRSTTTTTSww....",
  "...rRSSTTTTTSSr....",
  "WW.WWWWWWWWWWWWW...",
  ".WWwwwwwwwwwwwww...",
  "WWwrRSSSTTTSTTSS...",
  ".w.rRkkkkSSkkkkS...",
  "...rRSkyySSkyySTT..",
  "...rRSSSSSSSTTTTS..",
  "..grRSSSSSSSSTTSS..",
  "..gGGGHHSSSSSHHGg..",
  "..gGHHHkWkkkWkHGg..",
  "..gGGHHHHHHHHHHGg..",
  "...gGHHHHHHHHHGg...",
  "...ggGHHGHHHGGg....",
  "....ggGHGGHGGg.....",
  "......gGGgGg.......",
  ".......gg.g........",
];
const TORSO = [
  "......rRRSSSSSSRr.......",
  "....rRRSSSTTTSSSSRr.....",
  "...rRSSSTTTTTTSSSSRr....",
  "..rRRSSTTTTTTSSSSSSRr...",
  "..rRSSSTTTTSSSSbSSSRRr..",
  ".rRRSSSSTTSSSSbBbSSSRr..",
  ".rRSSSSSSSSSbbBDBbbSSRr.",
  ".rRSSSSSSSbbBBDDDBBbbRr.",
  ".rRRSSSSbbBBDDDDDDBBBbr.",
  ".rRRSSSbBBDDDDDDDDDBBBb.",
  ".rRRSSSbBBDDDDDDDDDDBBb.",
  "..rRRSSbBBDDDDkDDDDDBBb.",
  "..rRRRSbBBBDDkkDDDDBBBb.",
  "..rrRRRbBBBBDDDDDDBBBBb.",
  "...nnnnbbBBBBBBBBBBBbb..",
  "...nNNNNNNNNqQQqNNNNn...",
  "...nnnnnnnnnqyQqnnnnn...",
  "....bbBBBBBBBqqBBBBbb...",
  "....bBBBDDDDDDDDBBBb....",
  "....bBBDDDkDDDDDBBBb....",
  "....bBBBDDDDDDDBBBbb....",
  ".....bBBBDDDDDBBBbb.....",
  "......bbBbbBBbbBb.......",
];
const FOOT = [".bBBb.....", "bBDDBb....", "bBBDDDDBb.", "bbbbbbbbbb"];
const FIST = [".RST.", "RSTTS", "RSSTS", "rRrRr", ".rrr."];

const pose = (o = {}) => ({
  hip: [0, -15], lean: 1, head: [0, 0], ff: [10, 0], fb: [-9, 0], grip: [16, -20], ang: -62, flip: false,
  trail: null, eyes: 1, ph: 0, walk: false, burn: 0, ...o,
});

function poses() {
  const out = [];
  for (let i = 0; i < 6; i++) { // 0-5 resopla
    const b = [0, 0, 1, 1, 1, 0][i];
    out.push(pose({ hip: [0, -15 + b], head: [0, [0, 1, 1, 0, 0, 0][i]], grip: [16, -20 + b], ph: i / 6 }));
  }
  for (let i = 0; i < 8; i++) { // 6-13 camina con el mazo al hombro
    const u = i / 8, b = Math.cos(u * 4 * Math.PI) > 0 ? 1 : 0;
    out.push(pose({ walk: true, hip: [0, -16 + b], lean: 3, head: [1, b], ff: step(u, 10, 4), fb: step(u + 0.5, 10, 4), grip: [13, -25 + b], ang: -152, ph: u }));
  }
  [[-1, 0, [15, -34], -82], [-2, -1, [15, -44], -100], [-3, -3, [12, -49], -118], [-4, -4, [10, -50], -128]].forEach((q, i) => // 14-17 alza
    out.push(pose({ hip: [q[0], -14], lean: q[1], ff: [12, 0], fb: [-11, 0], grip: q[2], ang: q[3], eyes: i > 1 ? 2 : 1 })));
  const hit = { ff: [17, 0], fb: [-14, 0], eyes: 2 };
  out.push(pose({ ...hit, hip: [3, -14], lean: 6, grip: [27, -30], ang: -24, trail: [-130, -24] })); // 18-20 mazazo
  out.push(pose({ ...hit, hip: [4, -12], lean: 8, head: [1, 2], grip: [25, -16], ang: 16, trail: [-80, 16] }));
  out.push(pose({ ...hit, hip: [4, -12], lean: 8, head: [1, 2], grip: [25, -15], ang: 18, eyes: 1 }));
  out.push(pose({ hip: [-2, -15], lean: -3, head: [-2, 1], grip: [15, -21], ang: -88, eyes: 0 })); // 21 golpe
  out.push(pose({ hip: [-1, -12], lean: 3, head: [1, 2], ff: [11, 0], fb: [-12, 0], grip: [21, -14], ang: 14, eyes: 0 })); // 22-28 cae
  for (const k of [0, 0, 0.2, 0.4, 0.58, 0.8]) out.push(pose({ hip: [-1, -9], lean: 6, head: [3, 5], ff: [11, 0], fb: [-15, 0], grip: [22, -9], ang: 4, eyes: 0, burn: k }));
  return out;
}

function leg(c, from, foot, side) {
  const an = add(foot, [0, -3]), kn = joint(from, an, 7.5, 7.5, side);
  c.limb(from, kn, 5, 4.4, PANTS);
  c.limb(kn, an, 4, 3, PANTS, { pat: (s) => (Math.floor(s) % 3 === 2 ? C.w : null) });
  c.stamp(FOOT, C, foot[0] - (side < 0 ? 4 : 5), foot[1] - 4, { flip: side > 0 });
}

function arm(c, from, hand, near) {
  const to = reach(from, hand, 21), e = joint(from, to, 10.6, 10.6, 1);
  c.limb(from, e, 4.6, 3.6, near ? LITSKIN : SKIN);
  c.limb(e, to, 3.6, 3, near ? LITSKIN : SKIN, { sep: near ? C.R : C.o, pat: (s, v, k) => (s > 4 && s < 9 ? (k > 0.3 ? C.D : k < -0.3 ? C.b : C.B) : null) });
  c.stamp(FIST, C, to[0] - 2, to[1] - 2);
}

function hammer(c, p) {
  const t = { o: p.grip, ang: p.ang, flip: p.flip };
  c.poly(t, [[-10, -1.5], [18, -1.5], [18, 1.5], [-10, 1.5]], (x, y) => (Math.floor(x + 10) % 7 < 2 ? C.k : y < 0 ? C.D : C.B));
  c.poly(t, [[16, -8], [28, -8], [29, 6], [15, 6]], (x, y) => {
    if (y < -6 || (x < 17.2 && y < 4)) return C.K;
    if (Math.abs(y + 3) < 0.9 || Math.abs(y - 3) < 0.9) return x > 26 ? C.q : C.Q;
    return x > 25 ? C.i : x > 21 ? C.I : C.J;
  });
  c.poly(t, [[14, 6], [30, 6], [30, 11], [14, 11]], (x, y) => EMBER[y > 9 ? 3 : y > 7.6 ? 2 : Math.floor(x) % 5 === 0 ? 2 : 1]);
}

function draw(c, p) {
  const [hx, hy] = p.hip, sh = [hx + p.lean, hy - 18], f = frame({ o: p.grip, ang: p.ang, flip: p.flip });
  if (p.trail) c.arc(add(sh, [2, 4]), p.trail[0], p.trail[1], 49, 13, EMBER);
  arm(c, add(sh, [-8, 4]), f.out([-7, 0]), false);
  leg(c, [hx - 5, hy + 2], p.fb, p.walk ? -1 : 1);
  leg(c, [hx + 5, hy + 2], p.ff, -1);
  if (p.walk) hammer(c, p); // al hombro: pasa por detras de la cabeza
  c.stamp(TORSO, C, hx - 12, hy - 18, { shear: p.lean });
  const eyes = p.eyes === 0 ? "...rRSkkkSSkkkSTT.." : p.eyes === 2 ? "...rRkyyySSyyykTT.." : null;
  c.stamp(HEAD.map((r, j) => (eyes && j === 10 ? eyes : r)), C, sh[0] - 6 + p.head[0], sh[1] - 17 + p.head[1]);
  if (!p.walk) hammer(c, p);
  arm(c, add(sh, [10, 6]), p.grip, true);
  c.outline();
  if (p.burn) c.dissolve(p.burn, EMBER[2]);
}

module.exports = { poses, draw };
if (require.main === module) sheet(process.argv[2] || "assets/enemies/zonas/herrero.png", poses(), 8, () => new Cel(116, 92, 55, 83, C.o), draw);

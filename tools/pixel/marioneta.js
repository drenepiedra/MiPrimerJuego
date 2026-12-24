// Marioneta del Bosque de Seda: muñeca de teatro con mascara blanca, kimono rojo y
// dos cuchillas, colgada de hilos. Pixel art a 84x76, guardado a x2.
// node tools/pixel/marioneta.js y build_zone_frames.gd
const { Cel, hex, lerp, add, joint, reach, sheet } = require("./lib.js");

const C = {
  o: hex("#140a14"), k: hex("#1b1222"), K: hex("#35233f"), L: hex("#5a3f66"),
  w: hex("#b3a6b4"), W: hex("#f2ebe4"), X: hex("#ffffff"), l: hex("#c22c38"),
  r: hex("#5c1430"), R: hex("#9c2338"), S: hex("#d0404a"), T: hex("#f0785e"),
  g: hex("#a8722c"), G: hex("#f2c85a"), n: hex("#2c3a5c"), N: hex("#4c6a94"),
  b: hex("#5a3a2c"), B: hex("#93653f"), D: hex("#c99a62"),
  v: hex("#7484a4"), V: hex("#c6d4e4"), t: hex("#9fb4bc"),
};
const WOOD = [C.b, C.B, C.D], SILK = [C.r, C.R, C.S], SILKLIT = [C.R, C.S, C.T];
const WIND = ["#7484a4", "#c6d4e4", "#ffffff"].map(hex);

const HEAD = [
  ".....kKKk....G..",
  "....kKLLKk..Gl..",
  "....kKLKKk.G....",
  ".gGGkkKKkkGG....",
  "...kKKLLKKKkk...",
  "..kKLLKKKKKKKk..",
  ".kKKLKKKKKKKKKk.",
  ".kKKKkWWWWWWkKk.",
  ".kKKkWXXWWWWWkk.",
  ".kKKkWkkWWkkWk..",
  ".kKKkWWkWWkWWk..",
  ".kKkkWWWWWWWWk..",
  "..kKkwWWWllWw...",
  "..kkk.wWWWWw....",
  "...kk..wwww.....",
];
const TORSO = [
  "..rRSWWWSSR...",
  ".rRSSTWWTSSR..",
  ".rRSSSTTSSSR..",
  ".rRRSSTSSSRr..",
  "..rRSSSSSSR...",
  "..nnnnnnnnn...",
  "..nNNGGNNNn...",
  "..nNGGGGNNn...",
  "..nnnGGnnnn...",
];
const SKIRT = [
  "...rRSSTSSSRr...",
  "..rRRSSTSSSRr...",
  "..rRSSTTSSSSRr..",
  "..rRSSTSSGSSRr..",
  ".rRRSGSSSSSSRRr.",
  ".rRSSSSTSSSSSRr.",
  ".rRSSSTTSSGSSRr.",
  "rRRSGSSTSSSSSRRr",
  "rRSSSSSTSSSSSSRr",
  "rRSrSSSRSSSrSSRr",
  "rRr.rSSrRSr.rSr.",
  ".r...Rr.rR...r..",
];
const SKIRT_OPEN = [ // en el giro se abre como una campana
  ".....rRSSTSSSRr.....",
  "...rRRSSTTSSSSRr....",
  "..rRSSSTTSSSGSSRr...",
  ".rRSSGSSTSSSSSSSRr..",
  "rRSSSSSTTSSSGSSSSRr.",
  "RSSrSSSSTSSSSSrSSSRr",
  "Rr..rRSSrrSSRr..rRRr",
  ".....rr....rr.......",
];

const pose = (o = {}) => ({
  hip: [0, -22], lean: 0, head: [0, 0], af: [15, -22], ab: [-14, -21], gf: 48, gb: 132, legs: 0, wind: 0,
  threads: true, spin: 0, depth: 0, ph: 0, burn: 0, eyes: 1, ...o,
});

function poses() {
  const out = [], T = 2 * Math.PI;
  for (let i = 0; i < 6; i++) { // 0-5 cuelga y se mece
    const u = i / 6, s = Math.sin(T * u);
    out.push(pose({ hip: [Math.round(s), -22 + Math.round(Math.sin(2 * T * u))], head: [Math.round(s), 0], legs: s, af: [15, -22 + Math.round(s)], ph: u }));
  }
  for (let i = 0; i < 6; i++) { // 6-11 flota hacia delante
    const u = i / 6, s = Math.sin(T * u);
    out.push(pose({ hip: [0, -24 + Math.round(Math.sin(2 * T * u))], lean: 3, head: [1, 0], legs: -3 + s, af: [17, -27], ab: [-13, -26], gf: 30, gb: 150, wind: 1, ph: u }));
  }
  // 12-14 cruza las cuchillas delante del pecho.
  out.push(pose({ hip: [-1, -21], af: [14, -27], ab: [-13, -26], gf: 80, gb: 100 }));
  out.push(pose({ hip: [-2, -20], lean: -1, head: [-1, 1], af: [2, -33], ab: [3, -32], gf: 145, gb: 35, eyes: 2 }));
  out.push(pose({ hip: [-2, -19], lean: -1, head: [-1, 1], af: [-3, -33], ab: [8, -32], gf: 160, gb: 20, eyes: 2 }));
  for (let i = 0; i < 6; i++) { // 15-20 gira: los brazos dan la vuelta al cuerpo
    const a = (T * i) / 6, x = Math.cos(a), y = Math.sin(a), k = (a0) => (Math.cos(a0) >= 0 ? 0 : 180);
    out.push(pose({ hip: [0, -24], af: [18 * x + (x >= 0 ? 1 : -1), -30 + 4 * y], ab: [-18 * x - (x >= 0 ? 1 : -1), -30 - 4 * y], gf: k(a), gb: k(a + Math.PI), spin: 1, depth: y, wind: 0, head: [0, 0], ph: i / 6, eyes: 2 }));
  }
  out.push(pose({ hip: [-2, -23], lean: -4, head: [-3, 1], af: [11, -34], ab: [-17, -31], gf: -20, gb: 200, wind: -0.8, eyes: 0 })); // 21
  // 22-28 se le cortan los hilos y se desploma.
  const fall = { threads: false, eyes: 0, legs: 4 };
  out.push(pose({ ...fall, hip: [0, -19], head: [1, 1], af: [14, -14], ab: [-13, -13], gf: 20, gb: 160 }));
  out.push(pose({ ...fall, hip: [0, -13], lean: 2, head: [2, 3], af: [15, -5], ab: [-14, -5], gf: 5, gb: 175 }));
  for (const k of [0, 0.2, 0.4, 0.58, 0.8]) out.push(pose({ ...fall, hip: [0, -10], lean: 4, head: [4, 6], af: [15, -2], ab: [-14, -2], gf: 0, gb: 180, burn: k }));
  return out;
}

function arm(c, from, hand, ang, near) {
  const to = reach(from, hand, 15), e = joint(from, to, 7.6, 7.6, near ? -1 : 1);
  const t = { o: to, ang, flip: Math.cos((ang * Math.PI) / 180) < 0 };
  c.poly(t, [[2, -1.8], [15, -1.8], [20, -0.4], [15, 1.8], [2, 1.8]], (x, y) => (y > 0.2 || x > 17 ? C.X : Math.floor(x) % 6 === 2 ? C.V : near ? C.V : C.v));
  c.limb(e, to, 1.7, 1.4, WOOD);
  c.set(to[0], to[1], C.D);
  // Manga ancha hasta el codo.
  c.limb(from, add(e, [0, 1]), 2.2, 3.1, near ? SILKLIT : SILK);
  c.poly(t, [[-2, -1.1], [2, -1.1], [2, 1.1], [-2, 1.1]], C.k);
  c.poly(t, [[1, -2.6], [2.8, -2.6], [2.8, 2.6], [1, 2.6]], C.G);
  return to;
}

function draw(c, p) {
  const [hx, hy] = p.hip, sh = [hx + p.lean, hy - 8], w = Math.round(p.wind);
  const legs = () => [[-3, 0], [3, 1]].forEach(([x, i]) => {
    const kn = [hx + x + p.legs * 0.4, hy + (p.spin ? 5 : 13)], an = [hx + x + p.legs * (i ? 1 : 0.6) - 2 * w, Math.min(-1, hy + 20 - i)];
    if (hy > -14) return;
    c.limb(kn, an, 1.7, 1.4, WOOD);
    c.limb(an, add(an, [3, 1]), 1.6, 1.2, [C.w, C.W, C.X]);
  });
  let far, near;
  const front = p.depth >= 0;
  if (p.spin) {
    // Estela redonda de las dos cuchillas.
    for (const s of [0, 180]) for (let a = 0; a < 90; a++) {
      const q = ((a + s + p.ph * 360) * Math.PI) / 180;
      for (let r = 0; r < 3; r++) if (a > r * 28) c.set(sh[0] + Math.cos(q) * (37 - r), sh[1] + 1 + Math.sin(q) * (9 - r * 0.7), WIND[a > 62 ? 2 : a > 30 ? 1 : 0], false);
    }
  }
  far = arm(c, add(sh, [-6, 3]), p.ab, p.gb, false);
  if (p.spin && !front) near = arm(c, add(sh, [6, 3]), p.af, p.gf, true);
  legs();
  if (p.spin) c.stamp(SKIRT_OPEN, C, hx - 10, hy - 1);
  else c.stamp(SKIRT, C, hx - 8 - w, hy, { shear: 2 * w });
  c.stamp(TORSO, C, hx - 7, hy - 8, { shear: p.lean });
  const eyes = p.eyes === 0 ? ".kKKkWXWWWXWWk.." : p.eyes === 2 ? ".kKKkWlkWWklWk.." : null;
  const H = [sh[0] - 7 + p.head[0], sh[1] - 14 + p.head[1]];
  c.stamp(HEAD.map((r, j) => (eyes && j === 9 ? eyes : r)), C, H[0], H[1]);
  if (!near) near = arm(c, add(sh, [6, 3]), p.af, p.gf, true);
  c.outline();
  // Los hilos van sin contorno, por delante del vacio.
  if (p.threads) for (const [a, x] of [[far, far[0] * 0.55], [near, near[0] * 0.55], [[H[0] + 4, H[1]], H[0] + 4], [[H[0] + 9, H[1] + 3], H[0] + 11]])
    c.scan(0, -66, 0, a[1] - 2, (_, y) => {
      const t = (y + 66) / (a[1] + 66), X = lerp(x, a[0], t);
      const i = Math.floor(y + c.oy) * c.w + Math.floor(X + c.ox);
      if (y + c.oy >= 0 && !c.px[i]) c.set(X, y, y % 5 === 0 ? C.X : C.t, false);
    });
  if (p.burn) c.dissolve(p.burn, C.V);
}

module.exports = { poses, draw };
if (require.main === module) sheet(process.argv[2] || "assets/enemies/zonas/marioneta.png", poses(), 8, () => new Cel(84, 76, 42, 66, C.o), draw);

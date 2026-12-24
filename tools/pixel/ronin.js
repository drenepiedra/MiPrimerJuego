// Ronin del Campo: samurai de armadura azul, casco con media luna y katana.
// Pixel art a 96x68, guardado a x2. node tools/pixel/ronin.js y build_sprite_frames.gd
const { Cel, hex, lerp, add, frame, joint, reach, step, sheet } = require("./lib.js");

const C = {
  o: hex("#17111a"), k: hex("#251c26"),
  a: hex("#473a74"), A: hex("#4c70b4"), B: hex("#69a8dc"), D: hex("#8fdcf4"), E: hex("#d3f5fb"),
  h: hex("#43352f"), H: hex("#74624f"), I: hex("#a88f62"), J: hex("#e3cf9c"),
  r: hex("#9c4a3c"), g: hex("#c78a56"), G: hex("#f2cf8c"),
  v: hex("#8d7aa6"), w: hex("#cfc0de"), W: hex("#ffffff"), e: hex("#ff7a3c"),
};
const CLOTH = [C.h, C.H, C.I], BLUE = [C.a, C.A, C.B], LIT = [C.A, C.B, C.D];
const SLASH = ["#3b4f9a", "#5b93d6", "#93dcf6", "#eafcff"].map(hex);

const HEAD = [
  ".........DB....BA..",
  "........DB......BA.",
  "........DB......BA.",
  "........DBB....BBA.",
  ".....hhhaDBBBBBBA..",
  "...hhIIIhaDDDDBa...",
  "..hIIJIIHhaBBBah...",
  "..hIJIIHHHHaaaHHh..",
  ".hHIIHHHHHHHHHIJJh.",
  ".hHHHHhhhhhhIIJJIh.",
  "hAhHAhHokkkkkkkko..",
  "hHhHhHhokeWgkeWo...",
  "hAhHAhHorgGGGgGo...",
  ".hHhHhhorrgGGgro...",
  "..hhhh.aABBDBa.....",
  "........aABBa......",
];
const CHEST = [
  "...hHIIIHHh...",
  "..hHAABBBAAh..",
  "..hAABDDBBAh..",
  "..haaaaaaaah..",
  "..hAABDDBBAh..",
  "..hAABBBBAAh..",
  "..haaaaaaaah..",
  "...hABBDBAh...",
  "...hhhhhhhh...",
  "...hIJIIJIh...",
];
const SODE = [
  "..aABBBa...",
  ".aABDDDBAa.",
  ".aAABBDDDBa",
  "aaaaaAABBBa",
  "aABDDDaaaaa",
  ".aABBDDDBAa",
  ".gaaaABBBa.",
  "..gGGgaaaa.",
  "....rgGGg..",
];
const SODE_B = [ // la del otro lado, en sombra
  "..aAAAa.",
  ".aaABBAa",
  ".aaaaaaa",
  "aaAABBAa",
  "aaaaaaa.",
  "rggggr..",
];
const FAULD = [ // placa del faldar
  "aABDDBBAa",
  "aABBBBBAa",
  "aaaaaaaaa",
  "aABDDBBAa",
  "aABBBBBAa",
  "aaaaaaaaa",
  "rgGGGGGgr",
];
const HIPS = [
  ".aABBBa.",
  "aABDDBBa",
  "aaaaaaaa",
  "aABDDDBa",
  "aAABBBBa",
  "rgGGGGgr",
];
const FOOT = [".hHIHh....", "hHIIIIHh..", "hHHIIIIIHh", "gGGGGGGGGg"];
const HAND = [".gG.", "gGGg", "rgGg", ".rr."];

const pose = (o = {}) => ({
  hip: [0, -19], lean: 1, head: [0, 0], ff: [15, 0], fb: [-13, 0], grip: [-13, -25], ang: -90, flip: false,
  trail: null, eyes: 1, ph: 0, wind: 0, walk: false, burn: 0, ...o,
});

function poses() {
  const out = [];
  for (let i = 0; i < 4; i++) { // 0-3 en guardia
    const b = [0, 0, 1, 1][i];
    out.push(pose({ hip: [0, -19 + b], head: [0, i === 1 ? 1 : 0], grip: [-13, -25 + b], ph: i / 4 }));
  }
  for (let i = 0; i < 6; i++) { // 4-9 avanza
    const u = i / 6, b = Math.cos(u * 4 * Math.PI) > 0 ? 1 : 0;
    out.push(pose({ walk: true, hip: [0, -20 + b], lean: 3, ff: step(u, 11, 4), fb: step(u + 0.5, 11, 4), grip: [-11, -25 + b], ang: -102, ph: u, wind: 1 }));
  }
  out.push(pose({ hip: [-1, -18], lean: 0, grip: [-13, -27], ang: -108 })); // 10-12 aviso
  out.push(pose({ hip: [-3, -17], lean: -2, grip: [-16, -26], ang: -126, eyes: 2 }));
  out.push(pose({ hip: [-4, -16], lean: -3, grip: [-18, -26], ang: -142, eyes: 2 }));
  const cut = { ff: [19, 0], fb: [-17, 0], eyes: 2 };
  out.push(pose({ ...cut, hip: [3, -16], lean: 5, grip: [20, -24], ang: -28, trail: [-145, -28], wind: 1 })); // 13-15 tajo
  out.push(pose({ ...cut, hip: [4, -15], lean: 6, head: [1, 1], grip: [17, -18], ang: 14, trail: [-95, 14], wind: 1 }));
  out.push(pose({ ...cut, hip: [4, -15], lean: 5, grip: [15, -14], ang: 26 }));
  out.push(pose({ ...cut, hip: [4, -16], lean: 5, grip: [18, -20], ang: -8, flip: true, trail: [50, -8], wind: 1 })); // 16-18 de vuelta
  out.push(pose({ ...cut, hip: [4, -17], lean: 3, grip: [19, -26], ang: -62, flip: true, trail: [15, -62], wind: 1 }));
  out.push(pose({ ...cut, hip: [2, -18], lean: 1, grip: [17, -24], ang: -84, flip: true }));
  out.push(pose({ hip: [0, -18], lean: 0, grip: [13, -22], ang: -80, eyes: 2 })); // 19 desvia
  out.push(pose({ hip: [-2, -19], lean: -4, head: [-1, 1], ff: [11, 0], fb: [-13, 0], grip: [-3, -24], ang: -120, eyes: 0, wind: -1 })); // 20 golpe
  out.push(pose({ hip: [-1, -14], lean: 2, head: [1, 2], ff: [11, 0], fb: [-14, 0], grip: [14, -13], ang: 22, eyes: 0 })); // 21-25 cae
  for (const k of [0, 0.3, 0.55, 0.8]) out.push(pose({ hip: [-1, -10], lean: 4, head: [2, 4], ff: [10, 0], fb: [-14, 0], grip: [15, -8], ang: 10, eyes: 0, burn: k }));
  return out;
}

function leg(c, from, foot, side) {
  const an = add(foot, [0, -4]), kn = joint(from, an, 9, 9, side);
  c.limb(from, kn, 4.2, 3.4, CLOTH);
  c.limb(kn, an, 3, 2, side < 0 ? LIT : BLUE);
  c.limb(add(kn, [-1, 0]), add(kn, [1, 0]), 2.8, 2.8, side < 0 ? LIT : BLUE);
  const q = [lerp(kn[0], an[0], 0.42), lerp(kn[1], an[1], 0.42)];
  c.line1(add(q, [-2.4, 0]), add(q, [2, 0]), C.G);
  c.stamp(FOOT, C, foot[0] - (side < 0 ? 4 : 6), foot[1] - 4, { flip: side > 0 });
}

function arm(c, from, hand, near) {
  const to = reach(from, hand, 17.5), e = joint(from, to, 9, 9, 1);
  c.limb(from, e, 2.8, 2.5, CLOTH);
  c.limb(e, to, 2.7, 2.2, near ? LIT : BLUE, { pat: (s) => (Math.floor(s) === 6 ? C.G : null) });
  c.stamp(HAND, C, to[0] - 2, to[1] - 2);
}

function katana(c, p) {
  const t = { o: p.grip, ang: p.ang, flip: p.flip };
  c.poly(t, [[3, -1.6], [32, -1.6], [27, 1.5], [3, 1.5]], (x, y) => (y > -0.1 || x > 28 ? C.W : x > 10 && x < 21 ? C.w : C.v));
  c.poly(t, [[-6, -1.2], [2, -1.2], [2, 1.2], [-6, 1.2]], (x) => (Math.floor(x + 6) % 3 === 1 ? C.g : C.k));
  c.poly(t, [[1.2, -3.6], [3.2, -3.6], [3.2, 3.6], [1.2, 3.6]], (x) => (x > 2.2 ? C.D : C.A));
}

function draw(c, p) {
  const [hx, hy] = p.hip, sh = [hx + p.lean, hy - 11], f = frame({ o: p.grip, ang: p.ang, flip: p.flip });
  const w = Math.round(p.wind);
  if (p.trail) c.arc(add(sh, [0, 2]), p.trail[0], p.trail[1], 40, 11, SLASH);
  c.stamp(SODE_B, C, sh[0] - 11, sh[1] - 1);
  arm(c, add(sh, [-4, 2]), f.out([-4, 0]), false);
  leg(c, [hx - 3, hy + 1], p.fb, p.walk ? -1 : 1);
  leg(c, [hx + 3, hy + 1], p.ff, -1);
  c.stamp(HIPS, C, hx - 11 - w, hy, { shear: 2 });
  c.stamp(HIPS, C, hx + 3 - w, hy, { flip: true, shear: -2 });
  c.stamp(FAULD, C, hx - 4 - w, hy - 1, { shear: w });
  c.stamp(CHEST, C, hx - 7, hy - 11, { shear: p.lean });
  const rows = HEAD.map((r, j) => (j === 11 ? (p.eyes === 0 ? "hHhHhHhokkkgkkko..." : p.eyes === 2 ? "hHhHhHhoeeWgeeWo..." : r) : r));
  c.stamp(rows, C, sh[0] - 8 + p.head[0], sh[1] - 15 + p.head[1]);
  katana(c, p);
  arm(c, add(sh, [5, 3]), p.grip, true);
  c.stamp(SODE, C, sh[0] + 1, sh[1]);
  c.outline();
  if (p.burn) c.dissolve(p.burn, C.D);
}

module.exports = { poses, draw };
if (require.main === module) sheet(process.argv[2] || "assets/enemies/campo/ronin.png", poses(), 6, () => new Cel(96, 68, 48, 60, C.o), draw);

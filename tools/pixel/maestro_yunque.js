// Maestro del Yunque, jefe de Las Forjas: oni viejo de melena blanca con un horno en
// la barriga y un mazo como un yunque. Pixel art a 184x152, guardado a x2.
// node tools/pixel/maestro_yunque.js y build_zone_frames.gd
const { Cel, hex, lerp, add, frame, joint, reach, step, sheet } = require("./lib.js");

const C = {
  o: hex("#150a10"), k: hex("#22131b"), r: hex("#641c24"), R: hex("#9e322c"), S: hex("#cc5236"), T: hex("#ee864c"), U: hex("#ffb878"),
  h: hex("#7c7280"), H: hex("#c0b8bc"), I: hex("#f2eee6"), w: hex("#8c7a68"), W: hex("#d0c09c"), X: hex("#f6ecca"),
  y: hex("#ffb52e"), Y: hex("#fff2a0"),
  i: hex("#272531"), J: hex("#454354"), K: hex("#6d6c82"), L: hex("#a3a5b8"), M: hex("#dadce6"),
  b: hex("#33201c"), B: hex("#5a3a2a"), D: hex("#855c3a"), g: hex("#a06a26"), G: hex("#ecb84c"),
};
const EMBER = ["#7e1a1c", "#c8361e", "#f97226", "#ffb640", "#fff4b4"].map(hex);
const SKIN = [C.r, C.R, C.S], LITSKIN = [C.R, C.S, C.T], IRON = [C.i, C.J, C.K], LITIRON = [C.J, C.K, C.L];

const HEAD = [
  "..w......................w....",
  ".wW......................Ww...",
  ".wW......................Ww...",
  ".wXW....................WXw...",
  "..wXW.....hhhhhhh......WXw....",
  "..wXXW..hhHHHHHHHhh...WXXw....",
  "...wXXWhHHHIIIIIHHHhWWXXw.....",
  "....wXXHHIIIIIIIIIHHXXXw......",
  ".....wwHIIIIIIIIIIIHwww.......",
  "....hHHHIIhIIIIhIIIHHHh.......",
  "...hHHHIIhRSSTSShIIIHHHh......",
  "...hHHIIhRSSTTTSShIIHHHh......",
  "..hHHHIhkkRRSTRRkkhIIHHh......",
  "..hHHIIhRkkkSrSkkkRhIHHh......",
  "..hHHIhRSkyYkSkYykShIHHHh.....",
  ".hHHHIhRrSkkSTSkkSShIIHHh.....",
  ".hHHIIhRRSSSSTTSSSShhIHHh.....",
  ".hHHIhRRSSSSrTTrSSSSShHHh.....",
  ".hHHIhhHHHSSrrrrSHHHhhHHHh....",
  "hHHHIhHIIIHHHHHHHIIIHhIHHh....",
  "hHHIIhHIIkXkkkkXkIIIHhIHHh....",
  "hHHIIhHIIIkkkkkkkIIIIhIIHHh...",
  ".hHHIhhHIIIIIIIIIIIIHhhIHh....",
  ".hHHhh.hHIIIIIIIIIIIHh.hHh....",
  "..hHh..hHHIIHIIIHIIHHh..hh....",
  "..hh....hHIIHIIIHIIHh.........",
  "...h.....hHIIHIHIIHh..........",
  ".........hhHIIHIIHh...........",
  "...........hHIIIHh............",
  "............hHIHh.............",
  ".............hhh..............",
];
const PAULDRON = [
  "....M......M......",
  "...LM..M..LM...M..",
  "...LMi.LM.iLM.LM..",
  "..iiLLKKLLKKLiLi..",
  ".iJKLMMLLLLKKKJii.",
  ".iKLMLLLLLKKKKJJi.",
  "iJKLLLKKKKKKJJJJJi",
  "iJKKGKKKGKKKGJJGJi",
  "iiiiiiiiiiiiiiiiii",
  "iJKLLLKKKKKKJJJJJi",
  ".iJKKKKKKKKJJJJJi.",
  ".igGgGgGgGgGgGgGi.",
];
const ROPE = [
  ".hHIHhHIHhHIHhHIHhHIHhHIHhHIHhHIHh.",
  "hHIHhHIHhHIHhHIHhHIHhHIHhHIHhHIHhHh",
  "HIHhHIHhHIHhHIHhHIHhHIHhHIHhHIHhHIh",
  "hHhHIHhHIHhHIHhHIHhHIHhHIHhHIHhHIh.",
  ".hhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhhh.",
];
const APRON = [
  "bBDDDBbBDDDDDBbBDDDDBbBDDDBb",
  "bBDDDBbBDDDDDBbBDDDDBbBDDDBb",
  "bBDDBBbBDDDDDBbBDDDDBbBBDDBb",
  "bBDDBBbBDDDDBBbBDDDBBbBBDDBb",
  "bBDDDBbBDDDDDBbBDDDDBbBDDDBb",
  "bBDDDBbBBDDDDBbBDDDDBbBDDBBb",
  "bBBDDBbBBDDDBBbBBDDDBbBDDBBb",
  "bBBDBBbBBBDDBBbBBDDBBbBBDBBb",
  "bbBBBb.bBBBBBb.bBBBBb.bBBBbb",
  ".bbBb...bBbBb...bBbb...bBb..",
];
const FOOT = ["...iJKKi......", "..iJKLLKi.....", ".iJKLMLKKJi...", "iJJKLLLKKKJJi.", "iJKKLLKKKKKKJi", "iiiiiiiiiiiiii"];
const FIST = ["..RSTS..", ".RSTTTS.", "RSTTSTSR", "RSRSRSRR", ".rRrRrr.", "..rrrr.."];

const pose = (o = {}) => ({
  hip: [0, -27], lean: 1, head: [0, 0], ff: [16, 0], fb: [-15, 0], grip: [29, -40], ang: -64, flip: false, two: true, hb: [-26, -34],
  trail: null, eyes: 1, ph: 0, wind: 0, walk: false, heat: 0, burn: 0, behind: false, ...o,
});

function poses() {
  const out = [];
  for (let i = 0; i < 6; i++) { // 0-5 respira y el horno late
    const b = [0, 0, 1, 1, 1, 0][i];
    out.push(pose({ hip: [0, -27 + b], head: [0, [0, 1, 1, 0, 0, 0][i]], grip: [29, -40 + b], ph: i / 6, heat: [0, 0, 1, 1, 0, 0][i] }));
  }
  for (let i = 0; i < 8; i++) { // 6-13 camina con el mazo al hombro
    const u = i / 8, b = Math.round(1.3 * Math.cos(u * 4 * Math.PI));
    out.push(pose({ walk: true, behind: true, hip: [0, -28 + b], lean: 5, head: [1, b > 0 ? 1 : 0], ff: step(u, 14, 6), fb: step(u + 0.5, 14, 6), grip: [27, -46 + b], ang: -146, two: false, hb: [-22, -36 - b], ph: u, wind: 0.5 }));
  }
  [[-1, 0, [27, -66], -84], [-3, -2, [26, -78], -104], [-5, -4, [22, -86], -122], [-6, -5, [20, -88], -132]].forEach((q, i) => // 14-17 alza
    out.push(pose({ hip: [q[0], -26], lean: q[1], ff: [19, 0], fb: [-17, 0], grip: q[2], ang: q[3], eyes: i > 1 ? 2 : 1, heat: i > 1 ? 1 : 0, ph: i / 6 })));
  const hit = { ff: [26, 0], fb: [-22, 0], eyes: 2, heat: 1 };
  out.push(pose({ ...hit, hip: [5, -25], lean: 9, grip: [46, -58], ang: -26, trail: [-140, -26], wind: 1.1 })); // 18-20 mazazo
  out.push(pose({ ...hit, hip: [7, -22], lean: 13, head: [2, 3], grip: [45, -32], ang: 16, trail: [-88, 16], wind: 1.2 }));
  out.push(pose({ ...hit, hip: [7, -22], lean: 12, head: [2, 3], grip: [45, -31], ang: 18, eyes: 1, wind: 0.5 }));
  // 21-23 recoge el mazo atras.
  out.push(pose({ hip: [-1, -26], lean: 1, ff: [18, 0], fb: [-18, 0], grip: [24, -36], ang: -120, ph: 0.1 }));
  out.push(pose({ hip: [-3, -25], lean: -2, ff: [20, 0], fb: [-20, 0], grip: [16, -36], ang: -160, behind: true, eyes: 2, ph: 0.2 }));
  out.push(pose({ hip: [-5, -24], lean: -4, ff: [21, 0], fb: [-21, 0], grip: [10, -34], ang: -174, behind: true, eyes: 2, ph: 0.3, heat: 1 }));
  // 24-26 barrido a la altura del pecho.
  out.push(pose({ ...hit, hip: [4, -25], lean: 6, grip: [45, -40], ang: 24, flip: true, trail: [58, 24], wind: 1.2 }));
  out.push(pose({ ...hit, hip: [6, -25], lean: 7, grip: [47, -48], ang: -12, flip: true, trail: [70, -12], wind: 1.2 }));
  out.push(pose({ ...hit, hip: [5, -26], lean: 4, grip: [40, -58], ang: -48, flip: true, eyes: 1, wind: 0.5 }));
  for (let i = 0; i < 4; i++) // 27-30 ruge: el horno a tope
    out.push(pose({ hip: [-1, -25 - (i % 2)], lean: -3, head: [-1, -1], ff: [21, 0], fb: [-20, 0], two: false, grip: [31, -32], ang: -48, hb: [-34, -46 - (i % 2) * 2], eyes: 2, heat: 1 + (i % 2) + (i > 1 ? 1 : 0), ph: i / 4, wind: -0.3 }));
  out.push(pose({ hip: [-4, -27], lean: -6, head: [-3, 1], ff: [13, 0], fb: [-17, 0], two: false, grip: [26, -38], ang: -92, hb: [-32, -44], eyes: 0, wind: -0.8 })); // 31
  // 32-39 hinca la rodilla, apaga el horno y se deshace.
  [[-26, 0, 0], [-20, 0, 0], [-16, 0, 0], [-15, 0, 0], [-15, 0, 0.2], [-15, 0, 0.4], [-15, 0, 0.6], [-15, 0, 0.82]].forEach(([y, , burn], i) =>
    out.push(pose({ hip: [-2, y], lean: Math.min(10, 1 + i * 3), head: [Math.min(3, i), Math.min(6, 1 + i * 2)], ff: [18, 0], fb: [-24, 0], grip: [38, i < 1 ? -34 : i < 2 ? -22 : -13], ang: i < 1 ? -20 : 4, eyes: 0, heat: -1, burn })));
  return out;
}

function leg(c, from, foot, side) {
  const an = add(foot, [0, -5]), kn = joint(from, an, 13, 12.5, side);
  c.limb(from, kn, 7.4, 6, [C.b, C.B, C.B]);
  c.limb(kn, an, 5.6, 4, side < 0 ? LITIRON : IRON, { pat: (s) => (Math.floor(s) === 5 ? C.G : Math.floor(s) === 6 ? C.g : null) });
  c.limb(add(kn, [-1, 0]), add(kn, [1, 0]), 4.6, 4.6, side < 0 ? LITIRON : IRON);
  c.stamp(FOOT, C, foot[0] - (side < 0 ? 5 : 8), foot[1] - 6, { flip: side > 0 });
}

function arm(c, from, hand, near) {
  const to = reach(from, hand, 33), e = joint(from, to, 17, 16.5, 1);
  const up = near ? LITSKIN : SKIN, iron = near ? LITIRON : IRON;
  c.limb(from, e, 7.6, 6, up);
  c.limb(e, to, 6.6, 5, iron, { pat: (s) => { const q = Math.floor(s); return q === 3 || q === 11 ? C.i : q === 7 ? C.G : null; } });
  c.stamp(FIST, C, to[0] - 4, to[1] - 3);
}

function hammer(c, p) {
  const t = { o: p.grip, ang: p.ang, flip: p.flip }, L = 33;
  c.poly(t, [[-18, -2.4], [L, -2.4], [L, 2.4], [-18, 2.4]], (x, y) => (Math.floor(x + 18) % 9 < 3 ? (y < 0 ? C.B : C.b) : y < -0.6 ? C.D : C.B));
  c.poly(t, [[-22, -3.6], [-17, -3.6], [-17, 3.6], [-22, 3.6]], (x, y) => (y < 0 ? C.G : C.g));
  // Cabeza de yunque: cuello estrecho, cuerpo de hierro y cara al rojo.
  c.poly(t, [[L - 10, -15], [L + 12, -15], [L + 12, -9], [L + 8, -5], [L + 8, 4], [L + 13, 9], [L - 11, 9], [L - 6, 4], [L - 6, -5], [L - 10, -9]], (x, y) => {
    const u = x - L;
    if (y < -12.6) return C.M;
    if (u < -7 && (y < -9 || y > 5)) return C.L;
    if (Math.hypot(u - 1, y + 1) < 4.4) return Math.hypot(u - 1, y + 1) < 2 ? EMBER[3] : C.G;
    if (Math.abs(y + 8.6) < 0.8 || Math.abs(y - 5) < 0.8) return C.i;
    return u > 6 ? C.i : u > 0 ? C.J : u > -4 ? C.K : C.L;
  });
  c.poly(t, [[L - 13, 9], [L + 15, 9], [L + 15, 16], [L - 13, 16]], (x, y) => (y > 14 ? EMBER[4] : y > 12.4 ? EMBER[3] : y > 10.6 || Math.floor(x) % 6 === 0 ? EMBER[2] : EMBER[1]));
}

function body(c, hx, hy, lean) {
  // Tronco en tres masas: barriga, pecho y pectorales. Tonos planos.
  const at = (x, y) => [hx + x + (lean * (hy - (hy + y))) / 30, hy + y];
  const mass = (x, y, rx, ry, sep) => {
    const [x0, y0] = at(x, y);
    c.begin();
    c.scan(x0 - rx, y0 - ry, x0 + rx, y0 + ry, (X, Y, px, py) => {
      const u = (px - x0) / rx, v = (py - y0) / ry;
      if (u * u + v * v > 1) return;
      const k = Math.hypot(u + 0.4, v + 0.5);
      c.set(X, Y, k < 0.34 ? C.T : k < 0.86 ? C.S : k < 1.2 ? C.R : C.r);
    });
    c.end(sep);
  };
  mass(-1, -25, 20, 12, C.o);
  mass(1, -9, 20, 16, C.r);
  mass(-8, -26, 10, 7, C.r);
  mass(9, -26, 10, 7, C.r);
  const s = at(-14, -12);
  c.line1(s, add(s, [6, 7]), C.r); c.line1(add(s, [1, 0]), add(s, [7, 7]), C.U); // cicatriz
}

function furnace(c, x0, y0, p) {
  c.begin();
  c.scan(x0 - 12, y0 - 11, x0 + 12, y0 + 11, (x, y, px, py) => {
    const u = px - x0, v = py - y0, d = Math.hypot(u, v * 1.08);
    if (d > 11.4) return;
    if (d > 8.4) { const k = (u * -0.55 + v * -0.83) / d; c.set(x, y, d > 10.6 ? C.i : k > 0.4 ? C.L : k > -0.3 ? C.K : C.J); return; }
    if (Math.abs(Math.floor(u) % 4) === 0) { c.set(x, y, p.heat > 1 ? C.B : C.i); return; }
    if (p.heat < 0) { c.set(x, y, v > 4 ? EMBER[0] : C.k); return; }
    const f = (v + 8) / 16 + 0.16 * Math.sin(u * 1.1 + p.ph * 12.56) + 0.14 * p.heat;
    c.set(x, y, EMBER[Math.max(0, Math.min(4, Math.floor(f * 4.6)))]);
  });
  c.end();
  for (const [x, y] of [[-10, 0], [9, 0], [0, -10], [0, 9]]) c.set(x0 + x, y0 + y, C.G);
}

function draw(c, p) {
  const [hx, hy] = p.hip, sh = [hx + p.lean, hy - 31], f = frame({ o: p.grip, ang: p.ang, flip: p.flip });
  if (p.trail) c.arc(add(sh, [6, 4]), p.trail[0], p.trail[1], 68, 19, EMBER);
  for (let i = 0; i < 5; i++) { // melena por la espalda
    const s = Math.round(1.6 * Math.sin(2 * Math.PI * (p.ph + i * 0.17)));
    const m = add(sh, [-17 + i * 2 - 8 * p.wind, 6]);
    c.limb(add(sh, [-6, -10]), m, 5, 4, [C.h, C.H, C.I], { sep: C.h });
    c.limb(m, add(sh, [-24 + i * 4 + s - 13 * p.wind, 29 - i * 3 - 6 * Math.abs(p.wind)]), 4, 0.6, [C.h, C.H, C.I], { sep: null });
  }
  arm(c, add(sh, [-17, 5]), p.two ? f.out([-12, 0]) : p.hb, false);
  leg(c, [hx - 8, hy + 3], p.fb, p.walk ? -1 : 1);
  leg(c, [hx + 8, hy + 3], p.ff, -1);
  body(c, hx, hy, p.lean);
  furnace(c, hx + 4 + Math.round(p.lean * 0.3), hy - 10, p);
  const w = Math.round(p.wind);
  c.stamp(APRON, C, hx - 14 - w, hy + 2, { shear: w });
  c.stamp(ROPE, C, hx - 17, hy + 1);
  if (p.behind) hammer(c, p);
  const eyes = p.eyes === 0 ? { ...C, y: C.r, Y: C.k } : p.eyes === 2 ? { ...C, y: C.Y } : C;
  const rows = p.heat > 1 ? HEAD.map((r, j) => (j === 20 || j === 21 ? r.replace("kkkk", "yYYy") : r)) : HEAD;
  c.stamp(rows, eyes, sh[0] - 12 + p.head[0], sh[1] - 24 + p.head[1]);
  if (!p.behind) hammer(c, p);
  arm(c, add(sh, [17, 7]), p.grip, true);
  c.stamp(PAULDRON, C, sh[0] + 9, sh[1] - 5);
  c.outline();
  if (p.heat > 0) for (let i = 0; i < 6 * p.heat; i++) {
    const h = (n) => { const q = Math.sin((i + 1) * 71.3 + n * 41.7) * 9973; return q - Math.floor(q); }, u = (h(1) + p.ph) % 1;
    c.set(hx + lerp(-18, 30, h(2)), lerp(hy - 4, hy - 62, u), EMBER[u > 0.6 ? 2 : 3 + (i % 2)], false);
  }
  if (p.burn) c.dissolve(p.burn, EMBER[3]);
}

module.exports = { poses, draw };
if (require.main === module) sheet(process.argv[2] || "assets/enemies/zonas/maestro_yunque.png", poses(), 8, () => new Cel(184, 152, 84, 141, C.o), draw);

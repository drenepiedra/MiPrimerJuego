// Portaestandarte, jefe del Campo de las Banderas Rotas: oni rojo de cuernos
// amarillos con espadon. Pixel art a 160x120, guardado a x2 (celda de 320x240).
// node tools/pixel/oni.js   y luego tools/build_sprite_frames.gd
const { Cel, hex, lerp, add, frame, joint, reach, step, sheet } = require("./lib.js");

const C = {
  o: hex("#120b14"), k: hex("#1f1724"), K: hex("#32263a"), j: hex("#4b3a54"),
  r: hex("#5c1a1e"), R: hex("#8f2a2b"), S: hex("#b93a34"), T: hex("#de6a48"),
  m: hex("#30203a"), M: hex("#4b3257"), N: hex("#6d4c7a"),
  y: hex("#b88a1c"), Y: hex("#f8dc3a"), W: hex("#f6ecc4"),
  b: hex("#5f3827"), B: hex("#98603a"), c: hex("#a89878"), D: hex("#e2d6b4"),
};
const EMBER = ["#8e1f22", "#d8452a", "#f7923a", "#ffd873", "#fff6d2"].map(hex);
const BLACK = [C.k, C.K, C.j], RED = [C.r, C.R, C.S];

// Cara y cuernos; la melena (MANE) va debajo.
const FACE = [
  ".YY..........YY.",
  "YY............YY",
  "YY............YY",
  "YYy..........yYY",
  ".YYy........yYY.",
  ".yYYymMMMMmyYYy.",
  "..yYYSSSTTSYYy..",
  "...rRSSSTTTSS...",
  "...rkkSSTTSkk...",
  "...rSkkSSSkkS...",
  "...rRYYkSkYYS...",
  "...rRSSSSTSSS...",
  "...rRSrSTTSrS...",
  "...kkkkrrrkkk...",
  "...kWkkkkkkWk...",
  "...kWkSSSSkWk...",
  "....kkkTTkkk....",
  ".....kkkkkk.....",
  "......kkkk......",
  ".......kk.......",
];
// Peto de laminas con remaches; el cuello lo tapa la melena.
const CHEST = [
  "..rRRRRRSSSSSSSSRR..",
  ".rRRRRRSSSSSSSSSSRR.",
  ".rRRRRSSSSTTTTSSSRR.",
  ".rRRRRSSSSSTTSSSSRR.",
  ".rrrrrrrrrrrrrrrrrr.",
  ".rRRkRRSkSSSkSSkSR..",
  "..rRRRSSSSSSSSSSSR..",
  "..rrrrrrrrrrrrrrrr..",
  "..rRkRRSkSSSkSSkR...",
  "..rRRRSSSSSSSSSSR...",
  "..rrrrrrrrrrrrrrr...",
  "...rRRSkSSSkSSkR....",
  "...rRRSSSSSSSSSR....",
  "...kkkkkkkkkkkkk....",
];
// Melena revuelta: cae por los hombros y sobre el peto en picos.
const MANE = [
  "..............mMMMMMm.........",
  "...........mMMMNNMMMMMm.......",
  ".........mMMNNMMMMMMMMMm......",
  "........mMNNMMMMMMMMMMMMm.....",
  ".......mMNMMMMMMMMMMMMMMm.....",
  ".....mmMMMMMMMMMMMMMMMMMm.....",
  "......mMNMMMMMMMMMMMMMMMm.....",
  ".....mMNMMNMMMMMMMMMMMMMMm....",
  "...mmMMMMNMMMMMMMMMMMMMMMm....",
  "....mMNMMNMMMMMMMMMMMMMMMMm...",
  "...mMNMMNMMMMMMMMMMMMMMMMMm...",
  "..mMMMMMNMMMMMMMMMMMMMMMMMMm..",
  "mmMMNMMMMMNMMMMMMMMMMMMMNMMm..",
  ".mMNMMMMMNMMMMMMMMMMMMMMMNMMm.",
  "mMMMMNMMMNMMMMMMMMMMMNMMMMMMMm",
  ".mMMNMMmMMMMNMMMMMMMMNMMmMMMm.",
  "mMNMMm.mMMNMMMNMMMNMMMMm.mMMMm",
  ".mMm..mMMNMMMNMMMMNMMMm...mMm.",
  "mMm....mMMmMMMNMMNMMmMMm...mm.",
  ".m......mm.mMMMNMMMm.mm.......",
  "............mMMNMMm...m.......",
  ".............mMNMm............",
  "..............mMm.............",
  "...............m..............",
];
const SODE = [ // hombrera
  "..RSSSSR..",
  ".rRSTTSSR.",
  ".RkRSkSSkR",
  "rrrrrrrrrr",
  "rRkRSkSSkR",
  "rRRRSSSSSR",
  "rrrrrrrrrr",
  "rRkRSkSSk.",
  "cBcBcBcBc.",
];
const PLATE = [ // placa central del faldar
  "rRSSSSSSR",
  "rRkSkSkSR",
  "rrrrrrrrr",
  "rRSSSSSSR",
  "rRkSkSkSR",
  "rrrrrrrrr",
  "rRSSSSSSR",
  "rRkSkSkSR",
  "rrrrrrrrr",
  ".RSSSSSR.",
  "..bBBBb..",
];
const SIDE = [ // placa lateral
  "rRRSSSR.",
  "rRkRkSRR",
  "rrrrrrrr",
  "rRRSSSSR",
  "rRkRkSkR",
  ".rrrrrrr",
  ".rRRSSSR",
  "..bBBBb.",
];
const FOOT = [
  "..rSSR....",
  ".rRSSSRR..",
  "rRSSTTSSSR",
  "rrRYrRYrRY",
];
const FIST = [ // garra alzada
  ".y.y.y..",
  "yYkYkYky",
  ".kKkKkKk",
  ".kKKKKKk",
  "..kKKKk.",
  "..kkkk..",
];
const GRIP = [ // puño cerrado
  ".kKKk.",
  "kKjKKk",
  "yKyKyk",
  ".kkkk.",
];
const HEM = ["cDcDcDcDcDcDc", "DcDcDcDcDcDcD"]; // cuerda sagrada

const GROUND = 0;
const pose = (o = {}) => ({
  hip: [0, -31], lean: 1, head: [0, 0], ff: [17, 0], fb: [-17, 0], walk: false, grip: [-19, -29], ang: 0, flip: false,
  two: false, behind: true, hb: [25, -55], trail: null, eyes: 1, ph: 0, wind: 0, burn: 0, aura: 0, ...o,
});

function poses() {
  const out = [];
  // 0-5 en guardia: respira, y la garra se abre arriba.
  for (let i = 0; i < 6; i++) {
    const b = [0, 0, 1, 1, 1, 0][i], c = [0, 1, 1, 0, 0, 0][i];
    out.push(pose({ hip: [0, -31 + b], head: [0, c], grip: [-19, -29 + b], hb: [26, -58 + c], ph: i / 6 }));
  }
  // 6-13 camina con peso, el espadon arrastrado atras.
  for (let i = 0; i < 8; i++) {
    const u = i / 8, b = Math.round(1.2 * Math.cos(u * 4 * Math.PI));
    out.push(pose({ hip: [1, -31 + b], lean: 5, head: [1, b > 0 ? 1 : 0], ff: step(u, 13, 6), fb: step(u + 0.5, 13, 6), walk: true, behind: false, grip: [8, -26 + b], ang: 164, flip: true, hb: [-17, -29 - b], ph: u, wind: 0.8 }));
  }
  // 14-16 alza el espadon sobre el hombro.
  const up = { behind: false, two: true };
  out.push(pose({ ...up, hip: [-1, -30], lean: 0, grip: [17, -48], ang: -112, ph: 0 }));
  out.push(pose({ ...up, hip: [-3, -29], lean: -2, grip: [17, -60], ang: -130, ph: 0.1, eyes: 2 }));
  out.push(pose({ ...up, hip: [-4, -28], lean: -4, grip: [14, -64], ang: -142, ff: [15, 0], fb: [-15, 0], ph: 0.2, eyes: 2 }));
  // 17-20 tajo hacia abajo.
  const cut = { ...up, ff: [20, 0], fb: [-17, 0], eyes: 2 };
  out.push(pose({ ...cut, hip: [4, -28], lean: 7, grip: [23, -44], ang: -28, trail: [-150, -28], ph: 0.1, wind: 1.2 }));
  out.push(pose({ ...cut, hip: [6, -26], lean: 9, head: [1, 1], grip: [23, -30], ang: 18, trail: [-100, 18], ph: 0.3, wind: 1.3 }));
  out.push(pose({ ...cut, hip: [6, -26], lean: 9, head: [1, 1], grip: [21, -24], ang: 30, ph: 0.5, wind: 0.7 }));
  out.push(pose({ ...cut, hip: [5, -27], lean: 7, grip: [19, -24], ang: 28, ph: 0.6, wind: 0.3, eyes: 1 }));
  // 21-24 tajo de vuelta.
  out.push(pose({ ...cut, hip: [4, -26], lean: 6, grip: [17, -22], ang: 34, flip: true, ph: 0, wind: 0.3 }));
  out.push(pose({ ...cut, hip: [6, -28], lean: 6, grip: [25, -36], ang: -20, flip: true, trail: [52, -20], ph: 0.2, wind: 1 }));
  out.push(pose({ ...cut, hip: [5, -30], lean: 3, grip: [19, -48], ang: -68, flip: true, trail: [10, -68], ph: 0.3, wind: 0.7 }));
  out.push(pose({ ...cut, hip: [3, -31], lean: 1, grip: [14, -48], ang: -92, flip: true, ph: 0.4, wind: 0.2, eyes: 1 }));
  // 25-28 se agacha con el espadon atras.
  const low = { behind: false, two: true, flip: true };
  out.push(pose({ ...low, hip: [0, -29], lean: 3, grip: [4, -27], ang: 160, ph: 0 }));
  out.push(pose({ ...low, hip: [-3, -25], lean: 7, head: [1, 1], ff: [17, 0], fb: [-18, 0], grip: [-2, -23], ang: 170, ph: 0.1, eyes: 2 }));
  out.push(pose({ ...low, hip: [-5, -22], lean: 10, head: [2, 2], ff: [18, 0], fb: [-20, 0], grip: [-6, -20], ang: 174, ph: 0.2, eyes: 2, aura: 1 }));
  out.push(pose({ ...low, hip: [-5, -21], lean: 10, head: [2, 2], ff: [18, 0], fb: [-20, 0], grip: [-7, -19], ang: 176, ph: 0.3, eyes: 2, aura: 2 }));
  // 29-31 embestida: zancada larga, hoja al frente.
  const dash = { behind: false, two: false, eyes: 2 };
  out.push(pose({ ...dash, hip: [5, -23], lean: 13, head: [3, 3], ff: [25, 0], fb: [-24, -2], grip: [27, -34], ang: -4, hb: [-16, -36], wind: 2, ph: 0.1 }));
  out.push(pose({ ...dash, hip: [5, -22], lean: 13, head: [3, 3], ff: [26, 0], fb: [-25, -3], grip: [28, -34], ang: -5, hb: [-17, -38], wind: 2.1, ph: 0.4 }));
  out.push(pose({ ...dash, hip: [4, -24], lean: 9, head: [1, 1], ff: [21, 0], fb: [-20, 0], grip: [24, -35], ang: -9, hb: [-16, -33], wind: 0.9, ph: 0.6 }));
  // 32-35 alza el espadon al cielo.
  for (let i = 0; i < 4; i++) {
    const t = Math.min(1, (i + 1) / 3);
    out.push(pose({ behind: false, hip: [0, -31 - Math.round(t)], lean: Math.round(1 - 2 * t), grip: [Math.round(lerp(14, 16, t)), Math.round(lerp(-32, -52, t))], ang: lerp(-60, -84, t), hb: [-18, -30], eyes: 2, aura: t * 2, ph: i * 0.12 }));
  }
  // 36-37 lo baja señalando al frente.
  out.push(pose({ behind: false, hip: [3, -28], lean: 6, ff: [18, 0], fb: [-15, 0], grip: [25, -42], ang: -5, hb: [-17, -31], trail: [-86, -5], eyes: 2, wind: 0.9, ph: 0.5 }));
  out.push(pose({ behind: false, hip: [3, -28], lean: 6, ff: [18, 0], fb: [-15, 0], grip: [25, -41], ang: -3, hb: [-17, -31], eyes: 2, wind: 0.4, ph: 0.6 }));
  // 38 golpe recibido.
  out.push(pose({ behind: false, hip: [-3, -30], lean: -6, head: [-2, 1], ff: [11, -2], fb: [-15, 0], grip: [9, -34], ang: -115, hb: [-22, -40], eyes: 0, wind: -0.7 }));
  // 39-46 muerte: se apoya en el espadon, cae de rodillas y se deshace.
  const fall = { behind: false, two: true, eyes: 0 };
  out.push(pose({ ...fall, hip: [-3, -27], lean: -3, grip: [15, -34], ang: -100, eyes: 2, wind: -0.5 }));
  out.push(pose({ ...fall, hip: [-2, -20], lean: 3, head: [1, 1], ff: [13, 0], fb: [-18, 0], grip: [21, -48], ang: 88, eyes: 1 }));
  out.push(pose({ ...fall, hip: [-2, -15], lean: 5, head: [2, 3], ff: [13, 0], fb: [-20, 0], grip: [20, -47], ang: 88 }));
  for (const k of [0, 0, 0.3, 0.55, 0.8]) out.push(pose({ ...fall, hip: [-2, -14], lean: 7, head: [3, 5], ff: [13, 0], fb: [-20, 0], grip: [20, -47], ang: 88, burn: k }));
  // 47-50 duelo: planta los pies y llama con la garra.
  for (let i = 0; i < 4; i++) out.push(pose({ hip: [0, -28], lean: 2, ff: [19, 0], fb: [-19, 0], grip: [-19, -26], hb: [[27, -54], [29, -56], [27, -58], [26, -56]][i], eyes: 2, aura: 1, ph: i / 4 }));
  // 51-53 giro.
  out.push(pose({ ...cut, hip: [2, -26], lean: 5, grip: [21, -29], ang: 6, ph: 0.1, wind: 1.2 }));
  out.push(pose({ ...cut, hip: [-1, -26], lean: -4, grip: [-15, -30], ang: 177, flip: true, ph: 0.4, wind: -1.2 }));
  out.push(pose({ ...cut, hip: [3, -26], lean: 6, grip: [22, -31], ang: -4, ph: 0.7, wind: 1 }));
  return out;
}

function blade(c, p) {
  const t = { o: p.grip, ang: p.ang, flip: p.flip }, f = frame(t);
  // Tira de tela en el pomo, cuelga siempre hacia abajo.
  const end = f.out([-11, 0]);
  c.limb(end, add(end, [-1, 8]), 1.3, 0.8, [C.b, C.b, C.B]);
  c.poly(t, [[4, -3], [47, -3], [49, -5], [50, -9], [52, -9], [53, -3], [48, 3], [4, 3]], (x, y) => {
    if (x > 47 && y < -3) return C.T;
    const cut = x > 45 ? (x - 45) * 0.7 : 0;
    if (y > 2 - cut) return C.T;
    if (y > -0.2 - cut) return C.S;
    return Math.floor(x) % 8 === 2 && x < 32 && y < -1 ? C.y : C.r;
  });
  c.poly(t, [[-12, -1.6], [4, -1.6], [4, 1.6], [-12, 1.6]], (x) => (Math.floor(x + 12) % 4 < 2 ? C.B : C.b));
  c.poly(t, [[1.6, -5], [3.4, -6.4], [5.4, -4.6], [5.4, 4.6], [3.4, 6.4], [1.6, 5]], (x, y) => (Math.abs(y) < 1 ? C.Y : x < 3 ? C.N : C.M));
  c.poly(t, [[-14, -2.4], [-11, -2.4], [-11, 2.4], [-14, 2.4]], C.M);
}

function arm(c, from, hand, side, stampHand) {
  const to = reach(from, hand, 24.5), e = joint(from, to, 12.5, 12.5, side);
  c.limb(from, e, 4.4, 3.8, BLACK);
  c.limb(e, to, 4.2, 3.2, RED, { pat: (s, v) => (s > 1 && Math.floor(s) % 4 === 0 ? C.r : Math.floor(s) % 4 === 2 && Math.abs(v) < 0.75 && Math.floor(v * 3) % 2 === 0 ? C.r : null) });
  stampHand(to);
}

function leg(c, from, foot, side) {
  const ankle = add(foot, [0, -4]), kn = joint(from, ankle, 16, 14.5, side);
  c.limb(from, kn, 6.4, 5, BLACK);
  // Pantorrilla negra con vendas; la espinillera solo cubre el lado de fuera.
  c.limb(kn, ankle, 4.2, 2.4, BLACK, { pat: (s, v) => (v * side < -0.1 ? (s > 1 && Math.floor(s) % 5 === 1 ? C.r : v * side < -0.62 ? C.S : C.R) : Math.floor(s) % 6 > 3 ? C.M : null) });
  c.limb(add(kn, [-side, -1]), add(kn, [-side, 0.6]), 3.2, 3, RED);
  c.stamp(FOOT, C, foot[0] - (side < 0 ? 3 : 6), foot[1] - 4, { flip: side > 0 });
}

function flag(c, sh, p) {
  // Jirones de su bandera, atados a la espalda.
  const w = p.wind;
  [[-9, 34, 3.2], [-6, 27, 3], [-3, 38, 3.4], [2, 25, 3]].forEach(([x, long, r], i) => {
    const sway = Math.round(1.5 * Math.sin(2 * Math.PI * (p.ph + i * 0.22)));
    const top = add(sh, [x, 0]), mid = add(sh, [x - 5 - 7 * w, long * 0.5 - 2 * Math.abs(w)]);
    const tip = add(sh, [x - 8 + sway - 15 * w, Math.min(-sh[1] - 3, long * (1 - 0.22 * Math.abs(w)))]);
    c.limb(top, mid, r, r + 0.6, [C.r, C.r, C.R]);
    c.limb(mid, tip, r + 0.4, 0.9, [C.r, C.r, C.R], { sep: null });
  });
}

function draw(c, p) {
  const [hx, hy] = p.hip, sh = [hx + p.lean, hy - 21], f = frame({ o: p.grip, ang: p.ang, flip: p.flip });
  if (p.trail) c.arc(add(sh, [1, 4]), p.trail[0], p.trail[1], 61, 17, EMBER);
  flag(c, sh, p);
  // Mechones largos que el movimiento echa atras.
  if (Math.abs(p.wind) > 0.5) for (let i = 0; i < 4; i++)
    c.limb(add(sh, [-6, -9 + i * 4]), add(sh, [-13 - 4 * p.wind + (i % 2) * 4, -5 + i * 5 + Math.round(1.4 * Math.sin(2 * Math.PI * (p.ph + i * 0.2)))]), 4, 0.4, [C.m, C.m, C.M], { sep: null });
  if (p.behind) blade(c, p);
  const back = p.behind ? p.grip : p.two ? f.out([-8, 0]) : p.hb;
  const grip = (h) => c.stamp(GRIP, C, h[0] - 3, h[1] - 2);
  arm(c, add(sh, [-11, 4]), back, 1, grip);
  leg(c, [hx - 5, hy + 2], p.fb, p.walk ? -1 : 1);
  leg(c, [hx + 5, hy + 2], p.ff, -1);
  const w = Math.round(p.wind);
  c.stamp(SIDE, C, hx - 13 - w, hy - 1, { shear: 2 });
  c.stamp(SIDE, C, hx + 5 - w, hy - 1, { flip: true, shear: -2 });
  c.stamp(CHEST, C, hx - 10, hy - 14, { shear: Math.round(p.lean * 0.65) });
  c.stamp(PLATE, C, hx - 4 - w, hy, { shear: w });
  c.stamp(HEM, C, hx - 6, hy - 2);
  const s = Math.round(1.2 * Math.sin(2 * Math.PI * p.ph)) - 2 * w;
  c.limb([hx - 5, hy], [hx - 7 + s, hy + 10], 1.3, 1.1, [C.c, C.D, C.D]);
  c.stamp(SODE, C, sh[0] - 18, sh[1] + 1, { shear: 2 });
  const front = !p.behind;
  if (!front) {
    arm(c, add(sh, [12, 5]), p.hb, 1, (h) => c.stamp(FIST, C, h[0] - 4, h[1] - 5));
    c.stamp(SODE, C, sh[0] + 7, sh[1] + 1, { flip: true, shear: -2 });
  }
  c.stamp(MANE, C, sh[0] - 15 + Math.round(p.head[0] / 2), sh[1] - 14 + Math.round(p.head[1] / 2));
  const face = FACE.map((r, j) => (j === 10 && p.eyes === 0 ? "...rRkkSSkkSS..." : p.eyes === 2 && j === 9 ? "...rYkkSSkkYS..." : r));
  c.stamp(face, C, sh[0] - 6 + p.head[0], sh[1] - 20 + p.head[1]);
  if (!p.behind) blade(c, p);
  if (front) {
    arm(c, add(sh, [11, 4]), p.grip, 1, grip);
    c.stamp(SODE, C, sh[0] + 7, sh[1] + 1, { flip: true, shear: -2 });
  }
  c.outline();
  for (let i = 0; i < p.aura * 7; i++) {
    const h = (n) => { const q = Math.sin((i + 1) * 91.7 + n * 37.3) * 9973; return q - Math.floor(q); };
    const u = (h(1) + p.ph) % 1;
    c.set(lerp(-26, 28, h(2)), lerp(-4, -66, u), EMBER[u > 0.6 ? 1 : 2 + (i % 2)], false);
  }
  if (p.burn) c.dissolve(p.burn, EMBER[2]);
}

module.exports = { poses, draw };
if (require.main === module) sheet(process.argv[2] || "assets/enemies/portaestandarte/portaestandarte.png", poses(), 8, () => new Cel(160, 120, 75, 108, C.o), draw);

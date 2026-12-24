// Mastin del Campo: perro de guerra lanudo, con correas que cuelgan y ojos de ambar.
// Pixel art a 64x48, guardado a x2. node tools/pixel/mastin.js y build_sprite_frames.gd
const { Cel, hex, lerp, add, joint, sheet } = require("./lib.js");

const C = {
  o: hex("#150d12"), d: hex("#1c151b"), D: hex("#382c34"), E: hex("#594b54"), F: hex("#87767e"), G: hex("#c4b1b2"),
  n: hex("#141733"), N: hex("#34427c"), m: hex("#6d80c0"),
  k: hex("#0e090c"), P: hex("#8c3b3c"), p: hex("#d08478"), W: hex("#f7eed8"), a: hex("#c75a18"), Y: hex("#ffc53a"), y: hex("#e8a020"),
};
const NEAR = [C.D, C.E, C.E], FAR = [C.d, C.d, C.D], HOT = hex("#ffb45a");

const BODY = [
  "..........D..........DF...........",
  ".....DFFDEFDD.NDFDDEFFFED.DF......",
  "...DFFFENmEEFDNEFFEEFFFFENEFD.....",
  "..DEFFEEDNEEEENmEFFEEFFENmEFFED...",
  ".DEFFEEEDnNEEENEEEEEEEENmEEFFEED..",
  ".DEEEEEEEDNmEENEEFEEEEENmEFEEEEED.",
  ".DEEEEEEEDNmEDNEEEEEDEDNEEEEFEEED.",
  ".dDEEDEEDnNEEDNmEEEEEDDNmEEEEEDED.",
  "..DDEEEEDNmDDDNDEEDEEEDNEEEDEEEDd.",
  "..dDEEEDdNd..dnNDDEEEDDNmEEEEEDd..",
  "...dDDDd.N....dNddDDEEEDNEEEEDd...",
  "....ddd..N.....N..ddDDEEDNDEDd....",
  ".........n.....N....d.dDDdDDd.....",
  "...............n........d.dd......",
];
const HEAD = [
  "...FF..FD.........",
  ".DkkFEFEED........",
  "DEDkkDEFFEED......",
  "EEEDEDDEFEEEDD....",
  "EEEEEDkYWkEEFEED..",
  "EnEEEDDaYDEEEEEkk.",
  "DNEEEEDDDEEEEEkkk.",
];
// Hocico: gruñe con los colmillos fuera, o abre la boca entera.
const SNARL = ["DmEEEEEDkWPWkWPWk.", ".DNEEEEDDWkpWkWD..", "..DEEEEEDDDDDDD...", "....DDDDDD........"];
const OPEN = ["DmEEEEEDkWkkDDWkk.", ".DNEEEEDkWPPkkWk..", ".DEEEEEEDkPpPPk...", "..DEEEEEDDppPWk...", "...DDDEEEDDWDWD...", "......DDDDDDDD...."];
const DEAD = HEAD.map((r, j) => (j === 4 ? "EEEEEDkkkkEEFEED.." : j === 5 ? "EnEEEDDDDDEEEEEkk." : r));
const PAW = [".DEED..", "DEFEED.", "WDkDkDW"];

const L0 = [[13, 0], [8, 0], [-10, 0], [-14, 0]]; // delante lejos, delante cerca, detras lejos, detras cerca
const pose = (o = {}) => ({ y: 0, lean: 0, head: [0, 0], legs: L0, open: false, tail: 0, ph: 0, ko: false, burn: 0, ...o });

function poses() {
  const out = [];
  for (let i = 0; i < 6; i++) // 0-5 acecha
    out.push(pose({ y: [0, 0, 1, 1, 1, 0][i], head: [0, [0, 1, 1, 1, 0, 0][i]], tail: [0, 1, 2, 2, 1, 0][i], ph: i / 6 }));
  // 6-13 galope: recogido, impulso, estirado y caida.
  const run = [
    [[6, 0], [2, -1], [-3, -1], [-7, 0], 1, 0], [[11, -4], [7, -3], [-6, 0], [-10, 0], 0, -1], [[17, -6], [13, -6], [-12, 0], [-15, 0], -2, -2],
    [[20, -5], [16, -4], [-18, -3], [-21, -2], -3, -2], [[17, -1], [14, 0], [-19, -6], [-22, -5], -2, -1], [[12, 0], [9, 0], [-15, -7], [-18, -6], 0, 1],
    [[7, 0], [3, 0], [-8, -5], [-12, -4], 1, 2], [[3, -1], [-1, 0], [-1, -3], [-5, -2], 1, 1]];
  run.forEach((r, i) => out.push(pose({ legs: r.slice(0, 4), y: r[4], lean: r[5], head: [1, r[5] > 0 ? 1 : 0], tail: 3 + (i % 3), ph: i / 8 })));
  // 14-16 se agacha para saltar.
  for (let i = 1; i <= 3; i++) out.push(pose({ y: i + 1, lean: i > 1 ? 2 : 1, head: [-1, i > 2 ? 2 : 1], legs: [[14, 0], [10, 0], [-11, 0], [-15, 0]], tail: 3 + i, open: i === 3 }));
  // 17-19 salto y mordisco.
  out.push(pose({ y: -5, lean: -4, head: [3, -1], open: true, legs: [[18, -9], [14, -8], [-17, 0], [-20, 0]], tail: 5 }));
  out.push(pose({ y: -6, lean: -2, head: [4, 0], open: true, legs: [[21, -8], [17, -7], [-20, -6], [-23, -5]], tail: 6 }));
  out.push(pose({ y: 0, lean: 2, head: [3, 1], legs: [[15, 0], [11, 0], [-8, -1], [-12, 0]], tail: 5 }));
  out.push(pose({ y: -1, lean: -3, head: [-3, -3], open: true, ko: true, tail: -2 })); // 20 golpe
  out.push(pose({ y: 4, lean: 1, head: [0, 2], ko: true, tail: -3 })); // 21-26 cae
  out.push(pose({ y: 8, lean: 1, head: [1, 4], ko: true, legs: [[17, 0], [13, 0], [-14, 0], [-18, 0]], tail: -4 }));
  for (const k of [0, 0.3, 0.55, 0.8]) out.push(pose({ y: 9, lean: 1, head: [2, 5], ko: true, legs: [[18, 0], [14, 0], [-15, 0], [-19, 0]], tail: -5, burn: k }));
  return out;
}

function leg(c, from, foot, front, ramp) {
  const an = add(foot, [0, -2.5]), kn = joint(from, an, front ? 7.5 : 8, front ? 7 : 7.5, front ? 1 : -1);
  const sep = ramp === NEAR ? C.D : C.o;
  c.limb(from, kn, front ? 3.8 : 4.6, 2.2, ramp, { sep });
  // Mechones del codo y la corva.
  c.line1(add(kn, [-2, -1]), add(kn, [-4, front ? 0 : -2]), ramp[0]);
  c.limb(kn, an, 2.1, 1.3, ramp, { sep, pat: (s) => (Math.floor(s) === 3 ? C.N : Math.floor(s) === 4 && ramp === NEAR ? C.m : null) });
  const pal = ramp === NEAR ? C : { ...C, D: C.d, E: C.d, F: C.D, W: C.D };
  c.stamp(PAW, pal, foot[0] - 2, foot[1] - 3);
}

function draw(c, p) {
  // lean inclina el lomo por columnas: + baja la cruz, - la levanta.
  const y0 = -26 + p.y, tilt = (x) => Math.round(((p.lean + 2) * x) / 17);
  leg(c, [10, y0 + 9 + tilt(10)], p.legs[0], true, FAR);
  leg(c, [-9, y0 + 8 + tilt(-9)], p.legs[2], false, FAR);
  // Cola tupida, en alto.
  let q = [-15, y0 + 4 + tilt(-15)];
  for (let i = 0; i < 5; i++) {
    const a = Math.PI + 0.25 + p.tail * 0.09 + i * 0.03 * p.tail - 0.1 * i, n = add(q, [Math.cos(a) * 2.7, Math.sin(a) * 2.7]);
    c.limb(q, n, [2, 2.5, 2.6, 1.9, 1.1][i], [2.5, 2.6, 1.9, 1.1, 0.4][i], NEAR, { sep: null });
    if (i > 0 && i < 4) { c.line1(add(n, [1, -2]), add(n, [-1, -4 + (i % 2)]), C.E); c.line1(add(n, [1, 2]), add(n, [-1, 3 + (i % 2)]), C.D); }
    if (i === 1 || i === 3) c.line1(add(n, [0, -2]), add(n, [0, 1.6]), C.N);
    if (i === 3) c.line1(add(n, [0, 1]), add(n, [0, 4]), C.n);
    q = n;
  }
  c.begin();
  BODY.forEach((row, j) => [...row].forEach((ch, i) => {
    // Los cabos de las correas se mecen.
    const strap = "nNm".includes(ch) && j > 9 ? Math.round(Math.sin(2 * Math.PI * p.ph + i)) * (j - 9 > 1 ? 1 : 0) : 0;
    if (C[ch]) c.set(i - 17 + strap, y0 + j + tilt(i - 17), C[ch]);
  }));
  c.end();
  leg(c, [8, y0 + 9 + tilt(8)], p.legs[1], true, NEAR);
  leg(c, [-11, y0 + 8 + tilt(-11)], p.legs[3], false, NEAR);
  const rows = (p.ko ? DEAD : HEAD).concat(p.open ? OPEN : SNARL);
  c.stamp(rows, C, 9 + p.head[0], y0 + 1 + tilt(14) + p.head[1], { sep: null });
  // Filo de luz en el lomo: sin el, el pelaje se pierde en el suelo del Campo.
  const fur = [C.D, C.E, C.F];
  for (let i = c.w; i < c.px.length; i++) if (c.solid[i] && !c.solid[i - c.w] && fur.includes(c.px[i])) c.px[i] = c.px[i] === C.D ? C.F : C.G;
  c.outline();
  if (p.burn) c.dissolve(p.burn, HOT);
}

module.exports = { poses, draw };
if (require.main === module) sheet(process.argv[2] || "assets/enemies/campo/mastin.png", poses(), 8, () => new Cel(64, 48, 32, 36, C.o), draw);

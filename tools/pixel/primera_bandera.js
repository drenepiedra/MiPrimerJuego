// La Primera Bandera: los tres trozos para armarla, sus puntadas, el trozo que
// se encuentra por el Campo, el mástil del santuario (vacío y con la bandera
// cosida) y el pergamino de los Recuerdos. node tools/pixel/primera_bandera.js
const P = require("../../.claude/skills/codixel/core/pixel.js");
const { Cel, hex, sheet } = require("./lib.js");

const W = 84, THIRD = 32, MARGIN = 6;
const OUT = "assets/relics/";
const C = {
  o: hex("#0d0a13"), r: hex("#621621"), R: hex("#8c2128"), Q: hex("#b63432"), d: hex("#3e0d19"),
  g: hex("#8a5a24"), G: hex("#d09434"), Y: hex("#f0c060"), w: hex("#b9a088"), W: hex("#eae0ca"),
  m: hex("#50352e"), M: hex("#704d3c"), N: hex("#946b4e"), s: hex("#7d8696"), S: hex("#c9d2dc"),
};
const hash = (n) => { const s = Math.sin(n * 127.1) * 43758.5453; return s - Math.floor(s); };

// Desgarro k (1 y 2): altura del corte en cada columna, en picos irregulares.
function tear(k, x) {
  const step = 6, i = Math.floor(x / step), t = (x % step) / step;
  const h = (j) => (hash(j + k * 31) - 0.5) * 9;
  return Math.round(k * THIRD + h(i) + (h(i + 1) - h(i)) * t);
}
// Bajo de la bandera, deshilachado.
const hem = (x) => Math.round(3 * THIRD - 3 - Math.abs(((x + 5) % 26) - 13) * 0.55 - hash(Math.floor(x / 3) + 90) * 3);

function cloth(x, y) {
  const edge = Math.min(x, W - 1 - x, y);
  if (edge === 0 || y >= hem(x) - 1) return C.o;
  const fold = Math.sin(x / 8.5 + y / 34 + 0.7) + 0.35 * Math.sin(x / 3.9 - y / 21);
  const red = fold > 0.62 ? C.Q : fold < -0.55 ? C.r : C.R;
  const lit = fold > 0.62 ? 2 : fold < -0.55 ? 0 : 1;
  const gold = [C.g, C.G, C.Y][lit], cream = lit ? C.W : C.w;
  if (edge >= 4 && edge <= 6) return edge === 6 ? C.d : gold;
  // Emblema: aro y dos tejados, uno dentro del otro.
  const dx = x - 41.5, dy = y - 34, d = Math.hypot(dx, dy);
  if (d <= 22 && d > 18) return cream;
  if (d <= 18) {
    const roof = dy - Math.abs(dx) * 0.8;
    if ((roof > -8 && roof <= -3 && dy < 9) || (roof > 1 && roof <= 5 && dy < 9)) return cream;
    if (dy >= 9 && dy < 12 && Math.abs(dx) < 11) return cream;
  }
  // La marca del juramento, bajo el emblema.
  if (Math.abs(dx) < 1.6 && y >= 61 && y < 83) return cream;
  for (const [row, a, b] of [[63, 13, 8], [70, 8, 13], [77, 15, 11]])
    if (y >= row && y < row + 3 && dx > -a && dx < b) return cream;
  return red;
}

function pieces() {
  const h = THIRD + MARGIN * 2, buf = new P.Buf(W * 3, h), sew = new P.Buf(W, THIRD * 3);
  for (let k = 0; k < 3; k++) for (let x = 0; x < W; x++) {
    const top = k ? tear(k, x) : 0, end = k < 2 ? tear(k + 1, x) : hem(x);
    for (let y = top; y < end; y++) {
      const torn = (k && y === top) || (k < 2 && y === end - 1);
      buf.pset(k * W + x, y - k * THIRD + MARGIN, torn ? C.o : cloth(x, y));
    }
    // Hilos sueltos en el desgarro.
    if (k < 2 && x > 2 && x < W - 3 && hash(x + k * 200) > 0.82) buf.pset(k * W + x, end - k * THIRD + MARGIN, C.Q);
  }
  for (const k of [1, 2]) for (let x = 3; x < W - 3; x++) {
    const i = Math.floor(x / 7) * 7 + 3, n = x % 7; // puntadas cortas y rectas
    if (n === 3 || n === 4) for (let j = -4; j <= 4; j++) sew.pset(x, tear(k, i) + j, Math.abs(j) === 4 ? C.o : n === 3 ? C.Y : C.G);
  }
  P.save(buf, OUT + "bandera_trozos.png");
  P.save(sew, OUT + "bandera_puntadas.png");
}

// Jirón atado a una lanza rota, a 34x36 y guardado a x2; seis fotogramas.
function rag(c, u) {
  c.limb([-6, 14], [3, -14], 1.3, 1.1, [C.m, C.M, C.N]);
  c.stamp(["..S.", ".SSs", ".SSs", "SSss", ".Ss."], C, 2, -19);
  const wave = (x) => Math.sin(u * Math.PI * 2 - x * 0.42) * x * 0.13;
  c.begin();
  for (let x = 0; x < 15; x++) {
    const y0 = Math.round(-11 + wave(x) + x * 0.12), long = Math.round(13 - x * 0.18 - hash(Math.floor(x / 2) + 5) * 3);
    const end = x > 11 ? Math.round((x - 11) * 1.4) : 0;
    for (let y = end; y < long - end; y++) {
      const s = Math.sin(u * Math.PI * 2 - x * 0.42 + 0.9);
      c.set(2 + x - y * 0.3, y0 + y, y === 1 || y === 2 ? (s > 0 ? C.Y : C.G) : s > 0.45 ? C.Q : s < -0.5 ? C.r : C.R);
    }
  }
  c.end(C.o);
  c.stamp(["NMm", "GGg"], C, -1, -8);
  c.outline();
}

// Mástil del santuario: la madera del estandarte rojo sin su tela.
function mast() {
  const src = P.load("assets/world/banner_red.png"), out = new P.Buf(96, 144);
  for (let y = 0; y < 144; y++) for (let x = 0; x < 72; x++) {
    const c = src.get(x, y);
    if (c >>> 24 && (y <= 17 || x <= 27 && x >= 20 && y > 88 || x <= 27 && y <= 17)) out.pset(x, y, c);
  }
  // El palo es igual en toda su altura: se repite el tramo limpio de abajo.
  for (let y = 18; y <= 88; y++) for (let x = 18; x <= 29; x++) out.pset(x, y, src.get(x, 112 + ((y - 18) % 24)));
  P.save(out, OUT + "mastil.png");
}

// El pergamino del mapa sin mapa: papel limpio con manchas de años.
function scroll() {
  const src = P.load("assets/map/scroll.png");
  const tones = [hex("#c8a676"), hex("#dabc8c"), hex("#e6cc9e")];
  for (let y = 35; y < 326; y++) for (let x = 62; x < 578; x++) {
    const edge = Math.min(x - 62, 577 - x, y - 35, 325 - y);
    const n = P.fbm(x / 46, y / 34, 7) + Math.min(edge, 26) / 90;
    src.pset(x, y, tones[n < 0.46 ? 0 : n < 0.72 ? 1 : 2]);
  }
  P.save(src, "assets/map/scroll_recuerdos.png");
}

pieces();
mast();
scroll();
sheet(OUT + "jiron.png", [0, 1, 2, 3, 4, 5].map((i) => i / 6), 6, () => new Cel(34, 38, 14, 20, C.o), rag);

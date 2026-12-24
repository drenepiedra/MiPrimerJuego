// Ascua de Las Forjas: carbon con patas y mala cara, que se hincha antes de
// reventar. Pixel art a 44x48, guardado a x2.
// node tools/pixel/ascua.js y build_zone_frames.gd
const { Cel, hex, lerp, sheet } = require("./lib.js");

const C = {
  o: hex("#140a0e"), k: hex("#21141a"), K: hex("#3c262b"), L: hex("#5e3f3e"), M: hex("#8a6257"),
  l: hex("#a8241c"), F: hex("#ea5420"), G: hex("#ff9a30"), H: hex("#ffd866"), W: hex("#fff8d0"),
};
// Al hincharse, el carbon se vuelve brasa: cada tono sube un escalon.
const HEAT = [C, { ...C, L: C.l, K: C.K, l: C.F, F: C.G, G: C.H }, { ...C, k: C.l, K: C.F, L: C.G, M: C.H, l: C.H, F: C.W, G: C.W, H: C.W }];
const BODY = [
  ".....kKKLKk.....",
  "...kKLLMMLLKk...",
  "..kKLMMLLlLLKk..",
  ".kKLLMLLFFKLLKk.",
  ".KLMLLKlGlKKLLKk",
  "kKLLKKKKFKKKKLKk",
  "kKlFkkkKKKkkkKKk",
  "kKFGkHWkKkHWkKlk",
  "kKKlkHHkkkHHkFFk",
  "kKLKKkkKKKkkKlKk",
  "kKLlkkkkkkkkkkKk",
  ".kKFkWkWkWkWkKk.",
  ".kKlkGHGHGHGkKk.",
  "..kKkkWkWkWkKk..",
  "...kKKkkkkKKk...",
  ".....kkkkkk.....",
];
const BIG = [
  "......kKKLLKKk......",
  "....kKLLMMMMLLKk....",
  "...KLLMMMLLlLLLKk...",
  "..KLMMMLLLLFFKLLLKk.",
  ".kLLMLLLlLlGlKKLLLKk",
  ".KLLLLFFlKKKFKKKKLLK",
  "kKLLKKKFKKKKKKKKKLLK",
  "kKLFkkkkKKKKKkkkkKKK",
  "kKFGkkHWWkKkkHWWkKlK",
  "kKFGkHWWWkKkHWWWkFFK",
  "kKKlkHHHkkKkHHHkKFlK",
  "kKLKKkkkKKKKkkkKKlKK",
  "kKLLkkkkkkkkkkkkkKLK",
  ".KLFkWkWkWkWkWkkKLK.",
  ".kKGkGHGHGHGHGHkKFk.",
  "..kFkHHHHHHHHHHkGKk.",
  "..kKlkWkWkWkWkkFKk..",
  "...kKKkkkkkkkkKKk...",
  ".....kKKKKKKKkk.....",
];
const FOOT = [".kKk.", "kKLKk", "kkkkk"];

const pose = (o = {}) => ({ x: 0, y: 0, f: [4, 0], b: [-4, 0], flame: 1, heat: 0, big: false, eyes: 1, ph: 0, wind: 0, squash: 0, burn: 0, ...o });
function poses() {
  const out = [];
  for (let i = 0; i < 6; i++) out.push(pose({ y: [0, 0, 1, 1, 0, -1][i], ph: i / 6 })); // 0-5
  for (let i = 0; i < 8; i++) { // 6-13 corre a saltitos
    const s = Math.sin((2 * Math.PI * i) / 8), k = Math.cos((2 * Math.PI * i) / 8);
    out.push(pose({ y: -Math.round(2 * Math.abs(s)), f: [2 + 5 * k, Math.min(0, -3 * s)], b: [-2 - 5 * k, Math.min(0, 3 * s)], wind: 1, flame: 1.1, ph: i / 8 }));
  }
  [[0, 0, 1.2], [0, 1, 1.4], [1, 1, 1.6], [1, 2, 1.9], [1, 1, 2.1], [1, 2, 2.4]].forEach(([big, heat, flame], i) => // 14-19 se hincha
    out.push(pose({ big: !!big, heat, flame, x: i % 2 ? 1 : -1, f: [6, 0], b: [-6, 0], ph: i / 6, eyes: 2 })));
  out.push(pose({ x: -2, y: -2, f: [5, -2], b: [-3, 0], flame: 0.7, wind: 2, eyes: 0 })); // 20
  [0, 0.2, 0.4, 0.6, 0.82].forEach((k, i) => out.push(pose({ y: Math.min(3, i + 1), f: [6, 0], b: [-6, 0], flame: 0.4 - i * 0.1, eyes: 0, burn: k }))); // 21-25
  return out;
}

// Lenguas de fuego: silueta por columnas, en bandas planas de color.
function flames(c, p, top, half) {
  if (p.flame <= 0.05) return;
  const cols = [C.l, C.F, C.G, C.H];
  [[-0.62, 7, 3], [0.6, 8, 3], [-0.2, 13, 4], [0.24, 10, 3.4]].forEach(([at, h, r], i) => {
    const H = h * p.flame * (1 + 0.16 * Math.sin(2 * Math.PI * (p.ph * 2 + i * 0.3)));
    for (let y = 0; y < H; y++) {
      const t = y / H, w = r * (1 - t) * (1 + 0.25 * Math.sin(3 * t + i));
      const x0 = p.x + at * half + Math.round(1.6 * t * Math.sin(2 * Math.PI * (p.ph * 2 - t + i * 0.27))) - p.wind * 5 * t * t;
      for (let x = -Math.round(w); x <= Math.round(w); x++) {
        const k = (1 - Math.abs(x) / (w + 0.8)) * (1 - t * 0.8) * 4.2;
        c.set(x0 + x, top + 3 - y, cols[Math.max(0, Math.min(3, Math.floor(k)))], false);
      }
    }
  });
}

function draw(c, p) {
  const rows = p.big ? BIG : BODY, half = rows[0].length / 2, y0 = -2 - rows.length + p.y;
  flames(c, p, y0, half);
  const pal = p.eyes === 0 ? { ...C, H: C.G } : HEAT[p.heat];
  c.stamp(FOOT, C, p.b[0] - 2 + p.x * 0.5, p.b[1] - 3);
  c.stamp(FOOT, C, p.f[0] - 2 + p.x * 0.5, p.f[1] - 3);
  const eyes = p.eyes === 0 ? rows.map((r, j) => (j === 7 ? "kKFGkkkkKkkkkKlk" : j === 8 ? "kKKlkHHkkkHHkFFk" : r)) : rows;
  // Los ojos y la boca siguen siendo oscuros aunque el cuerpo arda.
  c.begin();
  eyes.forEach((row, j) => [...row].forEach((ch, i) => {
    const face = ch === "k" && j > 5 && i > 3 && i < row.length - 3;
    if (C[ch]) c.set(p.x - half + i, y0 + j, face ? C.k : pal[ch]);
  }));
  c.end();
  c.outline(p.heat === 2 ? C.l : C.o);
  if (p.burn) c.dissolve(p.burn, C.G);
}

module.exports = { poses, draw };
if (require.main === module) sheet(process.argv[2] || "assets/enemies/zonas/ascua.png", poses(), 8, () => new Cel(44, 48, 22, 42, C.o), draw);

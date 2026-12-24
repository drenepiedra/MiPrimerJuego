// Soldados de las Cumbres que se quedaron esperando: el mismo cuerpo del guardia,
// pero convertido en estatua de hielo con nieve encima. Pixel art a 36x50, a x2.
// node tools/pixel/soldado_helado.js
const { Cel, hex, sheet } = require("./lib.js");
const { draw } = require("./guardia.js");

const ICE = ["#1f3a72", "#2f5c9e", "#4a86c4", "#7ab4e2", "#b4def6"].map(hex);
const SNOW = [hex("#c4d6ec"), hex("#f6fbff")];
const base = { lean: 0, head: [0, 1], flip: false, trail: null, eyes: 0, ph: 0, wind: 0, walk: false, burn: 0 };
const poses = [
  { ...base, hip: [-1, -18], ff: [7, 0], fb: [-8, 0], grip: [11, -34], ang: 88 },
  { ...base, hip: [-1, -11], lean: 1, head: [1, 3], ff: [8, 0], fb: [-9, 0], grip: [11, -30], ang: 88 },
];

function statue(c, p) {
  draw(c, p);
  const solid = c.px.map((q) => !!q);
  c.px.forEach((q, i) => {
    if (!q) return;
    const k = (q[0] * 0.3 + q[1] * 0.59 + q[2] * 0.11) / 255;
    if (k > 0.1) c.px[i] = ICE[Math.min(4, Math.floor(k * 5.6))];
  });
  // Nieve en todo lo que mira arriba, y a los pies.
  for (let x = 0; x < c.w; x++) for (let y = 1; y < c.h; y++) {
    const i = y * c.w + x;
    if (!solid[i] || solid[i - c.w]) continue;
    const deep = 2 + ((x * 7) % 3 === 0 ? 1 : 0);
    for (let d = 1; d <= deep && y + d < c.h && solid[i + d * c.w]; d++) c.px[i + d * c.w] = SNOW[d === deep ? 0 : 1];
  }
  for (let x = 3; x < c.w - 3; x++) {
    const h = 2 + Math.round(1.3 * Math.sin(x * 0.55) + 0.8);
    for (let d = 0; d < h; d++) c.px[(c.h - 2 - d) * c.w + x] = SNOW[d === 0 ? 0 : 1];
  }
}

sheet(process.argv[2] || "assets/world/zonas/frozen_soldier.png", poses, 2, () => new Cel(36, 50, 17, 47, hex("#0d1122")), statue);

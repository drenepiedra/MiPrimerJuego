// Exporta a assets/fx/ los efectos de ataque del juego, dibujados con la
// biblioteca pixelfx (.claude/skills/pixelfx, licencia MIT), y escribe
// fx_sheets.gd con las medidas de cada hoja. Los reproduce fx.gd.
//
//   node tools/export_fx.mjs [nombre...]     (sin nombres, todos)
//
// Cada efecto: id de pixelfx, opts (paleta y medidas), from/to (segundos que se
// aprovechan), fps, skip (fotogramas que se saltan), play (fps al reproducirlo,
// si es otro) y center si el origen no es el de pixelfx.

import { mkdirSync, writeFileSync, readFileSync, existsSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { loadEffect, renderFrames, canvas } from "../.claude/skills/pixelfx/tools/lib/fxlib.mjs";

const ROOT = join(dirname(fileURLToPath(import.meta.url)), "..");
const OUT = join(ROOT, "assets/fx");

const ARCANE = ["#1c0c38", "#3a1870", "#6b2cc0", "#9a48ec", "#c684ff", "#ecc8ff", "#ffffff", "#ffffff"];
const PINK = ["#2a0524", "#5c0f4c", "#9a1c7c", "#d838b0", "#ff6ad8", "#ffa8ec", "#ffe0fa", "#ffffff"];
const TOXIC = ["#0a1c10", "#123a1c", "#1c6a2c", "#2ea040", "#5cdc58", "#a4ff84", "#e2ffc8", "#ffffff"];
const SPIRIT = ["#10204a", "#1c3f86", "#2c74c8", "#48b0f0", "#9adfff", "#dcf6ff", "#ffffff"];
const BLUE = ["#0c1a4a", "#16348c", "#2560d0", "#3f94ff", "#80c8ff", "#c8ecff", "#ffffff", "#ffffff"];
const ICE = ["#0a1c3c", "#143a70", "#2468b0", "#48a0e0", "#8cd4f8", "#ccf2ff", "#ffffff", "#ffffff"];
const HOLY = ["#4a2c08", "#86560f", "#d08e1c", "#f8c23a", "#ffe57a", "#fff6cc", "#ffffff"];
const STEEL = ["#24303c", "#48586a", "#7c90a4", "#b4c4d2", "#e2ecf4", "#ffffff", "#ffffff"];
const EMBER = ["#fff3a6", "#ffe26b", "#ff8a2a", "#f2561d"];
const MINT = ["#ffffff", "#dcf6ff", "#9adfff", "#48b0f0"];
const orb = (palette) => ({ id: "projectiles/plasma-shot", fps: 15, opts: { palette, size: 8 } });
const pop = (palette) => ({ id: "impacts/hit-spark", fps: 30, opts: { palette }, center: [44, 44] });

const FX = {
  // golpes
  hit: { id: "impacts/hit-spark", fps: 30, opts: {}, center: [44, 44] },
  hurt: { id: "impacts/hit-spark", fps: 30, opts: { palette: ["#3a0a14", "#6a101c", "#a01824", "#d42a30", "#ff5a50", "#ffb0a0", "#ffffff"] }, center: [44, 44] },
  zap: { id: "lightning/zap-hit", fps: 24, from: 0.1, to: 0.8, opts: { palette: ["#24160a", "#5e3a0c", "#c47c10", "#f8b420", "#ffe05c", "#fff6b8", "#ffffff"] } },
  poof: { id: "spawn/poof", fps: 20, to: 1.0, opts: { palette: ["#1c1230", "#3a2858", "#5e4880", "#8a72ac", "#b8a4d0", "#ffffff"], stars: ["#c684ff", "#ecc8ff", "#ffffff"] } },
  // disparos
  orb_pink: orb(PINK), orb_violet: orb(ARCANE), orb_green: orb(TOXIC), orb_blue: orb(BLUE),
  orb_pink_pop: pop(PINK.slice(1)), orb_violet_pop: pop(ARCANE.slice(1)), orb_green_pop: pop(TOXIC.slice(1)), orb_blue_pop: pop(BLUE.slice(1)),
  // armas de los enemigos
  thrust: { id: "melee/thrust", fps: 30, to: 0.5, opts: { palette: SPIRIT, sparks: MINT, reach: 78 }, center: [34, 42] },
  sweep: { id: "melee/spin-slash", fps: 30, to: 0.7, opts: { palette: SPIRIT, sparks: MINT, radius: 84 } },
  dagger: { id: "melee/sword-slash", fps: 30, to: 0.45, opts: { palette: STEEL, sparks: EMBER, radius: 36 }, center: [44, 60] },
  acid: { id: "nature/acid-splash", fps: 24, from: 0.3, to: 1.5, opts: { palette: TOXIC } },
  charge: { id: "arcane/spell-charge", fps: 15, opts: { palette: ARCANE } },
  // jefes
  vortex: { id: "water/whirlpool", fps: 15, opts: { palette: TOXIC } },
  crystal_ring: { id: "ice/frost-nova", fps: 30, play: 50, from: 0.47, to: 2.94, skip: [30, 66], opts: { palette: PINK } },
  crystal: { id: "nature/earth-spike", fps: 30, play: 46, from: 0.37, to: 2.2, skip: [22, 42], opts: { palette: PINK, glow: PINK.slice(3), height: 74 } },
  portal: { id: "arcane/portal", fps: 15, opts: { palette: ARCANE } },
  portal_big: { id: "arcane/portal", fps: 15, opts: { palette: ARCANE, width: 44, height: 60 } },
  light_cut: { id: "melee/thrust", fps: 30, to: 0.5, opts: { palette: HOLY, sparks: EMBER, reach: 130 }, center: [34, 42] },
  // poderes del jugador
  nova: { id: "fire/fire-ring", fps: 24, from: 0.4, to: 2.1, opts: {} },
  ice_spike: { id: "nature/earth-spike", fps: 30, play: 30, from: 0.37, to: 2.2, skip: [22, 42], opts: { palette: ICE, glow: ICE.slice(3), height: 52 } },
  shield: { id: "water/water-orb", fps: 15, opts: { palette: BLUE, radius: 40 } },
};

function bounds(frames, w, h) {
  let x0 = w, y0 = h, x1 = 0, y1 = 0;
  for (const f of frames)
    for (let y = 0; y < h; y++)
      for (let x = 0; x < w; x++)
        if (f.clear[(y * w + x) * 4 + 3] > 8) {
          x0 = Math.min(x0, x); x1 = Math.max(x1, x + 1); y0 = Math.min(y0, y); y1 = Math.max(y1, y + 1);
        }
  return [x0, y0, x1, y1];
}

const dataFile = join(OUT, "sheets.json");
const data = existsSync(dataFile) ? JSON.parse(readFileSync(dataFile, "utf8")) : {};
const names = process.argv.slice(2).length ? process.argv.slice(2) : Object.keys(FX);
mkdirSync(OUT, { recursive: true });
for (const name of names) {
  const def = FX[name], fx = await loadEffect(def.id), meta = fx.meta;
  const r = renderFrames(fx, { fps: def.fps, options: { light: 0.5, ...def.opts }, actor: false, margin: 70 });
  const from = Math.round((def.from ?? 0) * def.fps), to = Math.min(r.n, Math.round((def.to ?? meta.duration) * def.fps));
  const [skip0, skip1] = def.skip ?? [0, 0];
  const frames = r.frames.slice(from, to).filter((_, i) => i + from < skip0 || i + from >= skip1);
  const [x0, y0, x1, y1] = bounds(frames, r.w, r.h), w = x1 - x0, h = y1 - y0;
  const cols = Math.max(1, Math.min(frames.length, Math.floor(2048 / w))), rows = Math.ceil(frames.length / cols);
  const sheet = canvas(cols * w, rows * h, [0, 0, 0, 0]);
  frames.forEach((f, i) => {
    const cx = (i % cols) * w, cy = Math.floor(i / cols) * h;
    for (let y = 0; y < h; y++)
      for (let x = 0; x < w; x++) {
        const s = ((y + y0) * r.w + x + x0) * 4;
        if (f.clear[s + 3] > 8) sheet.data.set(f.clear.subarray(s, s + 4), ((cy + y) * sheet.w + cx + x) * 4);
      }
  });
  writeFileSync(join(OUT, `${name}.png`), sheet.png());
  const [px, py] = def.center ?? meta.origin, m = r.margin;  // r.margin: lo que se amplio el lienzo
  data[name] = { cell: [w, h], pivot: [px + m - x0, py + m - y0], frames: frames.length, cols, fps: def.play ?? def.fps, loop: meta.loop };
  console.log(name, JSON.stringify(data[name]), `${sheet.w}x${sheet.h}`);
}
for (const name of Object.keys(data)) if (!FX[name]) delete data[name];
writeFileSync(dataFile, JSON.stringify(data, null, 1));

const lines = Object.keys(FX).filter((n) => data[n]).map((n) => {
  const d = data[n];
  return `\t"${n}": {"tex": preload("res://assets/fx/${n}.png"), "cell": Vector2(${d.cell}), "pivot": Vector2(${d.pivot}), "frames": ${d.frames}, "cols": ${d.cols}, "fps": ${d.fps}.0, "loop": ${d.loop}},`;
});
writeFileSync(join(ROOT, "efectos/fx_sheets.gd"),
  `extends RefCounted\n\n# Hojas de efectos. Lo escribe tools/export_fx.mjs: no editar a mano.\n\nconst SHEETS := {\n${lines.join("\n")}\n}\n`);

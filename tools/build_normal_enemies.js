// Genera las hojas de sprites de los enemigos normales con el nucleo de Codixel.
// Uso: node tools/build_normal_enemies.js
// Requiere la skill Codixel instalada (se puede indicar con CODIXEL_CORE).

"use strict";
const path = require("path");
const fs = require("fs");
const os = require("os");

function loadPixel() {
  const candidates = [
    process.env.CODIXEL_CORE,
    path.join(os.homedir(), ".config", "opencode", "skills", "codixel", "core", "pixel.js"),
    "C:/Users/My Pc/.config/opencode/skills/codixel/core/pixel.js",
  ].filter(Boolean);
  for (const c of candidates) {
    try { return require(c); } catch (e) { /* siguiente */ }
  }
  throw new Error("No se encontro core/pixel.js de Codixel (define CODIXEL_CORE)");
}
const P = loadPixel();

const ROOT = path.resolve(__dirname, "..");
const ASSETS = path.join(ROOT, "assets", "enemies");
const PREVIEW_DIR = process.env.ENEMY_PREVIEW_DIR || path.join(os.tmpdir(), "opencode");
const CELL = 64;
const S = 3;       // render maestro 3x
const LOG = 62;    // area logica 62x62; el contorno selout la lleva a 64x64
const WHITE = P.rgb(255, 255, 255);

// ------------------------------------------------------------------ PALETAS
const R = {
  slime: P.hueRamp(6, { hue: 265, shift: 55, sat: 0.62, light: [0.10, 0.66], satDrop: 0.30 }),
  acid: P.hueRamp(5, { hue: 100, shift: 48, sat: 0.80, light: [0.24, 0.72], satDrop: 0.25 }),
  sclera: P.hueRamp(4, { hue: 68, shift: 35, sat: 0.68, light: [0.42, 0.83], satDrop: 0.20 }),
  gobSkin: P.hueRamp(6, { hue: 112, shift: 45, sat: 0.52, light: [0.14, 0.62], satDrop: 0.30 }),
  gobHood: P.hueRamp(6, { hue: 280, shift: 50, sat: 0.52, light: [0.10, 0.54], satDrop: 0.30 }),
  leather: P.hueRamp(4, { hue: 26, shift: 28, sat: 0.50, light: [0.10, 0.44], satDrop: 0.25 }),
  steel: P.hueRamp(5, { hue: 212, shift: 35, sat: 0.28, light: [0.22, 0.82], satDrop: 0.28 }),
  rust: P.hueRamp(4, { hue: 22, shift: 22, sat: 0.64, light: [0.24, 0.54] }),
  amber: P.hueRamp(4, { hue: 38, shift: 30, sat: 0.85, light: [0.40, 0.76], satDrop: 0.20 }),
  robe: P.hueRamp(6, { hue: 268, shift: 55, sat: 0.58, light: [0.09, 0.56], satDrop: 0.30 }),
  cyan: P.hueRamp(4, { hue: 188, shift: 40, sat: 0.85, light: [0.34, 0.82], satDrop: 0.20 }),
  bone: P.hueRamp(4, { hue: 44, shift: 28, sat: 0.20, light: [0.42, 0.86], satDrop: 0.20 }),
  wood: P.hueRamp(4, { hue: 28, shift: 24, sat: 0.45, light: [0.12, 0.42] }),
  orb: P.hueRamp(5, { hue: 266, shift: 46, sat: 0.80, light: [0.24, 0.72], satDrop: 0.25 }),
  batFur: P.hueRamp(5, { hue: 288, shift: 45, sat: 0.50, light: [0.10, 0.48], satDrop: 0.30 }),
  batWing: P.hueRamp(5, { hue: 246, shift: 50, sat: 0.52, light: [0.10, 0.48], satDrop: 0.30 }),
  magenta: P.hueRamp(4, { hue: 320, shift: 30, sat: 0.85, light: [0.38, 0.76], satDrop: 0.20 }),
};

// ------------------------------------------------------------------ DIBUJO VECTORIAL (master 3x)
const clamp01 = (v) => (v < 0 ? 0 : v > 1 ? 1 : v);
const pack = (c) => P.col(c);

function ell(buf, cx, cy, rx, ry, ramp, opt = {}) {
  if (rx <= 0 || ry <= 0) return;
  const n = ramp.length;
  const light = opt.light ?? [-0.55, -0.72];
  const bias = opt.bias ?? 0.52, gain = opt.gain ?? 0.44, dith = opt.dither ?? 0.25;
  const x0 = Math.max(0, Math.floor((cx - rx) * S)), x1 = Math.min(buf.w - 1, Math.ceil((cx + rx) * S));
  const y0 = Math.max(0, Math.floor((cy - ry) * S)), y1 = Math.min(buf.h - 1, Math.ceil((cy + ry) * S));
  for (let my = y0; my <= y1; my++) {
    for (let mx = x0; mx <= x1; mx++) {
      const x = (mx + 0.5) / S, y = (my + 0.5) / S;
      const dx = (x - cx) / rx, dy = (y - cy) / ry;
      if (dx * dx + dy * dy > 1.0) continue;
      let u = opt.shade ? opt.shade(x, y, dx, dy) : bias + gain * (dx * light[0] + dy * light[1]);
      u = clamp01(u);
      const idx = P.ditherIndex(u * 0.999, n, mx, my, dith);
      buf.px[my * buf.w + mx] = ramp[idx];
    }
  }
}

function poly(buf, pts, ramp, opt = {}) {
  if (pts.length < 3) return;
  const n = ramp.length;
  const light = opt.light ?? [-0.55, -0.72];
  const bias = opt.bias ?? 0.52, gain = opt.gain ?? 0.32, dith = opt.dither ?? 0.25;
  let minx = 1e9, maxx = -1e9, miny = 1e9, maxy = -1e9;
  for (const [x, y] of pts) { minx = Math.min(minx, x); maxx = Math.max(maxx, x); miny = Math.min(miny, y); maxy = Math.max(maxy, y); }
  const cx = (minx + maxx) / 2, cy = (miny + maxy) / 2;
  const rx = Math.max((maxx - minx) / 2, 0.01), ry = Math.max((maxy - miny) / 2, 0.01);
  const my0 = Math.max(0, Math.floor(miny * S)), my1 = Math.min(buf.h - 1, Math.ceil(maxy * S));
  const xs = [];
  for (let my = my0; my <= my1; my++) {
    const y = (my + 0.5) / S;
    xs.length = 0;
    for (let i = 0; i < pts.length; i++) {
      const a = pts[i], b = pts[(i + 1) % pts.length];
      if ((a[1] <= y && b[1] > y) || (b[1] <= y && a[1] > y)) xs.push(a[0] + ((y - a[1]) / (b[1] - a[1])) * (b[0] - a[0]));
    }
    xs.sort((p, q) => p - q);
    for (let k = 0; k + 1 < xs.length; k += 2) {
      const mx0 = Math.max(0, Math.floor(xs[k] * S)), mx1 = Math.min(buf.w - 1, Math.ceil(xs[k + 1] * S));
      for (let mx = mx0; mx <= mx1; mx++) {
        const x = (mx + 0.5) / S;
        if (x < xs[k] || x > xs[k + 1]) continue;
        let u = opt.shade ? opt.shade(x, y) : bias + gain * (((x - cx) / rx) * light[0] + ((y - cy) / ry) * light[1]);
        u = clamp01(u);
        const idx = P.ditherIndex(u * 0.999, n, mx, my, dith);
        buf.px[my * buf.w + mx] = ramp[idx];
      }
    }
  }
}

// Capsula/segmento grueso con sombreado cilindrico.
function capsule(buf, ax, ay, bx, by, ra, rb, ramp, opt = {}) {
  const n = ramp.length;
  const light = opt.light ?? [-0.55, -0.72];
  const bias = opt.bias ?? 0.52, gain = opt.gain ?? 0.42, dith = opt.dither ?? 0.22;
  const rmax = Math.max(ra, rb);
  const x0 = Math.max(0, Math.floor((Math.min(ax, bx) - rmax) * S)), x1 = Math.min(buf.w - 1, Math.ceil((Math.max(ax, bx) + rmax) * S));
  const y0 = Math.max(0, Math.floor((Math.min(ay, by) - rmax) * S)), y1 = Math.min(buf.h - 1, Math.ceil((Math.max(ay, by) + rmax) * S));
  const vx = bx - ax, vy = by - ay, len2 = vx * vx + vy * vy || 1e-6;
  for (let my = y0; my <= y1; my++) {
    for (let mx = x0; mx <= x1; mx++) {
      const x = (mx + 0.5) / S, y = (my + 0.5) / S;
      const t = Math.max(0, Math.min(1, ((x - ax) * vx + (y - ay) * vy) / len2));
      const px = ax + vx * t, py = ay + vy * t;
      const r = ra + (rb - ra) * t;
      const dx = x - px, dy = y - py, d2 = dx * dx + dy * dy;
      if (d2 > r * r) continue;
      const nx = dx / r, ny = dy / r;
      let u = bias + gain * (nx * light[0] + ny * light[1]);
      u = clamp01(u);
      const idx = P.ditherIndex(u * 0.999, n, mx, my, dith);
      buf.px[my * buf.w + mx] = ramp[idx];
    }
  }
}

// Arco de energia (estela de tajo) muestreado en anillo.
function arcTrail(buf, cx, cy, rIn, rOut, a0, a1, ramp) {
  let minx = 1e9, maxx = -1e9, miny = 1e9, maxy = -1e9;
  for (const r of [rIn, rOut]) for (const a of [a0, a1]) {
    minx = Math.min(minx, cx + Math.cos(a) * r); maxx = Math.max(maxx, cx + Math.cos(a) * r);
    miny = Math.min(miny, cy + Math.sin(a) * r); maxy = Math.max(maxy, cy + Math.sin(a) * r);
  }
  const pad = 2;
  const x0 = Math.max(0, Math.floor((minx - pad) * S)), x1 = Math.min(buf.w - 1, Math.ceil((maxx + pad) * S));
  const y0 = Math.max(0, Math.floor((miny - pad) * S)), y1 = Math.min(buf.h - 1, Math.ceil((maxy + pad) * S));
  const da = a1 - a0;
  for (let my = y0; my <= y1; my++) for (let mx = x0; mx <= x1; mx++) {
    const x = (mx + 0.5) / S, y = (my + 0.5) / S;
    const dx = x - cx, dy = y - cy, d = Math.sqrt(dx * dx + dy * dy);
    let ang = Math.atan2(dy, dx);
    while (ang < Math.min(a0, a1) - Math.PI) ang += Math.PI * 2;
    while (ang > Math.max(a0, a1) + Math.PI) ang -= Math.PI * 2;
    const t = (ang - a0) / da;
    if (t < 0 || t > 1) continue;
    const taper = Math.sin(Math.PI * t);
    const rMid = (rIn + rOut) / 2, half = (rOut - rIn) / 2 * (0.25 + 0.75 * taper);
    if (Math.abs(d - rMid) > half) continue;
    const idx = P.clamp(Math.floor(t * ramp.length * 0.999), 0, ramp.length - 1);
    buf.px[my * buf.w + mx] = ramp[idx];
  }
}

function rot(pt, a) {
  const c = Math.cos(a), s = Math.sin(a);
  return [pt[0] * c - pt[1] * s, pt[0] * s + pt[1] * c];
}

// ------------------------------------------------------------------ REDUCCION A PIXEL ART
function downsample(master, opt) {
  const nw = master.w / S, nh = master.h / S;
  const nat = new P.Buf(nw, nh);
  const need = opt.cover ?? 4;
  for (let by = 0; by < nh; by++) for (let bx = 0; bx < nw; bx++) {
    const votes = new Map();
    let cover = 0;
    for (let dy = 0; dy < S; dy++) for (let dx = 0; dx < S; dx++) {
      const c = master.px[(by * S + dy) * master.w + bx * S + dx];
      if (c >>> 24) { votes.set(c, (votes.get(c) || 0) + 1); cover++; }
    }
    if (cover >= need) {
      let top = 0, best = -1;
      for (const [c, n] of votes) if (n > best) { best = n; top = c; }
      nat.px[by * nw + bx] = top;
    }
  }
  if (opt.flash && opt.flash > 0) {
    for (let i = 0; i < nat.px.length; i++) {
      const c = nat.px[i];
      if (!(c >>> 24)) continue;
      const [r, g, b] = P.unpack(c), f = opt.flash;
      nat.px[i] = P.rgb(r + (255 - r) * f, g + (255 - g) * f, b + (255 - b) * f);
    }
  }
  if (opt.pixels) opt.pixels(nat);
  if (opt.outline === false) {
    const out = new P.Buf(CELL, CELL);
    out.sprite(nat, 1, 1);
    return out;
  }
  // P.selout agrega el contorno de 1 px y deja el lienzo en 64x64.
  return P.selout(nat, opt.lit, opt.shade, { dir: [-1, -1] });
}

function newMaster() { return new P.Buf(LOG * S, LOG * S); }

// ================================================================== SLIME
function drawSlime(m, p) {
  const dx = p.dx ?? 0;
  const sx = p.sx ?? 1, sy = p.sy ?? 1;
  const dy = p.dy ?? 0;
  const dead = p.dead ?? 0;
  const rx = 21 * sx, ry = 15.5 * sy * (1 - 0.55 * dead);
  const cx = 31 + dx;
  const by = 52.5 - ry + dy;
  if (dead > 0) {
    const prx = 13 + 15 * dead, pry = 3.6 + 1.6 * dead;
    ell(m, 31, 51.5, prx, pry, R.acid, { bias: 0.32, gain: 0.3, dither: 0.25 });
    ell(m, 27 - 5 * dead, 50.5, prx * 0.5, pry * 0.42, [R.acid[3], R.acid[4]], { bias: 0.72, gain: 0.2, dither: 0.15 });
  }
  // cuerpo principal
  ell(m, cx, by, rx, ry, R.slime, { light: [-0.5, -0.76], bias: 0.47, gain: 0.50, dither: 0.28 });
  // base mas oscura
  ell(m, cx, by + ry * 0.64, rx * 0.88, ry * 0.4, [R.slime[0], R.slime[1], R.slime[2]], { light: [-0.2, 0.85], bias: 0.42, gain: 0.4, dither: 0.2 });
  // nucleo acido
  if (dead < 0.75) {
    ell(m, cx, by + ry * 0.2, rx * 0.42, ry * 0.34, R.acid, { light: [-0.3, -0.6], bias: 0.45, gain: 0.45, dither: 0.25 });
    ell(m, cx - rx * 0.1, by + ry * 0.08, rx * 0.17, ry * 0.12, [R.acid[3], R.acid[4]], { bias: 0.86, gain: 0.1 });
  }
  // brillo superior izquierdo
  ell(m, cx - rx * 0.45, by - ry * 0.55, rx * 0.28, ry * 0.22, [R.slime[3], R.slime[4], R.slime[5]], { light: [-0.6, -0.7], bias: 0.62, gain: 0.32, dither: 0.15 });
  // ojo
  const ey = by - ry * 0.36 + (p.eyeDy ?? 0);
  const erx = 6.6 * Math.sqrt(sx), ery = 5.8 * Math.sqrt(sy * Math.max(0.35, 1 - dead * 0.6));
  const open = p.eyeOpen ?? 1;
  if (open > 0.12 && dead < 0.9) {
    ell(m, cx, ey, erx + 1.6, ery + 1.4, [R.slime[0], R.slime[1]], { bias: 0.5, gain: 0.1 });
    ell(m, cx, ey, erx, ery * open, R.sclera, { light: [-0.4, -0.6], bias: 0.58, gain: 0.3, dither: 0.2 });
    const lx = cx + (p.lookX ?? 0) * 2.1, ly = ey + (p.lookY ?? 0) * 1.7;
    ell(m, lx, ly, erx * 0.48, ery * open * 0.6, [R.acid[1], R.acid[2], R.acid[3]], { bias: 0.62, gain: 0.25, dither: 0.15 });
    ell(m, lx, ly, erx * 0.24, ery * open * 0.45, [R.slime[0], R.slime[0]], { bias: 0.5, gain: 0 });
    ell(m, lx - 1.4, ly - 1.3, 0.95, 0.95, [WHITE, WHITE], { bias: 0.5, gain: 0 });
  } else {
    ell(m, cx, ey, erx * 0.9, 1.15, [R.slime[0]], { bias: 0.5, gain: 0 });
  }
  // boca
  const mopen = (p.mouth ?? 0);
  if (mopen > 0.05) {
    ell(m, cx, by + ry * 0.08, 5.8 + 1.8 * mopen, 1.9 + 3.2 * mopen, [R.slime[0], R.slime[1]], { bias: 0.5, gain: 0.1 });
    ell(m, cx, by + ry * 0.08 + 0.9, 4.2 + 1.0 * mopen, 0.9 + 2.4 * mopen, R.acid, { bias: 0.62, gain: 0.2 });
  } else {
    ell(m, cx, by + ry * 0.1, 5.4, 1.15, [R.slime[0]], { bias: 0.5, gain: 0 });
    ell(m, cx - 3.2, by + ry * 0.1 - 0.5, 0.9, 1.2, [R.sclera[3]], { bias: 0.5, gain: 0 });
    ell(m, cx + 3.2, by + ry * 0.1 - 0.5, 0.9, 1.2, [R.sclera[3]], { bias: 0.5, gain: 0 });
  }
  // gotas
  const drops = [
    [cx - rx * 0.55, by + ry * 0.86, 2.2, 2.5 + dead],
    [cx + rx * 0.36, by + ry * 0.95, 2.5, 2.8 + dead],
    [cx + rx * 0.78, by + ry * 0.62, 1.7, 2.1 + dead],
  ];
  for (const [qx, qy, r1, r2] of drops) {
    ell(m, qx, qy, r1, r2, R.acid, { light: [-0.4, -0.6], bias: 0.55, gain: 0.35, dither: 0.15 });
    ell(m, qx - 0.55, qy - r2 * 0.3, r1 * 0.35, r2 * 0.3, [R.acid[4]], { bias: 0.5, gain: 0 });
  }
  // burbujas flotantes
  if (dead < 0.7 && p.bubbles !== false) {
    const b = p.bubble ?? 0;
    const bub = [[cx - 15, by - ry - 1.5 - b, 1.8], [cx + 14, by - ry - 3.5 + b * 0.6, 2.3], [cx + 4, by - ry - 5.5 - b * 0.4, 1.3]];
    for (const [bx, byy, br] of bub) {
      if (byy < 3) continue;
      ell(m, bx, byy, br, br, R.acid, { bias: 0.62, gain: 0.32, light: [-0.5, -0.6], dither: 0.1 });
      ell(m, bx - br * 0.35, byy - br * 0.35, br * 0.34, br * 0.34, [R.acid[4]], { bias: 0.5, gain: 0 });
    }
  }
}

// ================================================================== GOBLIN
function goblinPose(f = {}) {
  return Object.assign({
    dx: 0, dy: 0, legL: 0, legR: 0, headDy: 0, headDx: 0,
    handAng: 0.35, bladeAng: -1.10, slash: 0, slashT: 0,
    eyes: "open", mouth: 0, flash: 0, dead: 0, brow: 0,
  }, f);
}

function drawGoblinDagger(m, p) {
  const sh = [41 + p.dx, 31.5 + p.dy];
  const hand = [sh[0] + Math.cos(p.handAng) * 10.5, sh[1] + Math.sin(p.handAng) * 10.5];
  // brazo (capsula) y mano
  capsule(m, sh[0], sh[1], hand[0], hand[1], 2.9, 2.4, R.gobSkin, { bias: 0.55, gain: 0.4, dither: 0.2 });
  ell(m, hand[0], hand[1], 2.7, 2.5, R.gobSkin, { bias: 0.55, gain: 0.36 });
  // empunadura y guarda
  const bd = [Math.cos(p.bladeAng), Math.sin(p.bladeAng)];
  const pd = [-bd[1], bd[0]];
  capsule(m, hand[0] - bd[0] * 2.4, hand[1] - bd[1] * 2.4, hand[0] + bd[0] * 2.4, hand[1] + bd[1] * 2.4, 1.25, 1.25, R.leather, { bias: 0.45, gain: 0.4 });
  capsule(m, hand[0] + bd[0] * 2.6 - pd[0] * 3.4, hand[1] + bd[1] * 2.6 - pd[1] * 3.4,
    hand[0] + bd[0] * 2.6 + pd[0] * 3.4, hand[1] + bd[1] * 2.6 + pd[1] * 3.4, 1.15, 1.15, R.amber, { bias: 0.45, gain: 0.35, dither: 0.1 });
  // hoja dentada (poligono)
  const base = [hand[0] + bd[0] * 2.8, hand[1] + bd[1] * 2.8];
  const tip = [base[0] + bd[0] * 15.5, base[1] + bd[1] * 15.5];
  const w1 = 3.0, w2 = 2.4;
  const l1 = [base[0] - pd[0] * w1, base[1] - pd[1] * w1];
  const r1 = [base[0] + pd[0] * w1, base[1] + pd[1] * w1];
  const l2 = [base[0] + bd[0] * 8.5 - pd[0] * w2, base[1] + bd[1] * 8.5 - pd[1] * w2];
  const r2 = [base[0] + bd[0] * 9.5 + pd[0] * 2.0, base[1] + bd[1] * 9.5 + pd[1] * 2.0];
  const notch = [base[0] + bd[0] * 7.0 - pd[0] * 1.2, base[1] + bd[1] * 7.0 - pd[1] * 1.2];
  const blade = [l1, l2, tip, r2, notch, r1];
  poly(m, blade, R.steel, {
    dither: 0.18,
    shade: (x, y) => {
      const vx = x - base[0], vy = y - base[1];
      const along = (vx * bd[0] + vy * bd[1]) / 16.0;
      const across = (vx * pd[0] + vy * pd[1]) / 3.0;
      return 0.44 + 0.38 * (0.55 - across * 0.5) + 0.18 * along;
    },
  });
  // oxidado y brillo
  ell(m, base[0] + bd[0] * 3.4 + pd[0] * 0.8, base[1] + bd[1] * 3.4 + pd[1] * 0.8, 1.3, 1.0, R.rust, { bias: 0.55, gain: 0.2 });
  ell(m, base[0] + bd[0] * 11.0 - pd[0] * 0.9, base[1] + bd[1] * 11.0 - pd[1] * 0.9, 0.75, 0.6, [WHITE, WHITE], { bias: 0.5, gain: 0 });
}

function drawGoblin(m, raw) {
  const p = goblinPose(raw);
  const dx = p.dx, dy = p.dy, dead = p.dead;
  // orejas puntiagudas
  poly(m, [[22 + dx, 20 + dy], [5 + dx, 14 + dy], [9 + dx, 20 + dy], [20 + dx, 28 + dy]], R.gobSkin, { bias: 0.5, gain: 0.3, dither: 0.2 });
  poly(m, [[40 + dx, 20 + dy], [57 + dx, 14 + dy], [53 + dx, 20 + dy], [42 + dx, 28 + dy]], R.gobSkin, { bias: 0.42, gain: 0.3, dither: 0.2 });
  poly(m, [[20 + dx, 21 + dy], [10 + dx, 17.5 + dy], [12.5 + dx, 21.5 + dy], [19 + dx, 25.5 + dy]], [R.gobSkin[0], R.gobSkin[1], R.rust[1]], { bias: 0.45, gain: 0.2 });
  poly(m, [[42 + dx, 21 + dy], [52 + dx, 17.5 + dy], [49.5 + dx, 21.5 + dy], [43 + dx, 25.5 + dy]], [R.gobSkin[0], R.gobSkin[1], R.rust[1]], { bias: 0.4, gain: 0.2 });
  // piernas y botas
  const legLX = 25.5 + dx, legRX = 36.5 + dx;
  const topY = 39 + dy;
  const footLY = 50.5 + p.legL, footRY = 50.5 + p.legR;
  capsule(m, legLX, topY, legLX, footLY - 3, 3.3, 2.8, [R.gobHood[0], R.gobHood[1], R.gobHood[2]], { bias: 0.45, gain: 0.35 });
  capsule(m, legRX, topY, legRX, footRY - 3, 3.3, 2.8, [R.gobHood[0], R.gobHood[1], R.gobHood[2]], { bias: 0.4, gain: 0.35 });
  ell(m, legLX - 0.5, footLY, 4.4, 2.6, R.leather, { bias: 0.48, gain: 0.42, light: [-0.4, -0.7] });
  ell(m, legRX + 0.5, footRY, 4.4, 2.6, R.leather, { bias: 0.42, gain: 0.42, light: [-0.4, -0.7] });
  // falda hecha jirones
  poly(m, [[21 + dx, 40 + dy], [41.5 + dx, 40 + dy], [43.5 + dx, 46 + dy], [38 + dx, 44.5 + dy], [34 + dx, 47.5 + dy], [30 + dx, 44.6 + dy], [26 + dx, 47.3 + dy], [21 + dx, 44.6 + dy]], [R.gobHood[0], R.gobHood[1], R.gobHood[2]], { bias: 0.4, gain: 0.3 });
  // brazo izquierdo (garra)
  capsule(m, 21.5 + dx, 31.5 + dy, 13.5 + dx, 38 + dy, 3.0, 2.5, R.gobSkin, { bias: 0.52, gain: 0.38, dither: 0.2 });
  ell(m, 13 + dx, 38.6 + dy, 2.9, 2.6, R.gobSkin, { bias: 0.52, gain: 0.35 });
  ell(m, 10.6 + dx, 39.4 + dy, 1.4, 0.9, [R.gobSkin[4], R.gobSkin[5]], { bias: 0.6, gain: 0.1 });
  // torso / chaleco
  ell(m, 31 + dx, 35.5 + dy, 11.0, 9.6, R.gobHood, { bias: 0.52, gain: 0.42, dither: 0.24 });
  // cinturon
  poly(m, [[21 + dx, 37.4 + dy], [41 + dx, 37.4 + dy], [41.4 + dx, 40.2 + dy], [20.8 + dx, 40.2 + dy]], R.leather, { bias: 0.42, gain: 0.25, dither: 0.1 });
  ell(m, 31 + dx, 38.9 + dy, 2.4, 2.1, R.amber, { bias: 0.58, gain: 0.35, dither: 0.1 });
  ell(m, 31 + dx, 38.9 + dy, 1.1, 0.95, [R.gobHood[0]], { bias: 0.5, gain: 0 });
  // capucha
  const hdx = p.headDx, hdy = p.headDy;
  ell(m, 31 + dx + hdx, 22.5 + dy + hdy, 16.8, 14.2, R.gobHood, { bias: 0.56, gain: 0.44, dither: 0.26 });
  ell(m, 24.5 + dx + hdx, 14.5 + dy + hdy, 6.5, 3.8, [R.gobHood[3], R.gobHood[4], R.gobHood[5]], { bias: 0.6, gain: 0.3, dither: 0.15, light: [-0.5, -0.7] });
  // abertura oscura
  ell(m, 32 + dx + hdx, 25 + dy + hdy, 11.8, 9.8, [R.gobHood[0], R.gobHood[1]], { bias: 0.42, gain: 0.25, dither: 0.15 });
  // cara
  const fdx = dx + hdx, fdy = dy + hdy + p.headDy * 0.0;
  ell(m, 32 + fdx, 25 + fdy, 10.0, 8.6, R.gobSkin, { light: [-0.5, -0.7], bias: 0.5, gain: 0.44, dither: 0.24 });
  // sombra de la capucha sobre la frente
  ell(m, 32 + fdx, 19.6 + fdy, 9.4, 3.2, [R.gobSkin[0], R.gobSkin[1], R.gobSkin[2]], { bias: 0.4, gain: 0.25, dither: 0.15 });
  // nariz
  ell(m, 32 + fdx, 27.8 + fdy, 3.3, 2.9, [R.gobSkin[2], R.gobSkin[3], R.gobSkin[4], R.gobSkin[5]], { bias: 0.56, gain: 0.4, dither: 0.15 });
  ell(m, 31 + fdx, 27.0 + fdy, 1.1, 0.9, [R.gobSkin[5]], { bias: 0.6, gain: 0.1 });
  // ojos
  const eyes = p.eyes;
  const eyePos = [[27.2 + fdx, 23.4 + fdy], [36.8 + fdx, 23.4 + fdy]];
  for (let i = 0; i < 2; i++) {
    const [ex, ey] = eyePos[i];
    if (eyes === "closed") {
      ell(m, ex, ey + 0.4, 2.5, 0.75, [R.gobSkin[0]], { bias: 0.5, gain: 0 });
    } else if (eyes === "x") {
      capsule(m, ex - 1.7, ey - 1.6, ex + 1.7, ey + 1.6, 0.55, 0.55, [R.gobSkin[0]], { bias: 0.5, gain: 0 });
      capsule(m, ex + 1.7, ey - 1.6, ex - 1.7, ey + 1.6, 0.55, 0.55, [R.gobSkin[0]], { bias: 0.5, gain: 0 });
    } else {
      ell(m, ex, ey, 3.0, 2.4, [R.gobHood[0]], { bias: 0.5, gain: 0.05 });
      ell(m, ex, ey, 2.35, 1.95, R.amber, { bias: 0.6, gain: 0.33, dither: 0.12 });
      ell(m, ex + (p.lookX ?? 0) * 0.7, ey + 0.15, 0.95, 1.45, [R.gobHood[0], R.gobHood[0]], { bias: 0.5, gain: 0 });
      ell(m, ex - 0.9, ey - 0.8, 0.65, 0.65, [WHITE], { bias: 0.5, gain: 0 });
    }
  }
  // cejas
  if (eyes === "open") {
    capsule(m, 24.6 + fdx, 20.4 + fdy + p.brow, 29.8 + fdx, 22.0 + fdy + p.brow * 0.4, 0.8, 0.8, [R.gobSkin[0]], { bias: 0.5, gain: 0 });
    capsule(m, 39.4 + fdx, 20.4 + fdy + p.brow, 34.2 + fdx, 22.0 + fdy + p.brow * 0.4, 0.8, 0.8, [R.gobSkin[0]], { bias: 0.5, gain: 0 });
  }
  // boca con colmillos
  if (p.mouth > 0.1) {
    ell(m, 32 + fdx, 30.8 + fdy, 5.4, 1.6 + 1.6 * p.mouth, [R.gobHood[0], R.gobHood[0]], { bias: 0.5, gain: 0 });
    ell(m, 29.4 + fdx, 30.0 + fdy, 1.0, 1.7, [R.bone[3]], { bias: 0.5, gain: 0 });
    ell(m, 34.6 + fdx, 30.0 + fdy, 1.0, 1.7, [R.bone[3]], { bias: 0.5, gain: 0 });
  } else {
    ell(m, 32 + fdx, 30.6 + fdy, 5.2, 1.05, [R.gobSkin[0]], { bias: 0.5, gain: 0 });
    ell(m, 29.4 + fdx, 30.5 + fdy, 0.9, 1.35, [R.bone[3]], { bias: 0.5, gain: 0 });
    ell(m, 34.6 + fdx, 30.5 + fdy, 0.9, 1.35, [R.bone[3]], { bias: 0.5, gain: 0 });
  }
  // estela del tajo (detras de la daga)
  if (p.slash > 0) {
    const a0 = -1.5, a1 = 0.85;
    const alpha = p.slash;
    const n = Math.max(1, Math.ceil(7 * alpha));
    const ramp = [R.steel[1], R.steel[2], R.steel[3], R.steel[4], WHITE];
    arcTrail(m, 33 + dx, 33 + dy, 20, 29, p.slashT === 0 ? a0 : a0 + 0.9, a1, ramp);
  }
  // brazo de la daga
  if (dead > 0) {
    // daga caida en el suelo
    capsule(m, 44.5 + dx, 48.5, 54 + dx, 50.5, 1.4, 1.4, R.wood, { bias: 0.45, gain: 0.35 });
    poly(m, [[46 + dx, 47.4], [55 + dx, 49.6], [55.4 + dx, 51.2], [45.8 + dx, 49.2]], R.steel, { bias: 0.5, gain: 0.3, dither: 0.15 });
    capsule(m, 41 + dx, 32 + dy, 43 + dx, 42 + dy, 2.8, 2.4, R.gobSkin, { bias: 0.5, gain: 0.35 });
  } else {
    drawGoblinDagger(m, p);
  }
}

// ================================================================== MAGE
function magePose(f = {}) {
  return Object.assign({ dx: 0, dy: 0, hem: 0, orb: 0, staffDy: 0, cast: 0, flash: 0, eyes: "glow", hoodDx: 0, hoodDy: 0, dead: 0 }, f);
}

function drawMageStaff(m, p) {
  const dx = p.dx, dy = p.dy, sy = p.staffDy;
  const bx = 48.5 + dx, by = 53.0;
  const tx = 46.5 + dx, ty = 19.0 + dy + sy;
  // baston
  capsule(m, bx, by, tx, ty, 1.9, 1.5, R.wood, { bias: 0.5, gain: 0.45, dither: 0.2 });
  // nudos
  ell(m, 47.6 + dx, 34 + dy + sy * 0.5, 1.9, 1.5, R.wood, { bias: 0.55, gain: 0.35, dither: 0.1 });
  // garras que sujetan el orbe
  capsule(m, tx, ty, tx - 3.6, ty - 3.6, 1.5, 0.9, R.wood, { bias: 0.5, gain: 0.3 });
  capsule(m, tx, ty, tx + 3.4, ty - 3.8, 1.5, 0.9, R.wood, { bias: 0.45, gain: 0.3 });
  capsule(m, tx, ty, tx + 0.4, ty - 5.2, 1.4, 0.8, R.wood, { bias: 0.48, gain: 0.3 });
  // orbe magico (halo -> cuerpo -> nucleo)
  const ox = tx, oy = ty - 4.6;
  const pulse = p.orb;
  const halo = 5.6 + pulse * 1.5;
  ell(m, ox, oy, halo + 1.4, halo + 1.4, [R.orb[0], R.orb[1]], { bias: 0.46, gain: 0.2, dither: 0.15 });
  ell(m, ox, oy, halo, halo, [R.orb[1], R.orb[2], R.orb[3]], { bias: 0.56, gain: 0.35, dither: 0.15 });
  ell(m, ox, oy, 3.2 + pulse * 0.6, 3.2 + pulse * 0.6, [R.cyan[1], R.cyan[2], R.cyan[3]], { bias: 0.6, gain: 0.3, dither: 0.1 });
  ell(m, ox - 0.6, oy - 0.6, 1.5 + pulse * 0.25, 1.5 + pulse * 0.25, [WHITE, WHITE], { bias: 0.5, gain: 0 });
  if (p.cast > 0.2) {
    const rr = 7.2 + p.cast * 0.8;
    ell(m, ox, oy, rr, rr, [R.cyan[3]], { bias: 0.5, gain: 0 });
    ell(m, ox, oy, rr - 1.3, rr - 1.3, [R.orb[1], R.orb[2]], { bias: 0.5, gain: 0.1 });
    ell(m, ox, oy, 3.6 + p.cast * 0.9, 3.6 + p.cast * 0.9, [R.cyan[2], R.cyan[3], WHITE], { bias: 0.62, gain: 0.3 });
  }
}

function drawMage(m, raw) {
  const p = magePose(raw);
  const dx = p.dx, dy = p.dy, hem = p.hem;
  const bx = dx; // desplazamiento general
  if (p.dead > 0) { drawMageDead(m, p); return; }
  drawMageStaff(m, p);
  // manto campana
  const robePts = [
    [23 + bx, 21 + dy], [39 + bx, 21 + dy], [45 + bx, 32 + dy], [50 + bx + hem, 48 + dy],
    [45 + bx + hem, 50.5 + dy], [40 + bx + hem * 0.5, 48.8 + dy], [35 + bx, 51.8 + dy],
    [30 + bx, 48.8 + dy], [25 + bx, 51.6 + dy], [19 + bx - hem * 0.5, 49.0 + dy], [13 + bx - hem, 50.5 + dy],
    [10 + bx - hem, 47 + dy], [16 + bx, 32 + dy],
  ];
  poly(m, robePts, R.robe, {
    dither: 0.26,
    shade: (x, y) => 0.72 - (x - (14 + bx)) * 0.0125 + (46 - y) * 0.004,
  });
  // pliegues oscuros
  capsule(m, 24 + bx, 26 + dy, 20 + bx - hem * 0.4, 48 + dy, 0.9, 1.1, [R.robe[0], R.robe[1]], { bias: 0.42, gain: 0.2 });
  capsule(m, 33 + bx, 26 + dy, 34 + bx, 49 + dy, 0.9, 1.1, [R.robe[0], R.robe[1]], { bias: 0.42, gain: 0.2 });
  capsule(m, 39 + bx, 28 + dy, 43 + bx + hem * 0.6, 47 + dy, 0.9, 1.1, [R.robe[0], R.robe[1]], { bias: 0.4, gain: 0.2 });
  // panel frontal mas claro
  poly(m, [[27 + bx, 25 + dy], [36 + bx, 25 + dy], [39 + bx + hem * 0.4, 46 + dy], [24 + bx + hem * 0.4, 46 + dy]], [R.robe[2], R.robe[3], R.robe[4]], {
    bias: 0.58, gain: 0.25, dither: 0.2,
    shade: (x, y) => 0.62 - (x - 26 - bx) * 0.008,
  });
  // runas cian en el borde
  const runes = [[18 + bx - hem * 0.7, 44.6 + dy], [25 + bx, 45.4 + dy], [32 + bx, 44.8 + dy], [39 + bx + hem * 0.5, 45.6 + dy], [45 + bx + hem * 0.9, 44.4 + dy], [32 + bx, 29.5 + dy]];
  for (const [rx, ry] of runes) {
    ell(m, rx, ry, 1.35, 1.55, [R.cyan[1], R.cyan[2], R.cyan[3]], { bias: 0.62, gain: 0.3, dither: 0.1 });
    ell(m, rx, ry, 0.55, 0.6, [WHITE, WHITE], { bias: 0.5, gain: 0 });
  }
  // banda inferior oscura
  poly(m, [[11 + bx - hem, 47.4 + dy], [50 + bx + hem, 47.6 + dy], [49 + bx + hem, 50.8 + dy], [12 + bx - hem, 50.5 + dy]], [R.robe[0], R.robe[1], R.robe[2]], { bias: 0.38, gain: 0.22, dither: 0.15 });
  // manga izquierda
  poly(m, [[24 + bx, 23 + dy], [16 + bx, 27 + dy], [8 + bx, 38 + dy], [11.5 + bx, 41.5 + dy], [19 + bx, 40 + dy], [25 + bx, 33 + dy]], R.robe, {
    dither: 0.22,
    shade: (x, y) => 0.74 - (x - (8 + bx)) * 0.011,
  });
  ell(m, 12.5 + bx, 39.2 + dy, 3.2, 2.4, [R.robe[0], R.robe[1]], { bias: 0.35, gain: 0.15 });
  ell(m, 11.6 + bx, 38.5 + dy, 1.1, 1.0, [R.cyan[2], R.cyan[3]], { bias: 0.6, gain: 0.1 });
  // capucha
  const hx = bx + p.hoodDx, hy = dy + p.hoodDy;
  ell(m, 31 + hx, 16.5 + hy, 12.4, 12.6, R.robe, { bias: 0.56, gain: 0.44, dither: 0.26 });
  poly(m, [[24 + hx, 10 + hy], [26.5 + hx, 2.6 + hy], [32.5 + hx, 7.2 + hy], [37 + hx, 11 + hy]], R.robe, { bias: 0.6, gain: 0.3, dither: 0.2 });
  ell(m, 25.5 + hx, 9.5 + hy, 4.6, 3.4, [R.robe[3], R.robe[4], R.robe[5]], { bias: 0.62, gain: 0.3, dither: 0.15, light: [-0.5, -0.7] });
  // abertura de la capucha
  ell(m, 32 + hx, 20.5 + hy, 9.2, 9.4, [R.robe[0], [16, 10, 34]], { bias: 0.34, gain: 0.2, dither: 0.12 });
  // mascara de hueso
  const mx = 32 + hx, my = 21.2 + hy;
  ell(m, mx, my, 6.2, 6.8, R.bone, { light: [-0.5, -0.7], bias: 0.56, gain: 0.4, dither: 0.22 });
  ell(m, mx - 0.8, my - 3.2, 3.4, 1.5, [R.bone[3], R.bone[3], [244, 238, 220]], { bias: 0.6, gain: 0.2, dither: 0.1 });
  // cuencas y ojos
  const eyeGlow = p.eyes !== "dim";
  for (const ex of [mx - 2.7, mx + 2.7]) {
    ell(m, ex, my - 0.6, 2.05, 2.3, [[10, 6, 22], [10, 6, 22]], { bias: 0.5, gain: 0 });
    if (p.eyes === "x") {
      capsule(m, ex - 1.2, my - 1.8, ex + 1.2, my + 0.6, 0.55, 0.55, [R.cyan[3]], { bias: 0.5, gain: 0 });
      capsule(m, ex + 1.2, my - 1.8, ex - 1.2, my + 0.6, 0.55, 0.55, [R.cyan[3]], { bias: 0.5, gain: 0 });
    } else if (eyeGlow) {
      ell(m, ex, my - 0.5, 1.35, 1.55, [R.cyan[1], R.cyan[2], R.cyan[3]], { bias: 0.62, gain: 0.3, dither: 0.05 });
      ell(m, ex, my - 0.5, 0.62, 0.7, [WHITE], { bias: 0.5, gain: 0 });
    } else {
      ell(m, ex, my - 0.5, 0.8, 0.9, [R.robe[0]], { bias: 0.5, gain: 0 });
    }
  }
  // nariz y dientes de la mascara
  ell(m, mx, my + 2.2, 0.95, 1.3, [[18, 12, 30]], { bias: 0.5, gain: 0 });
  for (let i = -1; i <= 1; i++) ell(m, mx + i * 1.7, my + 4.7, 0.45, 1.15, [[18, 12, 30]], { bias: 0.5, gain: 0 });
  // manga derecha sujetando el baston
  poly(m, [[39 + bx, 23 + dy], [46 + bx, 28 + dy + p.staffDy * 0.4], [48 + bx, 37 + dy + p.staffDy * 0.5], [42 + bx, 38 + dy], [37 + bx, 31 + dy]], R.robe, {
    dither: 0.22,
    shade: (x, y) => 0.68 - (x - (37 + bx)) * 0.01,
  });
  ell(m, 46.6 + dx, 34.0 + dy + p.staffDy * 0.5, 2.5, 2.2, R.bone, { bias: 0.52, gain: 0.35, dither: 0.1 });
  ell(m, 47.0 + dx, 29.5 + dy + p.staffDy * 0.45, 1.2, 1.1, [R.cyan[2], R.cyan[3]], { bias: 0.6, gain: 0.1 });
}

function drawMageDead(m, p) {
  const t = p.dead; // 0..1
  // monton de tunica
  const rx = 14 + 8 * t, ry = 7.5 - 2.0 * t;
  ell(m, 31, 51.5 - ry * 0.1, rx, ry, R.robe, { light: [-0.5, -0.8], bias: 0.5, gain: 0.42, dither: 0.26 });
  ell(m, 31, 53.0, rx + 1.5, 2.6, [R.robe[0], R.robe[1]], { bias: 0.35, gain: 0.2 });
  // pliegues
  capsule(m, 24, 47, 18, 52, 0.9, 1.2, [R.robe[0], R.robe[1]], { bias: 0.42, gain: 0.2 });
  capsule(m, 37, 46, 43, 51.5, 0.9, 1.2, [R.robe[0], R.robe[1]], { bias: 0.4, gain: 0.2 });
  // capucha caida
  const hy = 43.5 + 2.5 * t;
  ell(m, 22 + 3 * t, hy, 8.5, 6.4, R.robe, { bias: 0.55, gain: 0.38, dither: 0.22 });
  ell(m, 28 + 3 * t, hy + 0.8, 5.4, 4.6, [R.robe[0], [16, 10, 34]], { bias: 0.35, gain: 0.2 });
  // mascara
  ell(m, 29.4 + 3 * t, hy + 1.2, 4.4, 4.8, R.bone, { bias: 0.55, gain: 0.38, dither: 0.2 });
  for (const ex of [27.8 + 3 * t, 31.0 + 3 * t]) {
    ell(m, ex, hy + 0.5, 1.4, 1.6, [[10, 6, 22]], { bias: 0.5, gain: 0 });
    if (t < 0.8) ell(m, ex, hy + 0.5, 0.62, 0.72, [R.cyan[2], R.cyan[3]], { bias: 0.6, gain: 0.1 });
  }
  ell(m, 29.4 + 3 * t, hy + 2.6, 0.7, 0.9, [[18, 12, 30]], { bias: 0.5, gain: 0 });
  // baston tirado
  capsule(m, 8, 52.5, 50, 49.5, 1.6, 1.4, R.wood, { bias: 0.46, gain: 0.4, dither: 0.2 });
  // orbe apagado
  const ox = 53, oy = 49.0;
  ell(m, ox, oy, 4.6, 4.4, [R.orb[0], R.orb[1]], { bias: 0.4, gain: 0.25 });
  ell(m, ox, oy, 2.8, 2.7, [R.orb[1], R.orb[2], R.orb[3]], { bias: 0.5, gain: 0.3 });
  if (t < 0.75) ell(m, ox - 0.4, oy - 0.4, 1.2, 1.1, [R.cyan[2], R.cyan[3]], { bias: 0.6, gain: 0.2 });
}

// ================================================================== MURCIELAGO
function batPose(f = {}) {
  return Object.assign({ dx: 0, dy: 0, flap: 0.6, spread: 1.0, tilt: 0.0, eyes: "glow", mouth: 0, flash: 0, dead: 0 }, f);
}

function drawBatWing(m, p, side) {
  // side: -1 izquierda, +1 derecha
  const sx = 27.5 + p.dx, sy = 31.0 + p.dy;
  const ang = -p.flap * 0.62 * side; // positiva = alas arriba en ambos lados
  const sp = p.spread;
  const local = [
    [0, 0],
    [-9 * sp, -4],
    [-22 * sp, -7.5],
    [-19.5 * sp, 2.5],
    [-14.5 * sp, 8.5],
    [-6 * sp, 8],
    [0, 4],
  ];
  const tr = (pt) => [sx + side * pt[0], sy + pt[1]];
  const rp = local.map((pt) => { const r = rot(pt, ang); return [sx + side * r[0], sy + r[1]]; });
  const S0 = rp[0], W = rp[1], F1 = rp[2], F2 = rp[3], F3 = rp[4], R0 = rp[5], R1 = rp[6];
  const mid = (a, b, k) => [S0[0] + (a[0] + b[0] - 2 * S0[0]) * 0.5 * k, S0[1] + (a[1] + b[1] - 2 * S0[1]) * 0.5 * k];
  const m12 = mid(F1, F2, 0.88), m23 = mid(F2, F3, 0.9), m3r = mid(F3, R0, 0.94);
  const wing = [S0, W, F1, m12, F2, m23, F3, m3r, R0, R1];
  const light = [-0.55, -0.72];
  poly(m, wing, R.batWing, {
    dither: 0.24, bias: 0.5, gain: 0.3,
    shade: (x, y) => {
      const vx = x - S0[0], vy = y - S0[1];
      // revertir rotacion para iluminar en el espacio local del ala
      const l = rot([vx, vy], -ang);
      const u = 0.58 + (side * l[0]) * 0.014 + l[1] * 0.012;
      return u;
    },
  });
  // huesos de los dedos
  const boneRamp = [R.batWing[1], R.batWing[2], R.batWing[3], R.batWing[4]];
  capsule(m, S0[0], S0[1], W[0], W[1], 1.9, 1.5, boneRamp, { bias: 0.55, gain: 0.35, dither: 0.15 });
  capsule(m, W[0], W[1], F1[0], F1[1], 1.4, 0.8, boneRamp, { bias: 0.58, gain: 0.32, dither: 0.15 });
  capsule(m, W[0], W[1], F2[0], F2[1], 1.1, 0.7, [R.batWing[0], R.batWing[1], R.batWing[2]], { bias: 0.46, gain: 0.3, dither: 0.1 });
  capsule(m, W[0], W[1], F3[0], F3[1], 1.0, 0.6, [R.batWing[0], R.batWing[1], R.batWing[2]], { bias: 0.42, gain: 0.3, dither: 0.1 });
  // garras en la punta
  ell(m, W[0], W[1] - 0.8, 1.15, 1.0, [R.batFur[2], R.batFur[3]], { bias: 0.55, gain: 0.3 });
}

function drawBat(m, raw) {
  const p = batPose(raw);
  const dx = p.dx, dy = p.dy;
  if (p.dead > 0) {
    // alas plegadas alrededor del cuerpo caido
    const w = 1 - 0.55 * p.dead;
    drawBatWing(m, Object.assign({}, p, { flap: -0.15 - 0.4 * p.dead, spread: 0.72 * w + 0.2, dy: dy }), -1);
    drawBatWing(m, Object.assign({}, p, { flap: -0.15 - 0.4 * p.dead, spread: 0.72 * w + 0.2, dy: dy }), 1);
  } else {
    drawBatWing(m, p, -1);
    drawBatWing(m, p, 1);
  }
  // cuerpo
  ell(m, 31 + dx, 34 + dy, 6.4, 7.4, R.batFur, { bias: 0.5, gain: 0.46, dither: 0.22 });
  // pecho claro
  ell(m, 31 + dx, 35.2 + dy, 3.3, 3.9, [R.batFur[2], R.batFur[3], R.batFur[4]], { bias: 0.56, gain: 0.34, dither: 0.15 });
  // patitas
  ell(m, 28.6 + dx, 41.2 + dy, 1.7, 1.3, [R.batFur[1], R.batFur[2]], { bias: 0.45, gain: 0.3 });
  ell(m, 33.4 + dx, 41.2 + dy, 1.7, 1.3, [R.batFur[1], R.batFur[2]], { bias: 0.45, gain: 0.3 });
  // orejas
  poly(m, [[21 + dx, 10.5 + dy], [28 + dx, 19.5 + dy], [22 + dx, 23 + dy], [18.6 + dx, 16.5 + dy]], R.batFur, { bias: 0.52, gain: 0.34, dither: 0.18 });
  poly(m, [[41 + dx, 10.5 + dy], [34 + dx, 19.5 + dy], [40 + dx, 23 + dy], [43.4 + dx, 16.5 + dy]], R.batFur, { bias: 0.44, gain: 0.34, dither: 0.18 });
  poly(m, [[21.8 + dx, 14 + dy], [25.6 + dx, 19.2 + dy], [22.6 + dx, 21 + dy]], [R.magenta[0], R.magenta[1], R.magenta[2]], { bias: 0.45, gain: 0.25 });
  poly(m, [[40.2 + dx, 14 + dy], [36.4 + dx, 19.2 + dy], [39.4 + dx, 21 + dy]], [R.magenta[0], R.magenta[1], R.magenta[2]], { bias: 0.4, gain: 0.25 });
  // cabeza
  ell(m, 31 + dx, 26 + dy, 7.0, 5.8, R.batFur, { bias: 0.54, gain: 0.44, dither: 0.22 });
  // pelo del copete
  ell(m, 28.5 + dx, 22.2 + dy, 2.6, 1.7, [R.batFur[2], R.batFur[3], R.batFur[4]], { bias: 0.58, gain: 0.3 });
  // ojos
  for (const sx of [-3.3, 3.3]) {
    const ex = 31 + dx + sx, ey = 26.1 + dy;
    ell(m, ex, ey, 2.75, 2.5, [R.batFur[0], R.batFur[1]], { bias: 0.42, gain: 0.1 });
    if (p.eyes === "x") {
      capsule(m, ex - 1.5, ey - 1.5, ex + 1.5, ey + 1.5, 0.6, 0.6, [R.batFur[0]], { bias: 0.5, gain: 0 });
      capsule(m, ex + 1.5, ey - 1.5, ex - 1.5, ey + 1.5, 0.6, 0.6, [R.batFur[0]], { bias: 0.5, gain: 0 });
    } else if (p.eyes === "closed") {
      ell(m, ex, ey + 0.4, 1.9, 0.7, [R.batFur[0]], { bias: 0.5, gain: 0 });
    } else {
      const r = p.eyes === "angry" ? 2.25 : 1.95;
      ell(m, ex, ey, r, r * 0.95, R.magenta, { bias: 0.62, gain: 0.34, dither: 0.08 });
      ell(m, ex - 0.2, ey, 0.8, 1.15, [R.batFur[0]], { bias: 0.5, gain: 0 });
      ell(m, ex - 0.9, ey - 0.9, 0.62, 0.62, [WHITE], { bias: 0.5, gain: 0 });
    }
  }
  // nariz y colmillos
  ell(m, 31 + dx, 28.0 + dy, 1.1, 0.85, [R.batFur[0]], { bias: 0.5, gain: 0 });
  const mopen = p.mouth;
  if (mopen > 0.1) {
    ell(m, 31 + dx, 30.1 + dy, 2.6, 0.9 + 1.1 * mopen, [R.batFur[0], [20, 6, 26]], { bias: 0.5, gain: 0 });
    ell(m, 31 + dx, 30.4 + dy, 1.4, 0.5 + 0.8 * mopen, [R.magenta[1], R.magenta[2]], { bias: 0.55, gain: 0.1 });
  }
  poly(m, [[29.0 + dx, 29.4 + dy], [30.0 + dx, 32.2 + dy], [30.2 + dx, 29.7 + dy]], [R.bone[3], WHITE], { bias: 0.5, gain: 0 });
  poly(m, [[33.0 + dx, 29.4 + dy], [32.0 + dx, 32.2 + dy], [31.8 + dx, 29.7 + dy]], [R.bone[3], WHITE], { bias: 0.5, gain: 0 });
}

// ================================================================== FRAMES Y HOJAS
function renderFrames(drawFn, frames, opt) {
  const out = [];
  for (const fr of frames) {
    const m = newMaster();
    drawFn(m, fr);
    const o = Object.assign({}, opt, { flash: fr.flash ?? opt.flash ?? 0 });
    // El flash se aplica al buffer nativo dentro de downsample (opt.flash).
    out.push(downsample(m, o));
  }
  return out;
}

function makeSheet(name, drawFn, frames, cols, opt, anims) {
  const bufs = renderFrames(drawFn, frames, opt);
  const packed = P.pack(bufs, { cols, pad: 0 });
  const dir = path.join(ASSETS, name);
  fs.mkdirSync(dir, { recursive: true });
  P.save(packed, path.join(dir, `${name}.png`));
  fs.mkdirSync(PREVIEW_DIR, { recursive: true });
  const sheet = P.sheet(bufs.map((b, i) => ({ buf: b, label: String(i) })), { cols, scale: 4, gap: 4 });
  P.save(sheet, path.join(PREVIEW_DIR, `enemy_${name}_preview.png`));
  const nativeSheet = P.sheet(bufs.map((b, i) => ({ buf: b, label: String(i) })), { cols, scale: 1, gap: 2 });
  P.save(nativeSheet, path.join(PREVIEW_DIR, `enemy_${name}_native.png`));
  // validacion de silueta en el primer frame
  const ec = P.edgeCheck(bufs[0]);
  console.log(`${name}: ${bufs.length} frames, celda ${CELL}x${CELL}, hoja ${packed.w}x${packed.h} (cols ${cols})`);
  console.log(`  bordes frame0: nubs=${ec.nubs.length} strips=${ec.strips.length} holes=${ec.holes.length}`);
  return { name, cols, count: bufs.length, anims };
}

// --- Slime: idle 4, walk 4, attack 3, hit 2, dead 4 (17 frames, 4 cols)
const slimeFrames = [];
for (let i = 0; i < 4; i++) {
  const sq = [[1.05, 0.96], [1.0, 1.0], [0.95, 1.04], [1.0, 1.0]][i];
  slimeFrames.push({ sx: sq[0], sy: sq[1], lookX: [0.2, 0.5, 0.3, 0][i], lookY: [0.1, 0.1, 0.2, 0.1][i], bubble: [0, 0.8, 1.4, 0.6][i], mouth: [0, 0, 0, 0.25][i] });
}
for (let i = 0; i < 4; i++) {
  const sq = [[1.1, 0.9], [0.93, 1.07], [1.06, 0.95], [0.97, 1.03]][i];
  slimeFrames.push({ sx: sq[0], sy: sq[1], dy: [0, -2.5, 0, -1][i], lookX: [0.4, 0.7, 0.4, -0.2][i], bubble: [0.5, 1.2, 1.6, 0.8][i] });
}
slimeFrames.push({ sx: 1.2, sy: 0.78, dy: 2, eyeOpen: 1.0, mouth: 0.35, lookY: 0.3 });
slimeFrames.push({ sx: 0.86, sy: 1.22, dy: -7, eyeOpen: 1.0, mouth: 0.95, lookY: 0.1, bubble: 1.5 });
slimeFrames.push({ sx: 1.24, sy: 0.74, dy: 3, eyeOpen: 0.75, mouth: 0.7, bubble: 0 });
slimeFrames.push({ sx: 0.92, sy: 1.05, dx: -2, flash: 0.5, eyeOpen: 0.5, mouth: 0.5 });
slimeFrames.push({ sx: 0.9, sy: 1.07, dx: 2, flash: 0.15, eyeOpen: 0.35, mouth: 0.3 });
for (let i = 0; i < 4; i++) {
  const t = [0.22, 0.48, 0.78, 1.0][i];
  slimeFrames.push({ dead: t, eyeOpen: i === 0 ? 0.5 : 0, mouth: i === 0 ? 0.4 : 0, bubbles: i < 1, lookY: 0.2 });
}
const slimeMeta = makeSheet("slime", drawSlime, slimeFrames, 4, { lit: R.slime[4], shade: R.slime[0] });

// --- Goblin: idle 4, walk 6, attack 3, hit 2, dead 3 (18 frames, 5 cols)
const gobFrames = [];
for (let i = 0; i < 4; i++) {
  gobFrames.push({ dy: [0, 0.8, 1.0, 0.4][i], handAng: 0.35 + [0, 0.08, -0.06, 0][i], bladeAng: -1.1 + [0, 0.06, -0.05, 0][i], eyes: i === 3 ? "closed" : "open", brow: [0, 0.2, 0.2, 0][i] });
}
for (let i = 0; i < 6; i++) {
  const ph = i / 6 * Math.PI * 2;
  gobFrames.push({
    dy: -1 + Math.round(Math.sin(ph) * 1.2), dx: Math.sin(ph) * 0.7,
    legL: Math.max(0, Math.sin(ph)) * 2.4, legR: Math.max(0, -Math.sin(ph)) * 2.4,
    handAng: 0.32 + Math.sin(ph) * 0.12, bladeAng: -1.08 + Math.sin(ph) * 0.16,
    headDy: Math.round(Math.cos(ph) * 0.6), eyes: "open",
  });
}
gobFrames.push({ dx: -1.5, dy: 0.5, handAng: -1.0, bladeAng: -2.15, slash: 0.0, eyes: "open", mouth: 0.5, brow: 0.4 });
gobFrames.push({ dx: 2.0, dy: 0.5, handAng: 0.75, bladeAng: 0.85, slash: 1.0, slashT: 1, eyes: "open", mouth: 0.8, brow: 0.6 });
gobFrames.push({ dx: 1.5, dy: 0.8, handAng: 0.95, bladeAng: 1.25, slash: 0.45, slashT: 1, eyes: "open", mouth: 0.4, brow: 0.2 });
gobFrames.push({ dx: -2.2, dy: -0.5, headDx: -1.2, handAng: 0.5, bladeAng: -0.8, eyes: "closed", mouth: 0.5, flash: 0.5, brow: 0.4 });
gobFrames.push({ dx: -1.0, dy: 0.2, headDx: -0.5, handAng: 0.4, bladeAng: -1.0, eyes: "closed", mouth: 0.3, flash: 0.12 });
gobFrames.push({ dead: 0.3, dx: -1, dy: 3, headDx: -0.5, eyes: "x", mouth: 0.3, legL: 0.6, legR: 0.6 });
gobFrames.push({ dead: 0.6, dx: -1, dy: 7, headDx: -1.0, eyes: "x", mouth: 0.2, legL: 1.2, legR: 1.2 });
gobFrames.push({ dead: 1.0, dx: -1, dy: 10.5, headDx: -1.4, headDy: 1.0, eyes: "x", mouth: 0.1, legL: 1.6, legR: 1.6 });
const gobMeta = makeSheet("goblin", drawGoblin, gobFrames, 5, { lit: R.gobHood[3], shade: R.gobHood[0] });

// --- Mage: idle 4, walk 4, attack 3, hit 2, dead 3 (16 frames, 4 cols)
const mageFrames = [];
for (let i = 0; i < 4; i++) {
  mageFrames.push({ dy: [0, 0.7, 1.0, 0.3][i], orb: [0.1, 0.5, 0.2, 0.0][i], hem: [0, 0.5, 0, -0.5][i] });
}
for (let i = 0; i < 4; i++) {
  const ph = i / 4 * Math.PI * 2;
  mageFrames.push({ dy: -0.8 + Math.sin(ph) * 0.9, hem: Math.sin(ph) * 1.8, orb: 0.3 + 0.2 * Math.sin(ph), staffDy: -1.0 + Math.sin(ph) * 0.8 });
}
mageFrames.push({ dy: -0.5, staffDy: -3.0, orb: 0.9, cast: 0.25, hem: -1.0 });
mageFrames.push({ dx: 1.2, dy: 0.5, staffDy: -4.0, orb: 1.8, cast: 1.0, hem: 1.5 });
mageFrames.push({ dx: 0.5, dy: 0.8, staffDy: -1.0, orb: 0.7, cast: 0.4, hem: 0.5 });
mageFrames.push({ dx: -2.2, dy: -0.6, hoodDx: -1.2, orb: 0.0, flash: 0.5, hem: -1.5 });
mageFrames.push({ dx: -0.8, dy: 0.3, hoodDx: -0.4, orb: 0.15, flash: 0.12, hem: -0.5 });
mageFrames.push({ dead: 0.25, orb: 0.2 });
mageFrames.push({ dead: 0.65, orb: 0.0 });
mageFrames.push({ dead: 1.0, orb: 0.0 });
const mageMeta = makeSheet("mage", drawMage, mageFrames, 4, { lit: R.robe[4], shade: R.robe[0] });

// --- Murcielago: fly 6, attack 2, hit 2, dead 3 (13 frames, 4 cols)
const batFrames = [];
const flaps = [0.95, 0.45, -0.35, -0.95, -0.3, 0.55];
for (let i = 0; i < 6; i++) {
  batFrames.push({ flap: flaps[i], spread: 1.0 - Math.abs(flaps[i]) * 0.12, dy: Math.round([-1.5, -0.5, 0.8, 1.2, 0.4, -0.9][i] * 10) / 10 });
}
batFrames.push({ flap: -0.85, spread: 0.82, dy: 1.5, eyes: "angry", mouth: 1.0, flash: 0 });
batFrames.push({ flap: -1.0, spread: 0.76, dy: 2.2, eyes: "angry", mouth: 1.0, flash: 0 });
batFrames.push({ flap: -0.55, spread: 1.05, dy: -1.0, dx: -1.5, eyes: "closed", mouth: 0.4, flash: 0.55 });
batFrames.push({ flap: -0.2, spread: 1.0, dy: 0.4, dx: -0.8, eyes: "closed", mouth: 0.2, flash: 0.12 });
batFrames.push({ dead: 0.3, flap: -0.4, dy: 3.5, dx: -1, eyes: "x", spread: 0.72 });
batFrames.push({ dead: 0.65, flap: -0.55, dy: 8.0, dx: -1.8, eyes: "x", spread: 0.62 });
batFrames.push({ dead: 1.0, flap: -0.68, dy: 12.5, dx: -2.4, eyes: "x", spread: 0.52 });
const batMeta = makeSheet("bat", drawBat, batFrames, 4, { lit: R.batWing[3], shade: R.batWing[0] });

fs.writeFileSync(path.join(PREVIEW_DIR, "normal_enemies_meta.json"), JSON.stringify({ slime: slimeMeta, goblin: gobMeta, mage: mageMeta, bat: batMeta }, null, 2));
console.log("ENEMIGOS NORMALES OK");

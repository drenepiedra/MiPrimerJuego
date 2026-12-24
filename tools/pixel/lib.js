// Pixel art por piezas, a tamaño nativo: cada pixel se decide aqui y la hoja se
// amplia al guardar (x2, sin suavizar). Las piezas con forma propia (cabezas,
// petos) son rejillas de letras; los miembros y las armas se trazan en la misma
// rejilla con tonos planos. Nada se gira ya dibujado: girar pixeles los rompe.
const P = require("../../.claude/skills/codixel/core/pixel.js");

const LIGHT = [-0.55, -0.83];
const hex = (s) => [parseInt(s.slice(1, 3), 16), parseInt(s.slice(3, 5), 16), parseInt(s.slice(5, 7), 16)];
const lerp = (a, b, t) => a + (b - a) * t;
const add = (a, b) => [a[0] + b[0], a[1] + b[1]];

class Cel {
  constructor(w, h, ox, oy, line) {
    Object.assign(this, { w, h, ox, oy, line });
    this.px = new Array(w * h).fill(null);
    this.solid = new Uint8Array(w * h); // 1 = cuerpo; las estelas y chispas no llevan contorno
    this.part = null;
  }
  // Todo lo dibujado entre begin y end es una pieza: end le pone un trazo
  // oscuro donde pisa a las de debajo, para que se lean separadas.
  begin() { this.part = new Map(); }
  end(sep = this.line) {
    const p = this.part;
    this.part = null;
    if (sep) for (const i of p.keys()) {
      const x = i % this.w, y = (i / this.w) | 0;
      for (const [dx, dy] of [[1, 0], [0, 1], [-1, 0], [0, -1]]) {
        const X = x + dx, Y = y + dy, j = Y * this.w + X;
        if (X >= 0 && Y >= 0 && X < this.w && Y < this.h && !p.has(j) && this.solid[j]) this.px[j] = sep;
      }
    }
    for (const [i, c] of p) { this.px[i] = c; this.solid[i] = 1; }
  }
  set(x, y, c, body = true) {
    x = Math.floor(x + this.ox); y = Math.floor(y + this.oy);
    if (x < 0 || y < 0 || x >= this.w || y >= this.h || !c) return;
    const i = y * this.w + x;
    if (this.part) this.part.set(i, c);
    else { this.px[i] = c; if (body) this.solid[i] = 1; }
  }
  // Recorre los pixeles de una caja en coordenadas del dibujo.
  scan(x0, y0, x1, y1, fn) {
    for (let y = Math.floor(y0); y <= Math.ceil(y1); y++)
      for (let x = Math.floor(x0); x <= Math.ceil(x1); x++) fn(x, y, x + 0.5, y + 0.5);
  }
  // Rejilla de letras. shear desplaza las filas de arriba (inclina sin girar).
  stamp(rows, pal, x, y, { flip = false, shear = 0, sep = this.line } = {}) {
    x = Math.round(x); y = Math.round(y);
    this.begin();
    rows.forEach((row, j) => {
      const off = Math.round(shear * (rows.length - 1 - j) / Math.max(1, rows.length - 1));
      for (let i = 0; i < row.length; i++) {
        const c = pal[row[flip ? row.length - 1 - i : i]];
        if (c) this.set(x + i + off, y + j, c);
      }
    });
    this.end(sep);
  }
  // Miembro: tres tonos planos segun el lado de la luz. pat(largo, lado) puede
  // cambiar el tono: devuelve un color o nada.
  limb(a, b, ra, rb, ramp, { pat = null, sep = this.line, cap = true } = {}) {
    const dx = b[0] - a[0], dy = b[1] - a[1], L = Math.hypot(dx, dy) || 1;
    const u = [dx / L, dy / L], n = [-u[1], u[0]], m = Math.max(ra, rb) + 1;
    const lit = n[0] * LIGHT[0] + n[1] * LIGHT[1];
    this.begin();
    this.scan(Math.min(a[0], b[0]) - m, Math.min(a[1], b[1]) - m, Math.max(a[0], b[0]) + m, Math.max(a[1], b[1]) + m, (x, y, px, py) => {
      const qx = px - a[0], qy = py - a[1];
      const s = qx * u[0] + qy * u[1], v = qx * n[0] + qy * n[1];
      const t = Math.max(0, Math.min(1, s / L)), r = lerp(ra, rb, t);
      const d = cap ? Math.hypot(qx - u[0] * t * L, qy - u[1] * t * L) : (s < 0 || s > L ? 99 : Math.abs(v));
      if (d > r) return;
      const k = (v / r) * lit;
      const c = (pat && pat(s, v / r, k)) || ramp[k > 0.38 ? 2 : k < -0.3 ? 0 : 1];
      this.set(x, y, c);
    });
    this.end(sep);
  }
  // Poligono en el sistema de t = {o, ang, flip}; col(x, y) en ese sistema.
  poly(t, pts, col, { sep = this.line } = {}) {
    const f = frame(t), q = pts.map((p) => f.out(p));
    const xs = q.map((p) => p[0]), ys = q.map((p) => p[1]);
    this.begin();
    this.scan(Math.min(...xs) - 1, Math.min(...ys) - 1, Math.max(...xs) + 1, Math.max(...ys) + 1, (x, y, px, py) => {
      let inside = false;
      for (let i = 0, j = q.length - 1; i < q.length; j = i++)
        if (q[i][1] > py !== q[j][1] > py && px < ((q[j][0] - q[i][0]) * (py - q[i][1])) / (q[j][1] - q[i][1]) + q[i][0]) inside = !inside;
      if (inside) { const l = f.into([px, py]); this.set(x, y, typeof col === "function" ? col(l[0], l[1]) : col); }
    });
    this.end(sep);
  }
  // Linea de un pixel, sin escalones dobles.
  line1(a, b, c, body = true) {
    const n = Math.max(Math.abs(Math.floor(b[0]) - Math.floor(a[0])), Math.abs(Math.floor(b[1]) - Math.floor(a[1]))) || 1;
    for (let i = 0; i <= n; i++) this.set(lerp(Math.floor(a[0]), Math.floor(b[0]), i / n) + 0.5, lerp(Math.floor(a[1]), Math.floor(b[1]), i / n) + 0.5, c, body);
  }
  // Estela de un tajo: media luna de bandas planas, de a0 a a1 (grados).
  arc(o, a0, a1, r, wide, cols) {
    const tot = a1 - a0;
    this.scan(o[0] - r - 1, o[1] - r - 1, o[0] + r + 1, o[1] + r + 1, (x, y, px, py) => {
      const dx = px - o[0], dy = py - o[1], ang = (Math.atan2(dy, dx) * 180) / Math.PI;
      let t = ((ang - a0) * Math.sign(tot)) % 360; if (t < 0) t += 360;
      t /= Math.abs(tot); if (t > 1) return;
      const w = wide * Math.pow(t, 0.8) * Math.sqrt(Math.max(0, 1 - Math.pow(Math.max(0, t - 0.82) / 0.18, 2)));
      const k = (Math.hypot(dx, dy) - (r - w)) / Math.max(w, 0.01);
      if (k < 0 || k > 1) return;
      const i = y + Math.floor(this.oy), j = x + Math.floor(this.ox);
      if (i < 0 || j < 0 || i >= this.h || j >= this.w || this.solid[i * this.w + j]) return;
      this.set(x, y, cols[Math.min(cols.length - 1, Math.floor((0.35 * t + 0.65 * k) * cols.length))], false);
    });
  }
  outline(c = this.line) {
    const src = this.solid.slice();
    for (let y = 0; y < this.h; y++) for (let x = 0; x < this.w; x++) {
      const i = y * this.w + x;
      if (src[i]) continue;
      if ((x && src[i - 1]) || (x < this.w - 1 && src[i + 1]) || (y && src[i - this.w]) || (y < this.h - 1 && src[i + this.w])) { this.px[i] = c; }
    }
  }
  // Se deshace en motas de 2x2 que suben.
  dissolve(k, hot) {
    const src = this.px.slice();
    this.px.fill(null);
    const h = (x, y) => { const s = Math.sin(x * 127.1 + y * 311.7) * 43758.5453; return s - Math.floor(s); };
    for (let y = 0; y < this.h; y++) for (let x = 0; x < this.w; x++) {
      const c = src[y * this.w + x]; if (!c) continue;
      const n = h(x >> 1, y >> 1);
      if (n < k) continue;
      const up = n < k + 0.3 ? Math.round(k * 9 * h(x >> 1, 7)) : 0;
      const Y = y - up; if (Y < 0) continue;
      this.px[Y * this.w + x] = n < k + 0.16 ? hot : c;
    }
  }
}

function frame({ o, ang = 0, flip = false }) {
  const a = (ang * Math.PI) / 180, c = Math.cos(a), s = Math.sin(a), f = flip ? -1 : 1;
  return {
    out: ([x, y]) => [o[0] + x * c - y * f * s, o[1] + x * s + y * f * c],
    into: ([x, y]) => { const dx = x - o[0], dy = y - o[1]; return [dx * c + dy * s, (-dx * s + dy * c) * f]; },
  };
}

// Codo o rodilla entre a y b; side elige a que lado dobla.
function joint(a, b, l1, l2, side) {
  const d = Math.max(Math.abs(l1 - l2) + 0.1, Math.min(l1 + l2 - 0.1, Math.hypot(b[0] - a[0], b[1] - a[1])));
  const x = (l1 * l1 - l2 * l2 + d * d) / (2 * d), y = Math.sqrt(Math.max(0, l1 * l1 - x * x)) * side;
  const D = Math.hypot(b[0] - a[0], b[1] - a[1]) || 1, u = [(b[0] - a[0]) / D, (b[1] - a[1]) / D];
  return [a[0] + u[0] * x - u[1] * y, a[1] + u[1] * x + u[0] * y];
}
const reach = (a, b, l) => { const d = Math.hypot(b[0] - a[0], b[1] - a[1]); return d <= l ? b : [a[0] + ((b[0] - a[0]) * l) / d, a[1] + ((b[1] - a[1]) * l) / d]; };

// Paso de un pie (u = 0..1): medio ciclo apoyado, medio en el aire.
function step(u, long, high) {
  u = ((u % 1) + 1) % 1;
  if (u < 0.5) return [lerp(long, -long, u * 2), 0];
  const k = (u - 0.5) * 2;
  return [lerp(-long, long, k * k * (3 - 2 * k)), -high * Math.sin(Math.PI * k)];
}

// Pinta cada pose y guarda la hoja, ampliada `scale` veces.
function sheet(file, poses, cols, make, draw, scale = 2) {
  const cels = poses.map((p) => { const c = make(); draw(c, p); return c; });
  const { w, h } = cels[0], rows = Math.ceil(cels.length / cols);
  const buf = new P.Buf(w * cols * scale, h * rows * scale);
  cels.forEach((c, i) => c.px.forEach((col, j) => {
    if (!col) return;
    const x = ((i % cols) * w + (j % w)) * scale, y = (((i / cols) | 0) * h + ((j / w) | 0)) * scale;
    buf.rect(x, y, x + scale, y + scale, col);
  }));
  P.save(buf, file);
  const used = new Set(); cels.forEach((c) => c.px.forEach((q) => q && used.add(q.join())));
  console.log(file.split("/").pop(), cels.length, "fotogramas de", w + "x" + h, "a x" + scale + ",", used.size, "colores");
}

module.exports = { Cel, hex, lerp, add, frame, joint, reach, step, sheet };

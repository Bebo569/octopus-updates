// 2D overlay: captions, message cards, game UI. Drawn with the browser's own Arabic shaping (RTL, joined letters).
import { clamp, lerp, ease, easeOut, back, hash, noise, ss } from './core.js';
export const AR = /[\u0600-\u06ff]/;
let g; export const setCtx = c => { g = c; };
export function rr(x, y, w, h, r, fill, stroke, lw = 2) { g.beginPath(); g.roundRect(x, y, w, h, r); if (fill) { g.fillStyle = fill; g.fill(); } if (stroke) { g.strokeStyle = stroke; g.lineWidth = lw; g.stroke(); } }
export function txt(s, x, y, px, o = {}) { g.font = `${o.w || 700} ${px}px Cairo`; g.direction = o.dir || (AR.test(s) ? 'rtl' : 'ltr'); g.textAlign = o.a || 'center'; g.textBaseline = 'middle'; g.lineJoin = 'round'; if (o.stroke) { g.strokeStyle = o.sc || '#000'; g.lineWidth = o.stroke; g.strokeText(s, x, y); } g.fillStyle = o.c || '#fff'; g.fillText(s, x, y); return g.measureText(s).width; }
export const width = (s, px, w = 700) => { g.font = `${w} ${px}px Cairo`; return g.measureText(s).width; };
const shadow = (b, c = 'rgba(0,0,0,.6)', y = 0) => { g.shadowBlur = b; g.shadowColor = c; g.shadowOffsetY = y; };

export function chunks(text, max = 46) {
  const parts = text.split(/(?<=[،.؟!…])\s+/), out = [];
  for (const p of parts) { const ws = p.split(' '); let cur = ''; const n = Math.ceil(p.length / max), lim = p.length / n + 4; for (const w of ws) { if (cur && (cur + ' ' + w).length > lim) { out.push(cur); cur = w; } else cur = cur ? cur + ' ' + w : w; } if (cur) out.push(cur); }
  const m = []; for (const c of out) { if (m.length && (m[m.length - 1] + ' ' + c).length <= max * .8) m[m.length - 1] += ' ' + c; else m.push(c); } return m;
}
export function caption(it, sp, t) {
  const cs = it.chunks ||= chunks(it.text); if (it.words && !it.cuts) { let n = 0; it.cuts = cs.map((c, i) => { const w = it.words[Math.min(n, it.words.length - 1)]; n += c.split(' ').length; return i ? w - .05 : it.s; }); } const tot = cs.reduce((a, c) => a + c.length + 4, 0); let s = it.s, k = 0;
  if (it.cuts) { while (k < cs.length - 1 && t >= it.cuts[k + 1]) k++; s = it.cuts[k]; }
  else for (; k < cs.length; k++) { const d = (cs[k].length + 4) / tot * (it.e - it.s); if (t < s + d || k === cs.length - 1) break; s += d; }
  const a = ease((t - s) / .16), y = 952 + (1 - a) * 16; g.save(); g.globalAlpha = a; const px = 54, w = width(cs[k], px, 700);
  shadow(26, 'rgba(0,0,0,.85)'); rr(960 - w / 2 - 38, y - 48, w + 76, 96, 26, 'rgba(6,8,16,.58)'); shadow(0);
  txt(cs[k], 960, y + 3, px, { stroke: 9, sc: 'rgba(0,0,0,.9)' });
  if (sp.name) { const nw = width(sp.name, 34, 900) + 44; rr(960 - nw / 2, y - 96, nw, 50, 25, sp.color); txt(sp.name, 960, y - 69, 34, { w: 900, c: '#0b0d14' }); }
  g.restore();
}

// Big glitching message in the middle of the frame
export function bigMsg(s, t, k, o = {}) {
  const c = document.createElement('canvas'); const px = o.px || 128; c.width = 1920; c.height = 360; const G = g; setCtx(c.getContext('2d'));
  shadow(40, o.glow || 'rgba(255,30,30,.9)'); txt(s, 960, 185, px, { w: 900, c: o.c || '#fff' }); shadow(0); txt(s, 960, 185, px, { w: 900, c: o.c || '#fff' });
  const tint = col => { const q = document.createElement('canvas'); q.width = 1920; q.height = 360; const z = q.getContext('2d'); z.drawImage(c, 0, 0); z.globalCompositeOperation = 'source-in'; z.fillStyle = col; z.fillRect(0, 0, 1920, 360); return q; };
  setCtx(G); const F = Math.floor(t * 24), burst = o.burst ?? 0, j = burst + (hash(F) > .82 ? .5 : 0), y0 = (o.y || 470) - 180, z = lerp(1.18, 1, easeOut(k / .25)) + (o.grow || 0) * k; g.save(); g.globalAlpha = clamp(k / .08) * (o.alpha ?? 1); g.translate(960, y0 + 180); g.scale(z, z); g.translate(-960, -180);
  if (o.band !== false) { const gr = g.createLinearGradient(0, 0, 0, 360); gr.addColorStop(0, 'rgba(0,0,0,0)'); gr.addColorStop(.5, 'rgba(0,0,0,.62)'); gr.addColorStop(1, 'rgba(0,0,0,0)'); g.fillStyle = gr; g.fillRect(-400, 0, 2720, 360); }
  const d = 5 + j * 26; g.globalCompositeOperation = 'screen'; g.drawImage(tint('#ff1f3a'), -d, 0); g.drawImage(tint('#18d8ff'), d, 0); g.globalCompositeOperation = 'source-over';
  for (let i = 0; i < 18; i++) { const h = 20, dx = hash(F * 3 + i) < j * .45 ? (hash(F + i * 7) - .5) * 180 * j : 0; g.drawImage(c, 0, i * h, 1920, h, dx, i * h, 1920, h); } g.restore();
}

export function vignetteLetterbox(h) { g.fillStyle = '#000'; g.fillRect(0, 0, 1920, h); g.fillRect(0, 1080 - h, 1920, h); }

export function avatar(img, x, y, r, col = '#2a3350') { g.save(); g.beginPath(); g.arc(x, y, r, 0, 7); g.fillStyle = col; g.fill(); g.clip(); if (img) g.drawImage(img, x - r, y - r, 2 * r, 2 * r); g.restore(); }

export function toast(k, t, { title, body, img, col = '#5cc4ff', y = 90, bad = 0 }) { // slide-in notification
  const a = back(k / .45); if (k < 0) return; g.save(); g.globalAlpha = clamp(k / .15); const w = 860, h = 178, x = 960 - w / 2 + (bad && hash(Math.floor(t * 20)) > .75 ? (hash(t) - .5) * 40 : 0), Y = lerp(-200, y, a); shadow(50, 'rgba(0,0,0,.7)', 14); rr(x, Y, w, h, 30, 'rgba(18,22,36,.95)'); shadow(0); rr(x, Y, w, h, 30, null, col, 3);
  avatar(img, x + w - 98, Y + h / 2, 60); txt(title, x + w - 186, Y + 58, 40, { a: 'right', w: 900, c: col, dir: 'rtl' }); txt(body, x + w - 186, Y + 118, 40, { a: 'right', dir: 'rtl' }); const p = .5 + .5 * Math.sin(t * 6); g.globalAlpha *= .5 + .5 * p; g.beginPath(); g.arc(x + 48, Y + h / 2, 13, 0, 7); g.fillStyle = col; g.fill(); g.restore();
}

export function serverCard(x, y, w, k, t, press = 0, o = {}) { // server invite; scalable
  const s = w / 1000, h = 560; g.save(); g.translate(x, y); g.scale(s, s); g.globalAlpha = clamp(k / .2); const z = lerp(.86, 1, back(k / .4)); g.translate(500, h / 2); g.scale(z, z); g.translate(-500, -h / 2); shadow(70, 'rgba(0,0,0,.75)', 20); rr(0, 0, 1000, h, 36, '#12151f'); shadow(0); rr(0, 0, 1000, h, 36, null, '#39415e', 3);
  const gr = g.createLinearGradient(0, 0, 1000, 230); gr.addColorStop(0, '#1b0508'); gr.addColorStop(.5, '#3a0a10'); gr.addColorStop(1, '#0a0a12'); g.save(); g.beginPath(); g.roundRect(20, 20, 960, 220, 24); g.clip(); g.fillStyle = gr; g.fillRect(0, 0, 1000, 260); for (let i = 0; i < 26; i++) { g.fillStyle = `rgba(255,60,60,${hash(i + Math.floor(t * 12)) * .13})`; g.fillRect(0, hash(i * 3 + Math.floor(t * 12)) * 240, 1000, 3); } g.restore();
  txt('LAST PLAYER', 500, 134, 96, { w: 900, c: '#ff5a5a' }); txt('خادم خاص', 948, 292, 38, { a: 'right', c: '#8d97b8' }); txt('اللاعبون المتصلون: 1 من 100', 948, 350, 46, { a: 'right', w: 900 }); g.fillStyle = '#ff4a4a'; g.beginPath(); g.arc(70, 322, 16 * (1 + .2 * Math.sin(t * 6)), 0, 7); g.fill();
  const q = 1 - press * .05; g.save(); g.translate(500, 470); g.scale(q, q); shadow(30, `rgba(60,220,120,${.3 + .3 * Math.sin(t * 5)})`); rr(-440, -52, 880, 104, 26, press ? '#1f9c50' : '#2bd06c'); shadow(0); txt('دخول', 0, 4, 58, { w: 900, c: '#04160a' }); g.restore();
  if (o.cursor) { const [cx, cy] = o.cursor; g.save(); g.translate(cx, cy); g.scale(2.1, 2.1); g.beginPath(); for (const [i, p] of [[0, 0], [0, 26], [6, 20], [11, 31], [16, 29], [11, 18], [20, 18]].entries()) i ? g.lineTo(...p) : g.moveTo(...p); g.closePath(); g.fillStyle = '#fff'; g.fill(); g.strokeStyle = '#000'; g.lineWidth = 2; g.stroke(); g.restore(); } g.restore();
}

export function playerList(k, t, imgs, hot, x = 1130, y = 150) {
  const a = easeOut(k / .45); g.save(); g.globalAlpha = a; g.translate((1 - a) * 260, 0); const w = 660; shadow(60, 'rgba(0,0,0,.7)'); rr(x, y, w, 556, 32, 'rgba(12,15,26,.92)'); shadow(0); rr(x, y, w, 556, 32, null, '#3a4568', 3); txt('قائمة اللاعبين', x + w - 44, y + 62, 46, { a: 'right', w: 900 }); txt(hot > 0 ? '3' : '2', x + 60, y + 62, 46, { w: 900, c: hot > 0 ? '#ff5a5a' : '#8fd0ff' }); rr(x + 34, y + 112, w - 68, 3, 1, '#2c3452');
  [['كريم', imgs[0], '#5cc4ff'], ['يوسف', imgs[1], '#ffb347']].forEach(([n, im, c], i) => { const yy = y + 186 + i * 124; rr(x + 28, yy - 52, w - 56, 104, 22, 'rgba(255,255,255,.05)'); avatar(im, x + w - 92, yy, 42); txt(n, x + w - 158, yy + 2, 44, { a: 'right', c }); });
  if (hot > 0) { const b = easeOut(hot / .3), yy = y + 434, j = hash(Math.floor(t * 18)) > .7 ? (hash(t * 3) - .5) * 26 : 0; g.globalAlpha = a * b; rr(x + 28 + j, yy - 52, w - 56, 104, 22, `rgba(255,30,40,${.2 + .14 * Math.sin(t * 8)})`, '#ff3a3a', 4); avatar(null, x + w - 92 + j, yy, 42, '#020203'); txt('UNKNOWN', x + w - 158 + j, yy + 2, 46, { a: 'right', w: 900, c: '#ff5a5a' }); } g.restore();
}

export function minimap(k, t, x = 130, y = 150) {
  const a = easeOut(k / .4), R = 210, cx = x + R, cy = y + R; g.save(); g.globalAlpha = a; shadow(50, 'rgba(0,0,0,.7)'); g.beginPath(); g.arc(cx, cy, R, 0, 7); g.fillStyle = 'rgba(10,16,28,.94)'; g.fill(); shadow(0); g.save(); g.clip(); g.fillStyle = '#26324c'; g.fillRect(cx - 46, y, 92, 420); g.fillRect(x, cy - 130, 420, 60); g.fillStyle = '#1a2338'; for (const [q, w, v, h] of [[0, 150, 0, 70], [0, 150, 160, 130], [0, 150, 310, 110], [270, 150, 0, 70], [270, 150, 160, 120], [270, 150, 300, 120]]) g.fillRect(x + q, y + v, w, h); const sw = (t * 1.6) % 6.283; g.beginPath(); g.moveTo(cx, cy); g.arc(cx, cy, R, sw, sw + .7); g.fillStyle = 'rgba(90,200,255,.16)'; g.fill(); g.restore(); g.beginPath(); g.arc(cx, cy, R, 0, 7); g.strokeStyle = '#4a5c8c'; g.lineWidth = 6; g.stroke();
  const dot = (dx, dy, c, r = 17) => { g.beginPath(); g.arc(cx + dx, cy + dy, r, 0, 7); g.fillStyle = c; g.fill(); g.strokeStyle = '#fff'; g.lineWidth = 4; g.stroke(); }; dot(-26, 10, '#5cc4ff'); dot(26, 10, '#ffb347'); const p = (t * 1.5) % 1; g.beginPath(); g.arc(cx, cy + 58, 20 + p * 60, 0, 7); g.strokeStyle = `rgba(255,50,50,${1 - p})`; g.lineWidth = 6; g.stroke(); dot(0, 58, '#ff2a2a', 19); txt('UNKNOWN', cx, cy + 112, 34, { w: 900, c: '#ff6a6a', stroke: 7 }); g.restore();
}

export function exitMenu(k, t, presses, fail) {
  const a = easeOut(k / .3); g.save(); g.globalAlpha = a; g.fillStyle = 'rgba(0,0,0,.45)'; g.fillRect(0, 0, 1920, 1080); g.translate(360, 0); const j = fail ? (hash(Math.floor(t * 24)) - .5) * 34 * fail : 0; g.translate(j, 0); shadow(70, 'rgba(0,0,0,.8)'); rr(560, 250, 800, 440, 38, 'rgba(16,19,30,.96)', fail > .2 ? '#ff3a3a' : '#3a4568', 4); shadow(0); txt('هل تريد مغادرة اللعبة؟', 960, 350, 56, { w: 900 }); const q = 1 - .08 * fail; g.save(); g.translate(960, 486); g.scale(q, q); rr(-300, -58, 600, 116, 28, fail > .2 ? '#a01820' : '#e0353f'); txt('خروج', 0, 4, 58, { w: 900 }); g.restore(); if (presses > 0) txt('تعذر الخروج من الخادم', 960, 616, 42, { c: '#ff6a6a' }); g.restore();
}

export function dm(x, y, w, k, t, imgs, typed) { // chat window; w sets the scale
  const s = w / 1100, H = 620; g.save(); g.translate(x, y); g.scale(s, s); g.globalAlpha = clamp(k / .2); shadow(60, 'rgba(0,0,0,.7)'); rr(0, 0, 1100, H, 36, '#10141f'); shadow(0); rr(0, 0, 1100, H, 36, null, '#333d5c', 3); rr(0, 0, 1100, 132, [36, 36, 0, 0], '#1a2032'); avatar(imgs[1], 1020, 66, 46); txt('يوسف', 950, 48, 46, { a: 'right', w: 900 }); g.fillStyle = '#35d07a'; g.beginPath(); g.arc(938, 98, 9, 0, 7); g.fill(); txt('متصل الآن', 916, 96, 30, { a: 'right', c: '#7be38b' }); txt('03:27', 90, 66, 38, { c: '#8d97b8' });
  const L = ['صباح الخير يا كريم.', 'آسف، لم ألعب معك الليلة.', 'كنت نائمًا طوال الوقت.']; L.forEach((l, i) => { const q = typed - i; if (q <= 0) { if (q > -1 && q <= 0 && typed >= 0) { const yy = 214 + i * 132; rr(880, yy - 40, 150, 80, 34, '#26304a'); for (let d = 0; d < 3; d++) { g.beginPath(); g.arc(918 + d * 36, yy - 8 * Math.max(0, Math.sin(t * 9 - d)), 9, 0, 7); g.fillStyle = '#9fb0d8'; g.fill(); } } return; } const b = back(q / .3), ww = width(l, 50, 700) + 80, yy = 214 + i * 132; g.save(); g.translate(1040, yy); g.scale(b, b); rr(-ww, -52, ww, 104, 34, '#2b5bd0'); txt(l, -40, 4, 50, { a: 'right' }); g.restore(); }); g.restore();
}

export function friendReq(x, y, w, k, t, img, o = {}) {
  const s = w / 1000; g.save(); g.translate(x, y); g.scale(s, s); g.globalAlpha = clamp(k / .15); const F = Math.floor(t * 20), j = hash(F) > .8 ? (hash(F + 3) - .5) * 30 : 0; g.translate(j, 0); shadow(80, 'rgba(255,20,30,.4)'); rr(0, 0, 1000, 560, 38, '#130d13'); shadow(0); rr(0, 0, 1000, 560, 38, null, '#8a2230', 4); txt('طلب صداقة جديد', 944, 74, 50, { a: 'right', w: 900, c: '#ff7a7a' }); avatar(o.hide ? null : img, 790, 280, 140, '#050507'); g.beginPath(); g.arc(790, 280, 142, 0, 7); g.strokeStyle = '#ff3a48'; g.lineWidth = 7; g.stroke(); if (o.hide) txt('؟', 790, 282, 130, { w: 900, c: '#ff3a48' }); txt('LAST_PLAYER', 320, 236, 76, { w: 900 }); txt('يريد أن يصبح صديقك', 320, 322, 42, { c: '#b7a7ad' }); rr(520, 454, 430, 82, 22, '#2bd06c'); txt('قبول', 735, 498, 44, { w: 900, c: '#04160a' }); rr(50, 454, 430, 82, 22, '#3a2a30'); txt('رفض', 265, 498, 44, { w: 900 }); g.restore();
}

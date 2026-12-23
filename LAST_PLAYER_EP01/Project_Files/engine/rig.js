// R6-proportioned blocky rigs: Torso 2x2x1, limbs 1x2x1, six moving parts on R6 joint pivots.
import * as THREE from 'three';
import { RoundedBoxGeometry } from './vendor/addons/geometries/RoundedBoxGeometry.js';
import { clamp, lerp, noise, hash } from './core.js';

const S = Math.sin;
function mat(color, rough = .62) { return new THREE.MeshStandardMaterial({ color, roughness: rough }); }
function part(w, h, d, m, name) { const x = new THREE.Mesh(new RoundedBoxGeometry(w, h, d, 2, .07), m); x.castShadow = x.receiveShadow = true; x.name = name; return x; }

function headGeo() { // rounded cylinder
  const p = [], R = .62, H = .6, b = .17; p.push(new THREE.Vector2(0, -H));
  for (let i = 0; i <= 5; i++) { const a = i / 5 * Math.PI / 2; p.push(new THREE.Vector2(R - b + S(a) * b, -H + b - Math.cos(a) * b)); }
  for (let i = 0; i <= 5; i++) { const a = i / 5 * Math.PI / 2; p.push(new THREE.Vector2(R - b + Math.cos(a) * b, H - b + S(a) * b)); }
  p.push(new THREE.Vector2(0, H)); return new THREE.LatheGeometry(p, 40);
}

const faceCache = {};
export function faceTex(style, expr, mouth, blink) {
  const key = [style, expr, mouth, blink].join(); if (faceCache[key]) return faceCache[key];
  const c = document.createElement('canvas'); c.width = 512; c.height = 512; const g = c.getContext('2d'); g.lineCap = 'round'; g.lineJoin = 'round';
  const ink = '#17120f', ex = style === 'yousef' ? 92 : 86, ey = 222;
  for (const s of [-1, 1]) {
    const x = 256 + s * ex; g.save(); g.translate(x, ey);
    if (blink) { g.strokeStyle = ink; g.lineWidth = 13; g.beginPath(); g.arc(0, -8, 32, .2 * Math.PI, .8 * Math.PI); g.stroke(); }
    else if (expr === 'cold') { g.fillStyle = ink; g.beginPath(); g.ellipse(0, 4, 26, 30, 0, 0, 7); g.fill(); g.clearRect(-50, -44, 100, 28); g.strokeStyle = ink; g.lineWidth = 9; g.beginPath(); g.moveTo(-34, -16); g.lineTo(34, -16); g.stroke(); }
    else if (expr === 'scared') { g.fillStyle = '#fff'; g.strokeStyle = ink; g.lineWidth = 8; g.beginPath(); g.ellipse(0, 0, 41, 49, 0, 0, 7); g.fill(); g.stroke(); g.fillStyle = ink; g.beginPath(); g.arc(0, 3, 17, 0, 7); g.fill(); g.fillStyle = '#fff'; g.beginPath(); g.arc(6, -4, 6, 0, 7); g.fill(); }
    else { g.fillStyle = ink; g.beginPath(); g.ellipse(0, 0, 25, 38, 0, 0, 7); g.fill(); g.fillStyle = '#fff'; g.beginPath(); g.arc(8, -14, 9, 0, 7); g.fill(); }
    g.strokeStyle = style === 'yousef' ? '#3a2213' : '#120d0a'; g.lineWidth = 15; g.beginPath();
    const up = expr === 'scared' ? -80 : expr === 'cold' ? -40 : -68, tilt = expr === 'scared' ? 13 : expr === 'sad' ? 14 : expr === 'cold' ? -5 : -2;
    g.moveTo(-34 * s, up - tilt * 1.0 + (expr === 'scared' ? 0 : 0)); g.quadraticCurveTo(0, up - 9, 34 * s, up + tilt); g.stroke(); g.restore();
  }
  const my = 340; g.strokeStyle = ink; g.lineWidth = 12;
  if (mouth > 0) { const w = [0, 34, 42][mouth], h = [0, 17, 36][mouth]; g.fillStyle = '#4a1218'; g.beginPath(); g.ellipse(256, my, w, h, 0, 0, 7); g.fill(); g.stroke(); if (mouth > 1) { g.fillStyle = '#e2707a'; g.beginPath(); g.ellipse(256, my + 20, 24, 12, 0, 0, 7); g.fill(); } }
  else { g.beginPath(); if (expr === 'smile') g.arc(256, my - 48, 68, .22 * Math.PI, .78 * Math.PI); else if (expr === 'scared') { g.moveTo(216, my + 6); g.quadraticCurveTo(236, my - 14, 256, my + 2); g.quadraticCurveTo(276, my + 16, 296, my - 2); } else if (expr === 'sad') g.arc(256, my + 50, 56, 1.26 * Math.PI, 1.74 * Math.PI); else { g.moveTo(222, my); g.lineTo(290, my); } g.stroke(); }
  const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 4; return faceCache[key] = t;
}

function decal(txt, w, h) { const c = document.createElement('canvas'); c.width = c.height = 256; txt(c.getContext('2d')); const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 4; const m = new THREE.Mesh(new THREE.PlaneGeometry(w, h), new THREE.MeshStandardMaterial({ map: t, transparent: true, roughness: .7, polygonOffset: true, polygonOffsetFactor: -2 })); m.receiveShadow = true; return m; }

const LOOK = {
  karim: { skin: 0xd9a066, shirt: 0x2f6fd0, sleeve: 0x2f6fd0, pants: 0x2a3346, shoe: 0xe9edf2, hair: 0x1c1512 },
  yousef: { skin: 0xe8b98a, shirt: 0xd9601f, sleeve: 0xf0e6d2, pants: 0x5a4632, shoe: 0x3a2a20, hair: 0x5b3218 },
  unknown: { skin: 0x030304, shirt: 0x060608, sleeve: 0x060608, pants: 0x040405, shoe: 0x020203, hair: 0x050506 }
};

export class Rig {
  constructor(kind) {
    this.kind = kind; const L = LOOK[kind], g = this.group = new THREE.Group(); g.name = kind;
    const rough = kind === 'unknown' ? .58 : .62; const M = c => mat(c, rough);
    this.hip = new THREE.Group(); g.add(this.hip);
    this.torso = new THREE.Group(); this.torso.position.y = 2; this.hip.add(this.torso);
    const tb = part(2, 2, 1, M(L.shirt), 'Torso'); tb.position.y = 1; this.torso.add(tb);
    this.head = new THREE.Group(); this.head.position.y = 2; this.torso.add(this.head);
    const hd = new THREE.Mesh(headGeo(), M(L.skin)); hd.position.y = .6; hd.castShadow = hd.receiveShadow = true; hd.name = 'Head'; this.head.add(hd);
    const limb = (x, y, col, tipCol, name, arm) => { const j = new THREE.Group(); j.position.set(x, y, 0); (arm ? this.torso : this.hip).add(j);
      const up = part(1, 1.6, 1, M(col), name); up.position.y = arm ? -.3 : -.8; j.add(up); const tip = part(arm ? 1 : 1.02, arm ? .45 : .5, arm ? 1 : 1.04, M(tipCol), name + 'Tip'); tip.position.y = arm ? -1.27 : -1.76; j.add(tip); return j; };
    this.armL = limb(1.5, 1.5, L.sleeve, L.skin, 'LeftArm', true); this.armR = limb(-1.5, 1.5, L.sleeve, L.skin, 'RightArm', true);
    this.legL = limb(.5, 2, L.pants, L.shoe, 'LeftLeg', false); this.legR = limb(-.5, 2, L.pants, L.shoe, 'RightLeg', false);
    const hair = (w, h, d, x, y, z, rx = 0, rz = 0, c = L.hair) => { const m = part(w, h, d, M(c), 'Hair'); m.position.set(x, y, z); m.rotation.set(rx, 0, rz); this.head.add(m); return m; };
    if (kind !== 'unknown') { // curved face decal
      const fg = new THREE.CylinderGeometry(.632, .632, 1.05, 24, 1, true, -.86, 1.72);
      this.face = new THREE.Mesh(fg, new THREE.MeshStandardMaterial({ map: faceTex(kind, 'smile', 0, 0), transparent: true, roughness: .7 })); this.face.position.y = .62; this.face.name = 'Face'; this.head.add(this.face);
    }
    if (kind === 'karim') {
      hair(1.36, .34, 1.36, 0, 1.2, -.03); hair(1.4, .8, .45, 0, .85, -.5); hair(.22, .5, .95, .62, .98, -.18); hair(.22, .5, .95, -.62, .98, -.18);
      hair(.42, .32, .42, -.38, 1.2, .52, .35, .2); hair(.42, .36, .42, .02, 1.24, .56, .4, -.1); hair(.42, .3, .42, .42, 1.2, .5, .3, -.3);
      const hood = part(1.5, .5, .55, M(0x255aa8), 'Hood'); hood.position.set(0, 1.92, -.55); this.torso.add(hood);
      const pk = part(1.3, .62, .14, M(0x285fb3), 'Pocket'); pk.position.set(0, .45, .5); this.torso.add(pk);
      const d = decal(c => { c.fillStyle = '#fff'; c.strokeStyle = '#fff'; c.lineWidth = 9; for (const x of [100, 156]) { c.beginPath(); c.moveTo(x, 0); c.lineTo(x + (x < 128 ? -4 : 4), 92); c.stroke(); } c.fillRect(50, 116, 156, 14); }, 1.6, 1.6); d.position.set(0, 1.18, .515); this.torso.add(d);
    } else if (kind === 'yousef') {
      hair(1.42, .5, 1.42, 0, 1.18, 0, 0, 0, 0x2f7d4f); hair(1.0, .1, .7, 0, .98, .85, .08, 0, 0x276a43); // cap
      hair(1.36, .5, .4, 0, .72, -.52); hair(.18, .42, .7, .63, .78, -.2); hair(.18, .42, .7, -.63, .78, -.2);
      for (const x of [-.55, .55]) { const j = part(.8, 1.95, 1.08, M(0xd9601f), 'Vest'); j.position.set(x * 1.15, 1.02, 0); this.torso.add(j); }
      tb.material = M(0xf0e6d2); const bp = part(1.5, 1.6, .7, M(0x3d4f73), 'Backpack'); bp.position.set(0, 1.05, -.86); this.torso.add(bp);
      const bp2 = part(1.1, .7, .2, M(0x506693), 'BackpackPocket'); bp2.position.set(0, .7, -1.26); this.torso.add(bp2);
    } else {
      hair(1.44, .16, 1.44, 0, 1.12, 0); hair(1.12, .62, 1.12, 0, 1.4, 0); hair(1.9, .1, 1.9, 0, 1.06, 0); // brimmed hat
      const coat = part(2.12, .9, 1.14, M(L.shirt), 'Coat'); coat.position.set(0, -.1, 0); this.torso.add(coat);
    }
    this.shadow = null; this.mats = []; g.traverse(o => { if (o.material) this.mats.push(o.material); });
  }
  // All values are absolute so that any frame can be rendered on its own.
  pose(p = {}, t = 0) {
    const seed = this.kind.length, g = this.group; g.visible = p.visible ?? true;
    g.position.set(p.x || 0, p.y || 0, p.z || 0); g.rotation.set(0, p.ry || 0, 0);
    const w = p.walk || 0, ph = p.phase ?? t * 7, run = p.run || 0, amp = w * lerp(.62, 1.05, run);
    const br = S(t * 1.9 + seed) * .012 * (p.still ? .3 : 1);
    this.hip.position.y = Math.abs(S(ph)) * w * lerp(.1, .22, run) + (p.sit ? -.55 * 0 : 0);
    this.hip.rotation.set(0, 0, p.lean || 0);
    this.torso.rotation.set((p.bend || 0) + run * .22 * w + br, (p.twist || 0) + S(ph) * .1 * w, S(t * .7 + seed) * .012);
    const nod = p.talk ? noise(t * 3.1, seed) * .07 * p.talk : 0;
    this.head.rotation.set((p.hx || 0) + nod - run * .15 * w, (p.hy || 0) + noise(t * .35, seed + 3) * .06 * (p.still ? .2 : 1), (p.hz || 0) + (p.talk ? noise(t * 2.2, seed + 8) * .05 * p.talk : 0));
    const sw = S(ph) * amp;
    const aL = p.armL || [0, 0], aR = p.armR || [0, 0], g1 = p.talk ? p.talk * (.5 + .5 * noise(t * 1.7, seed + 5)) : 0, g2 = p.talk ? p.talk * (.5 + .5 * noise(t * 1.5, seed + 15)) : 0;
    const gest = p.gesture ?? 1;
    this.armL.rotation.set(sw - (aL[0] || 0) - g1 * .75 * gest, 0, .05 + br + (aL[1] || 0) + g1 * .12 * gest);
    this.armR.rotation.set(-sw - (aR[0] || 0) - g2 * .95 * gest, 0, -.05 - br - (aR[1] || 0) - g2 * .12 * gest);
    if (p.sit) { this.legL.rotation.set(-1.5, 0, .04); this.legR.rotation.set(-1.5, 0, -.04); } else { this.legL.rotation.set(-sw, 0, 0); this.legR.rotation.set(sw, 0, 0); }
    if (p.tremble) { const q = p.tremble * .02; g.position.x += noise(t * 26, 1) * q; this.head.rotation.z += noise(t * 24, 2) * q * 1.6; }
    if (this.face) { const bl = p.blink ?? (hash(Math.floor(t / 2.7) + seed * 7) * 2.3 + .15); const inb = (t % 2.7); const blink = (p.expr !== 'cold' && Math.abs(inb - bl) < .07) ? 1 : 0; const mo = p.mouth || 0;
      this.face.material.map = faceTex(this.kind, p.expr || 'neutral', mo > .62 ? 2 : mo > .2 ? 1 : 0, blink); }
  }
}

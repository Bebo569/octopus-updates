// The cinematic environments. 1 unit = 1 stud. Characters are 5.2 units tall.
import * as THREE from 'three';
import { Builder, emissiveBox, lightCone, blob, rain, dust, sign, screen, rng, hash, noise, clamp, lerp, ss } from './core.js';

const P = Math.PI;
function light(scene, type, color, i, pos, o = {}) {
  const l = type === 'spot' ? new THREE.SpotLight(color, i, o.dist || 0, o.angle || .7, o.pen ?? .7, o.decay ?? 2) : type === 'dir' ? new THREE.DirectionalLight(color, i) : new THREE.PointLight(color, i, o.dist || 0, o.decay ?? 2);
  l.position.set(...pos); if (o.to) { l.target.position.set(...o.to); scene.add(l.target); }
  if (o.shadow) { l.castShadow = true; l.shadow.mapSize.set(o.shadow, o.shadow); l.shadow.bias = o.bias ?? -.0006; l.shadow.normalBias = .03; l.shadow.radius = 3; const c = l.shadow.camera; c.near = .5; c.far = o.far || 80; if (type === 'dir') { const e = o.ext || 26; c.left = -e; c.right = e; c.top = e; c.bottom = -e; } }
  l.userData.i = i; scene.add(l); return l;
}
function base(name, fogColor, fogDensity, hemi) {
  const s = new THREE.Scene(); s.name = name; s.background = new THREE.Color(fogColor); s.fog = new THREE.FogExp2(fogColor, fogDensity);
  s.add(new THREE.HemisphereLight(...hemi)); return s;
}
const put = (s, m, x, y, z, ry = 0, rx) => { m.position.set(x, y, z); if (rx !== undefined) m.rotation.x = rx; m.rotation.y = ry; s.add(m); return m; };

// ---------------------------------------------------------------- 1 + 5: gaming room
export function room(variant) {
  const final = variant === 'final';
  const s = base(final ? 'room_final' : 'gaming_room', 0x05070d, .008, final ? [0x5f8ad0, 0x262c44, 1.35] : [0x7a80c4, 0x3a2a40, 1.35]);
  const b = new Builder(s.name), W = 0x3b4266, r = rng(3);
  b.box(24, .5, 22, 0, -.5, 0, 0x8a5f3c, { kind: 'wood', rough: .5 });
  b.box(24, .5, 22, 0, 12, 0, 0x2b2f45);
  b.box(24, 12, .5, 0, 0, -11, W, { kind: 'plain' }).box(24, 12, .5, 0, 0, 11, W);
  b.box(.5, 12, 22, 12, 0, 0, W);
  b.box(.5, 4, 22, -12, 0, 0, W, { grad: 1 }).box(.5, 2, 22, -12, 10, 0, W, { grad: 1 }).box(.5, 6, 7, -12, 4, -7.5, W, { grad: 1 }).box(.5, 6, 9, -12, 4, 6.5, W, { grad: 1 }); // window hole z -4..2
  b.box(.5, .3, 6.4, -11.7, 3.8, -1, 0xd8dbe6).box(.5, .3, 6.4, -11.7, 10, -1, 0xd8dbe6).box(.35, 6, .22, -11.8, 4, -1, 0xd8dbe6).box(.35, .2, 6, -11.8, 7, -1, 0xd8dbe6).box(.5, 6.4, .3, -11.7, 3.9, -4.1, 0xd8dbe6).box(.5, 6.4, .3, -11.7, 3.9, 2.1, 0xd8dbe6);
  for (const z of [-5.1, 3.1]) for (let i = 0; i < 5; i++) b.box(.3 + (i % 2) * .16, 8.4, .42, -11.4, 2.4, z + i * .4 - .8, 0x4a2f63);
  b.box(.2, .2, 10, -11.4, 10.9, -1, 0x9a9aa8);
  // desk
  b.box(10, .3, 4, 0, 3.1, -4.6, 0x2b2320, { kind: 'wood', rough: .4 }); for (const x of [-4.7, 4.7]) b.box(.3, 3.1, 3.6, x, 0, -4.6, 0x1b1b20);
  b.box(9.6, .05, 3.6, 0, 3.4, -4.6, 0x17181f, { grad: 1 });
  b.box(1.5, .1, .9, 0, 3.42, -5.6, 0x111116).box(.3, 1, .2, 0, 3.4, -5.7, 0x111116); // stand
  b.box(5.2, 3.0, .22, 0, 4.1, -5.62, 0x0c0c10, { grad: 1 });
  b.box(2.9, .14, 1, -.1, 3.45, -3.6, 0x14141a); // keyboard
  for (let i = 0; i < 12; i++) for (let j = 0; j < 4; j++) b.box(.19, .08, .19, -1.45 + i * .235 + .1, 3.57, -3.95 + j * .235, 0xffffff, { em: .5 + .4 * r(), ...{} , ...(i % 3 ? {} : {}) });
  b.box(.42, .16, .62, 2.1, 3.45, -3.5, 0x1a1a22); b.box(1.6, .02, 1.4, 2.1, 3.44, -3.55, 0x202438, { grad: 1 });
  b.box(1.5, 3.2, 2.8, 3.7, 3.4, -5, 0x0e0e14, { rough: .3, grad: 1 }); // pc on desk
  b.box(.55, .7, .55, -3.4, 3.4, -3.6, 0xe05050).box(.12, .4, .3, -3.04, 3.55, -3.6, 0xe05050); // mug
  b.box(.3, 1.6, .3, -4.2, 3.4, -5.4, 0x22222a).box(1, 1.5, .9, -4.2, 4.8, -5.4, 0x23232c); // speaker
  // chair
  b.box(2.5, .35, 2.3, 0, 1.75, .1, 0x1b1c24).box(2.2, 1.9, .4, 0, 2.1, 1.3, 0x23252f, { rx: .08 }).box(.4, 1.9, .44, -.8, 2.12, 1.29, 0xc0304a, { rx: .08 }).box(.4, 1.9, .44, .8, 2.12, 1.29, 0xc0304a, { rx: .08 }).box(.35, 1.5, .35, 0, .3, .1, 0x333).box(2.4, .2, .4, 0, .15, .1, 0x222228).box(.4, .2, 2.4, 0, .15, .1, 0x222228);
  // bed
  b.box(7, 1.2, 9, 8, 0, 5.6, 0x4a3426, { kind: 'wood' }).box(6.6, .9, 8.6, 8, 1.2, 5.6, 0xdfe3ee).box(6.8, .5, 5.6, 8, 1.85, 4.3, 0x3a4f9a).box(4, .6, 1.8, 8, 2.1, 8.7, 0xf2f2f7).box(7, 4, .4, 8, 0, 10.4, 0x4a3426, { kind: 'wood' });
  // shelves behind (seen in the reverse shot)
  b.box(7, .25, 1.5, -6, 5.4, 10, 0x6b4a30, { kind: 'wood' }).box(7, .25, 1.5, -6, 8, 10, 0x6b4a30, { kind: 'wood' });
  const cs = [0xd94f4f, 0x4fa3d9, 0xe8c04a, 0x5dbb63, 0x9a62d0, 0xf08a3c]; let x = -9.2; while (x < -3) { const w = .25 + r() * .35, h = 1.3 + r() * .7; b.box(w, h, 1, x, 5.65, 10, cs[r() * 6 | 0]); x += w + .04; }
  for (let i = 0; i < 5; i++) { const q = .5 + r() * .7; b.box(q, q, q, -8.8 + i * 1.4, 8.25, 10, cs[i]); }
  b.box(4.4, 9, .3, .4, 0, 10.8, 0x54392a, { kind: 'wood' }).box(.25, .25, .3, 2, 4.4, 10.5, 0xc9a24a); // door
  b.box(9, .08, 7, -1, 0, 1, 0x46306e, { kind: 'carpet' });
  b.box(7, .16, .2, -6, 5.22, 9.2, final ? 0x2a55ff : 0xa040ff, { em: final ? 1.2 : 4 }).box(7, .16, .2, -6, 7.82, 9.2, final ? 0x2a55ff : 0xa040ff, { em: final ? 1.2 : 4 });
  b.box(24, .14, .14, 0, 11.7, -10.6, final ? 0x1836a0 : 0x3b6bff, { em: final ? 1 : 4 }).box(24, .14, .14, 0, 11.7, 10.6, final ? 0x1836a0 : 0x8a3bff, { em: final ? .6 : 3 });
  s.add(b.build());
  put(s, sign('لا تستسلم', 3.6, 4.8, { bg: '#e2543f', fg: '#fff4d8', em: .42, size: .13 }), 11.7, 7, -4, -P / 2);
  put(s, sign('PLAY', 3.4, 2.3, { bg: '#27407e', fg: '#ffd95e', em: .42, size: .4 }), 7.4, 8.6, 10.72, P);
  const ring = []; for (let i = 0; i < 3; i++) { const m = new THREE.Mesh(new THREE.TorusGeometry(.42, .07, 8, 28), new THREE.MeshBasicMaterial()); put(s, m, 3.7, 4 + i * .98, -3.57); ring.push(m); }
  const scr = screen(4.9, 2.76); put(s, scr.mesh, 0, 5.6, -5.5); scr.mesh.material.color.setScalar(1.5);
  // wall clock 3:00
  const ck = new THREE.Group(), face = new THREE.Mesh(new THREE.CylinderGeometry(1, 1, .16, 32), new THREE.MeshStandardMaterial({ color: 0xf3f0e6 })); face.rotation.x = P / 2; ck.add(face);
  for (let i = 0; i < 12; i++) { const a = i / 12 * 2 * P, m = new THREE.Mesh(new THREE.BoxGeometry(.05, .16, .04), new THREE.MeshBasicMaterial({ color: 0x222 })); m.position.set(Math.sin(a) * .83, Math.cos(a) * .83, .1); m.rotation.z = -a; ck.add(m); }
  const hand = (l, w, a, c = 0x111111) => { const g = new THREE.Group(), m = new THREE.Mesh(new THREE.BoxGeometry(w, l, .04), new THREE.MeshBasicMaterial({ color: c })); m.position.y = l / 2; g.add(m); g.position.z = .13; g.rotation.z = -a; ck.add(g); return g; };
  hand(.5, .1, P / 2); hand(.74, .07, 0); const sec = hand(.8, .03, 0, 0xd03030); ck.scale.setScalar(1.25); put(s, ck, -5.6, 9.2, -10.6);
  // outside the window
  put(s, new THREE.Mesh(new THREE.PlaneGeometry(60, 40), new THREE.MeshBasicMaterial({ color: 0x0b1530, fog: false })), -40, 6, -1, P / 2);
  const ob = new Builder('outside'); for (let i = 0; i < 9; i++) { const h = 5 + hash(i) * 9; ob.box(4, h, 4, -30 - hash(i + 4) * 6, -4, -16 + i * 4, 0x05070d, { em: 1 }); for (let k = 0; k < 4; k++) if (hash(i * 9 + k) > .45) ob.box(.1, .6, .6, -27.8, h * .2 * k - 2, -16 + i * 4 + (k % 2) - .5, 0xffc870, { em: .8 }); } s.add(ob.build());
  const rn = rain([14, 20, 30], 420, .75); rn.material.uniforms.C.value.set(-20, 0, -1); rn.position.set(0, 0, 0); s.add(rn);
  const moon = light(s, 'spot', final ? 0x5f8dff : 0x4a6fd8, 900, [-26, 13, -1], { angle: .5, pen: .5, to: [2, 1, 0], shadow: 1024, far: 60 });
  const mon = light(s, 'point', 0x86b8ff, 26, [0, 5.3, -4.3], { dist: 22 });
  const led = light(s, 'point', final ? 0x2348c0 : 0xa040ff, final ? 90 : 210, [-3, 9.5, 8], { dist: 26 });
  const lamp = light(s, 'point', final ? 0x3050a0 : 0xff9a50, final ? 60 : 190, [8, 7.5, -6], { dist: 22 });
  const dt = dust([20, 10, 18], 90, 0x9fb8ff, 2); s.add(dt);
  return { scene: s, scr, lights: { moon, mon, led, lamp }, exposure: final ? 1.5 : 1.2, ao: 1, grade: final ? 'cold' : 'violet', update(t, o) {
    rn.material.uniforms.t.value = t; dt.material.uniforms.t.value = t; sec.rotation.z = -Math.floor(t) * P / 30;
    const f = o.flash || 0; moon.intensity = 900 + f * 9000; s.fog.color.setHex(0x05070d);
    const c = new THREE.Color().setHSL((t * .06) % 1, .9, .5).multiplyScalar(final ? 1.2 : 3.5); ring.forEach(m => m.material.color.copy(final ? new THREE.Color(0x2045ff).multiplyScalar(1.5) : c));
    mon.color.set(o.monColor || 0x86b8ff); mon.intensity = (o.mon ?? 26) * (1 + .06 * noise(t * 9, 3)); lamp.intensity = lamp.userData.i * (o.lamp ?? 1); led.intensity = led.userData.i * (o.lamp ?? 1);
  } };
}

// ---------------------------------------------------------------- game lobby (bright contrast world)
export function lobby() {
  const s = base('lobby', 0x8fd0ff, .006, [0xcfe9ff, 0x7a9a60, 1.6]); const b = new Builder('lobby'), r = rng(8);
  b.box(120, 1, 120, 0, -1, 0, 0x58b04a, { kind: 'carpet' }); const cs = [0xff5e5e, 0xffc23d, 0x4fc3ff, 0xa66bff, 0xff8a3d, 0x52d273];
  for (let i = 0; i < 16; i++) b.box(4, .8, 4, Math.sin(i * .6) * 9, .4 + i * .9, -8 - i * 5, cs[i % 6]);
  for (let i = 0; i < 26; i++) { const a = r() * 6.28, d = 22 + r() * 26, x = Math.cos(a) * d, z = -20 + Math.sin(a) * d; if (Math.abs(x) < 13 && z > -34) continue; b.box(1.4, 5, 1.4, x, 0, z, 0x7a5230, { kind: 'wood' }).box(5, 4, 5, x, 4.6, z, 0x3f9a3f).box(3.4, 2.4, 3.4, x, 8.2, z, 0x4cb04a); }
  b.box(.9, 12, .9, -7, 0, -5, 0xd6dbe6).box(.9, 12, .9, 7, 0, -5, 0xd6dbe6).box(15, 2.4, 1, 0, 11, -5, 0xff5e5e);
  s.add(b.build()); put(s, sign('عالم المغامرات', 11, 2, { bg: '#ff5e5e', fg: '#fff', em: 1.1 }), 0, 12.2, -4.45);
  for (let i = 0; i < 9; i++) { const c = new Builder('cloud'), x = -60 + i * 15, y = 26 + r() * 14; c.box(10, 3, 5, x, y, -70, 0xffffff, { em: 1.1 }).box(6, 5, 5, x + 1, y, -70, 0xffffff, { em: 1.1 }); s.add(c.build()); }
  light(s, 'dir', 0xfff1d0, 3.2, [18, 34, 16], { shadow: 1024, ext: 24, far: 90 });
  return { scene: s, exposure: .82, ao: .8, grade: 'bright', update() {} };
}

// ---------------------------------------------------------------- 2: abandoned city
export function city() {
  const s = base('abandoned_city', 0x141c2b, .0165, [0x7f9ccc, 0x3a3238, 1.05]); const b = new Builder('city'), r = rng(21);
  const ground = new THREE.Mesh(new THREE.PlaneGeometry(90, 200), null); ground.rotation.x = -P / 2; ground.position.z = -50; ground.receiveShadow = true; ground.name = 'road'; s.add(ground);
  for (let z = 26; z > -140; z -= 7) b.box(.45, .03, 3.4, 0, .01, z, 0xd9d2a8, { grad: 1 });
  for (const x of [-7.4, 7.4]) b.box(.3, .03, 170, x, .01, -55, 0xcfcfcf, { grad: 1 });
  for (const sd of [-1, 1]) b.box(6, .4, 170, sd * 11, 0, -55, 0x8d929c, { kind: 'concrete', grad: 1 });
  for (let i = 0; i < 6; i++) b.box(2, .03, 5.2, -6 + i * 2.4 * 1, .02, -34, 0xd8d8d8, { grad: 1 });
  const shops = ['مخبز', 'مكتبة', 'مقهى', 'صيدلية', 'ألعاب', 'مطعم', 'أزياء', 'زهور', 'بقالة', 'إلكترونيات', 'حلويات', 'ساعات'];
  const cs = [0x9a5b45, 0x6d7a8c, 0xa58d6a, 0x5f6b5c, 0x8a5a6a, 0x76695a], sg = ['#ffb52e', '#4fd3ff', '#ff6a5a', '#6cf09a', '#ff7ad9', '#fff0b0']; let n = 0;
  const pools = [];
  for (const sd of [-1, 1]) for (let i = 0; i < 9; i++) {
    const z = 20 - i * 15, w = 14.4, h = 22 + Math.floor(r() * 5) * 5, c = cs[(i * 2 + (sd > 0 ? 3 : 0)) % 6], x0 = sd * 14, inx = sd * 1; const k = r() > .4 ? 'brick' : 'concrete';
    const D = 12, xc = x0 + inx * D / 2, warm = r() > .35, lc = warm ? 0xffc27a : 0xbfe4ff;
    // ground floor shop: open front, lit interior
    b.box(D, .3, w, xc, 0, z, 0x7a6a58, { kind: 'tile' }).box(.5, 8, w, x0 + inx * 9, 0, z, 0xd8c6a4, { kind: 'plain' }).box(D, 8, .6, xc, 0, z - w / 2 + .3, c, { kind: k }).box(D, 8, .6, xc, 0, z + w / 2 - .3, c, { kind: k });
    b.box(1, 8, 1.2, x0 + inx * .5, 0, z - 2.6, c, { kind: k }).box(1, 1.6, w, x0 + inx * .5, 0, z - 0, c, { kind: k, grad: 1 }).box(1, 1.8, w, x0 + inx * .5, 6.4, z, c, { kind: k, grad: 1 });
    b.box(1.02, 1.65, 3.2, x0 + inx * .5, 0, z - 4.8, 0x2a2119, { grad: 1 }); // open doorway sill
    b.box(8, .12, w - 2, x0 + inx * 5, 7.6, z, lc, { em: 2.4 });
    b.box(.1, 4.6, w - 1.6, x0 + inx * 8.7, 2.4, z, lc, { em: .42 });
    for (let q = 0; q < 3; q++) { b.box(1.4, .2, w - 3, x0 + inx * 8, 1.9 + q * 1.7, z, 0x5a3d28, { kind: 'wood', grad: 1 }); for (let j = 0; j < 9; j++) if (r() > .25) b.box(.7, .5 + r() * .8, .7, x0 + inx * 8, 2.1 + q * 1.7, z - 5 + j * 1.25, [0xd94f4f, 0x4fa3d9, 0xe8c04a, 0x5dbb63, 0xf08a3c, 0xffffff][r() * 6 | 0]); }
    b.box(2, 2.6, 4, x0 + inx * 4, .3, z + 2.6, 0x4a3323, { kind: 'wood' });
    const a1 = [0xc23b3b, 0x2f6fb0, 0x2f8a55, 0xc98a2a][n % 4]; for (let j = 0; j < 12; j++) b.box(3, .16, 1.2, x0 - inx * 1.2, 8.1, z - 6.6 + j * 1.2, j % 2 ? a1 : 0xe8e4da, { rz: inx * .32, grad: 1 });
    const st = sign(shops[n % 12], 7, 1.7, { bg: '#14161c', fg: sg[n % 6], em: 2.1, size: .74 }); put(s, st, x0 - inx * .12, 9.9, z, -inx * P / 2);
    // upper floors
    b.box(D, h - 8, w - .1, xc, 8, z, c, { kind: k });
    b.box(D + .8, .8, w, xc, h, z, 0x4a4d55, { kind: 'concrete' }).box(.4, .4, w, x0 - inx * .2, 11.4, z, 0x8a8d95, { kind: 'concrete' });
    for (let y = 13; y < h - 2; y += 5) for (let j = 0; j < 4; j++) { const on = r() > .62, wz = z - 5.1 + j * 3.4; b.box(.3, 3, 2, x0 - inx * .02, y, wz, on ? (r() > .3 ? 0xffc873 : 0x9fd0ff) : 0x1a2230, on ? { em: .85 + r() * .8 } : { rough: .2, grad: 1 }); b.box(.5, .25, 2.4, x0 - inx * .15, y - .25, wz, 0x9a9da5, { kind: 'concrete' }); b.box(.42, 3, .14, x0 - inx * .03, y, wz, 0x2a2d35); }
    const pl = blob(13, 13, lc, .5); pl.position.set(x0 - inx * 4.5, .46, z); s.add(pl); pools.push(pl); n++;
  }
  // street lamps
  const lamps = [];
  for (let i = 0; i < 6; i++) for (const sd of [-1, 1]) { const z = 13 - i * 22 - (sd > 0 ? 11 : 0), x = sd * 8.7; b.box(.4, 13, .4, x, .4, z, 0x20242c).box(3, .3, .4, x - sd * 1.4, 13.2, z, 0x20242c).box(.9, .5, .9, x, .4, z, 0x20242c); const e = emissiveBox(1.5, .22, .8, x - sd * 2.4, 12.95, z, 0xffd59a, 7); s.add(e); const c = lightCone(4.6, 12.6, 0xffc27a, .2); c.position.set(x - sd * 2.4, 12.9, z); s.add(c); const p = blob(17, 17, 0xffb566, .55); p.position.set(x - sd * 2.4, .05, z); s.add(p); lamps.push({ e, c, p, k: i * 2 + (sd > 0 ? 1 : 0) }); }
  // cars, bins, hydrants, benches, papers
  const car = (x, z, c, ry = 0) => { const q = (w, h, d, dx, y, dz, col, o = {}) => { const X = x + dx * Math.cos(ry) + dz * Math.sin(ry), Z = z - dx * Math.sin(ry) + dz * Math.cos(ry); b.box(w, h, d, X, y, Z, col, { ry, ...o }); }; q(4, 1.5, 9, 0, .9, 0, c, { rough: .3 }); q(3.7, 1.5, 4.6, 0, 2.4, -.3, 0x10141c, { rough: .12 }); q(3.72, .25, 4.2, 0, 3.8, -.3, c, { rough: .3 }); for (const a of [-1, 1]) for (const e of [-1, 1]) q(.5, 1.5, 1.5, a * 1.85, 0, e * 2.8, 0x0c0c0e); q(.9, .4, .1, -1.3, 1.6, 4.5, 0xffe9c0, { em: .7 }); q(.9, .4, .1, 1.3, 1.6, 4.5, 0xffe9c0, { em: .7 }); q(.9, .35, .1, -1.3, 1.6, -4.52, 0xff2a20, { em: 1.6 }); q(.9, .35, .1, 1.3, 1.6, -4.52, 0xff2a20, { em: 1.6 }); };
  car(-5.6, -22, 0x9c2f2f, .06); car(5.8, -46, 0x2f5f9c, -.04); car(5.5, -4 + 22, 0xc9a43a, .03); car(-1.5, -78, 0xd8dbe2, .7); car(-5.5, -100, 0x3f7a4f);
  for (let i = 0; i < 9; i++) { const sd = i % 2 ? 1 : -1, z = 8 - i * 13; b.box(1.5, 2.1, 1.5, sd * 12.2, .4, z, 0x3b5a47).box(1.7, .25, 1.7, sd * 12.2, 2.5, z, 0x2a4233); b.box(1.6, .3, 4.4, sd * 11.8, 1.6, z - 6, 0x7a5230, { kind: 'wood' }).box(.3, 1.6, 4.4, sd * 12.6, 1.8, z - 6, 0x7a5230, { kind: 'wood' }).box(1.4, 1.2, .3, sd * 11.8, .4, z - 7.8, 0x20242c).box(1.4, 1.2, .3, sd * 11.8, .4, z - 4.2, 0x20242c); }
  b.box(.4, 10, .4, 8.4, .4, -30, 0x20242c).box(1.1, 3, 1, 8.4, 9.6, -30, 0x14161a); const tl = [0xff3020, 0xffb020, 0x30ff60].map((c, i) => { const e = emissiveBox(.7, .7, .1, 8.4, 11.7 - i * .95, -29.45, c, 0); s.add(e); return e; });
  s.add(b.build());
  const paper = new THREE.InstancedMesh(new THREE.PlaneGeometry(.7, .9), new THREE.MeshStandardMaterial({ color: 0xdedacb, side: 2, roughness: .9 }), 26); paper.frustumCulled = false; s.add(paper);
  const skyb = new Builder('skyline'); for (let i = 0; i < 26; i++) { const h = 30 + r() * 45; skyb.box(10, h, 8, -120 + i * 9.6, 0, -150 - r() * 20, 0x0c121e, { em: 1 }); } s.add(skyb.build());
  const moonM = new THREE.Mesh(new THREE.CircleGeometry(7, 40), new THREE.MeshBasicMaterial({ color: new THREE.Color(0xcfdcff).multiplyScalar(1.7), fog: false })); put(s, moonM, 14, 62, -168); const halo = blob(80, 80, 0x7f9dff, .32); halo.rotation.x = 0; halo.position.set(14, 62, -166); s.add(halo);
  const moon = light(s, 'dir', 0x86a6ff, 1.6, [16, 40, 22], { shadow: 2048, ext: 24, far: 110 });
  const key = light(s, 'spot', 0xffbf80, 700, [-6.3, 13, 2], { angle: .8, pen: .9, to: [0, 0, -1], dist: 40 });
  const f1 = light(s, 'point', 0xffb870, 170, [-13, 5, 5], { dist: 26 }), f2 = light(s, 'point', 0x9fd6ff, 150, [13, 5, -8], { dist: 26 });
  const rn = rain([50, 26, 50], 900, .26); s.add(rn); const M = new THREE.Matrix4(), Q = new THREE.Quaternion(), E = new THREE.Euler(), V = new THREE.Vector3(), O = new THREE.Vector3(1, 1, 1);
  return { scene: s, ground, reflect: { strength: .85, color: 0x5d6470, kind: 'asphalt' }, exposure: 1.2, ao: 1, grade: 'teal', moon, key, update(t, o) {
    const cx = o.center || [0, 0]; moon.position.set(cx[0] + 16, 40, cx[1] + 22); moon.target.position.set(cx[0], 0, cx[1]); moon.target.updateMatrixWorld(); moon.intensity = 1.6 + (o.flash || 0) * 9;
    key.position.set(cx[0] - 6.3, 13, cx[1] + 3); key.target.position.set(cx[0], 0, cx[1] - 1); key.target.updateMatrixWorld();
    f1.position.z = cx[1] + 5; f2.position.z = cx[1] - 6; const dim = o.dim ?? 1; key.intensity = 700 * dim; f1.intensity = 170 * dim; f2.intensity = 150 * dim;
    lamps.forEach(l => { let k = 1; if (l.k === 3 || l.k === 6) k = noise(t * 11, l.k) > -.1 ? 1 : .12; if (o.dim !== undefined) k *= Math.max(.12, o.dim); l.e.userData.set(7 * k); l.c.material.uniforms.a.value = .2 * k; l.p.material.uniforms.a.value = .55 * k; });
    const ph = Math.floor(t / 1.1) % 2; tl[1].userData.set(ph ? 5 : .15); tl[0].userData.set(.12); tl[2].userData.set(.12);
    rn.material.uniforms.t.value = t; rn.material.uniforms.C.value.set(o.cam?.[0] || 0, 0, o.cam?.[2] || 0); rn.material.uniforms.o.value = .26 * (o.rain ?? 1);
    for (let i = 0; i < 26; i++) { const q = hash(i) * 40 + t * (1.6 + hash(i + 9) * 2.2), x = ((q + hash(i * 3) * 30) % 34) - 17, z = 12 - hash(i * 7) * 80 + Math.sin(t * .4 + i) * 1.4, y = .3 + Math.abs(noise(t * .8, i)) * 1.8; E.set(t * (1 + hash(i)), t * 1.3 + i, i); Q.setFromEuler(E); M.compose(V.set(x, y, z), Q, O); paper.setMatrixAt(i, M); } paper.instanceMatrix.needsUpdate = true;
  } };
}

// ---------------------------------------------------------------- 3a: house 404 exterior
export function houseExt() {
  const s = base('house_404_exterior', 0x101726, .017, [0x7d9cd6, 0x33323c, 1.25]); const b = new Builder('house_ext'), r = rng(31);
  const ground = new THREE.Mesh(new THREE.PlaneGeometry(160, 160), null); ground.rotation.x = -P / 2; ground.receiveShadow = true; ground.name = 'yard'; s.add(ground);
  for (let i = 0; i < 11; i++) b.box(4.6 - r() * .6, .14, 2.5, (r() - .5) * .3, 0, 22 - i * 2.9, 0x8b8f98, { kind: 'concrete', grad: 1, ry: (r() - .5) * .12 });
  const H = 0x4c5262; // facade at z=-10
  b.box(9.7, 11, 1, -7.35, 1.2, -10, H, { kind: 'wood' }).box(9.7, 11, 1, 7.35, 1.2, -10, H, { kind: 'wood' }).box(5.2, 3, 1, 0, 9.2, -10, H, { kind: 'wood', grad: 1 }).box(26, 1.2, 16, 0, 0, -17, 0x3a3d47, { kind: 'brick' });
  b.box(25, 10, 1, 0, 12.2, -10, H, { kind: 'wood' }).box(1, 21, 14, -12, 1.2, -17, H, { kind: 'wood' }).box(1, 21, 14, 12, 1.2, -17, H, { kind: 'wood' });
  b.box(27, .7, 1.4, 0, 11.7, -9.7, 0x2b2e38); for (let i = 0; i < 9; i++) b.box(28 - i * 3, 1.3, 17 - i * .5, 0, 22 + i * 1.2, -17, 0x20232c, { kind: 'wood' });
  b.box(8.8, .5, 5.4, 0, .9, -7, 0x5a4a3c, { kind: 'wood' }).box(6, .45, 1.2, 0, .45, -3.8, 0x5a4a3c, { kind: 'wood' }).box(6, .3, 1.2, 0, .1, -2.8, 0x5a4a3c, { kind: 'wood' }); // porch
  for (const x of [-4, 4]) b.box(.5, 8, .5, x, 1.3, -4.8, 0x3a3f4c); b.box(9.4, .5, 6, 0, 9.2, -7.2, 0x262a34, { kind: 'wood', rx: .06 });
  b.box(.4, 8, 1.2, -2.55, 1.2, -9.6, 0x2a2119).box(.4, 8, 1.2, 2.55, 1.2, -9.6, 0x2a2119).box(5.4, .5, 1.2, 0, 9, -9.6, 0x2a2119);
  const win = (x, y, on) => { b.box(4.2, 5, .3, x, y, -9.42, 0x23262f).box(3.6, 4.4, .1, x, y + .3, -9.24, on || 0x0c1220, on ? { em: 1.5 } : { rough: .15, grad: 1 }).box(.2, 4.4, .16, x, y + .3, -9.18, 0x23262f).box(3.6, .2, .16, x, y + 2.4, -9.18, 0x23262f); }; win(-7.6, 3.6); win(7.6, 3.6); win(-7.6, 14.4); win(7.6, 14.4, 0xff9040); win(0, 14.4);
  for (const [x, y] of [[-7.6, 4.8], [-7.6, 6.6]]) b.box(5.2, .7, .16, x, y, -9.02, 0x6a5138, { kind: 'wood', rz: .12 * (y > 6 ? -1 : 1) });
  for (let i = 0; i < 34; i++) { const x = -33 + i * 2; if (Math.abs(x) < 3.4) continue; b.box(.8, 4 + r() * .6, .25, x, 0, 14, 0x343843, { kind: 'wood', rz: (r() - .5) * .16 }); } b.box(29, .35, .3, -18, 2.8, 14, 0x2b2f38).box(29, .35, .3, 18, 2.8, 14, 0x2b2f38);
  const tree = (x, z, k) => { b.box(1.2 * k, 9 * k, 1.2 * k, x, 0, z, 0x1d1a1c, { kind: 'wood' }); for (let i = 0; i < 9; i++) { const a = r() * 6.28, l = (3 + r() * 3.4) * k; b.box(.4 * k, l, .4 * k, x + Math.cos(a) * l * .36, (5 + i * .75) * k, z + Math.sin(a) * l * .36, 0x1d1a1c, { rz: -Math.cos(a) * .85, rx: Math.sin(a) * .85 }); } }; tree(-15, 4, 1.4); tree(16, 7, 1.2); tree(-22, -12, 1.8); tree(21, -14, 1.7); tree(-11, 20, 1);
  b.box(.4, 4, .4, 5, 0, 12.6, 0x3a3f4c).box(1.6, 1.2, 2.2, 5, 3.8, 12.6, 0x8a2f2f);
  s.add(b.build());
  const door = new THREE.Group(), db = new Builder('door'); db.box(4.7, 7.7, .35, 2.35, 0, 0, 0x6e2a24, { kind: 'wood' }).box(1.6, 2.6, .42, 1.3, .7, 0, 0x5a201b).box(1.6, 2.6, .42, 3.4, .7, 0, 0x5a201b).box(.35, .35, .7, 4.25, 3.6, 0, 0xc9a24a, { rough: .3 }); door.add(db.build()); door.position.set(-2.35, 1.3, -9.7); const num = sign('404', 2.6, 1.3, { bg: '#1c1512', fg: '#ffcf6a', em: 2.2, size: .82, border: '#8a6a2a' }); num.position.set(2.35, 5.9, .24); door.add(num); s.add(door);
  const inside = emissiveBox(5, 8, .1, 0, 1.3, -15, 0x2a4a7a, .5); s.add(inside);
  const bulb = emissiveBox(.6, .8, .6, 0, 8.1, -5.6, 0xffc070, 8); s.add(bulb); const cone = lightCone(3.6, 6.6, 0xffb060, .2); cone.position.set(0, 8.2, -5.6); s.add(cone);
  const mist = []; for (let i = 0; i < 9; i++) { const m = blob(34, 14, 0x3a5588, .16); m.position.set(-24 + i * 6, .6 + (i % 3) * .5, 10 - i * 2.4); s.add(m); mist.push(m); }
  const moonM = new THREE.Mesh(new THREE.CircleGeometry(6, 40), new THREE.MeshBasicMaterial({ color: new THREE.Color(0xcfdcff).multiplyScalar(1.6), fog: false })); put(s, moonM, -26, 44, -70); const halo = blob(66, 66, 0x7f9dff, .4); halo.rotation.x = 0; halo.position.set(-26, 44, -69); s.add(halo);
  const moon = light(s, 'dir', 0x8fabff, 2.4, [-18, 34, 24], { shadow: 2048, ext: 28, far: 100 }); const porch = light(s, 'point', 0xffb060, 85, [0, 7.6, -5], { dist: 30 });
  const rn = rain([46, 26, 46], 800, .28); s.add(rn);
  return { scene: s, ground, reflect: { strength: .3, color: 0x4a5346, kind: 'carpet' }, exposure: 1.2, ao: 1, grade: 'teal', door, update(t, o) {
    door.rotation.y = -(o.door ?? .5); const k = noise(t * 8, 5) > -.35 ? 1 : .35; bulb.userData.set(8 * k); cone.material.uniforms.a.value = .2 * k; porch.intensity = 85 * k; moon.intensity = 2.4 + (o.flash || 0) * 10; rn.material.uniforms.t.value = t; rn.material.uniforms.C.value.set(o.cam?.[0] || 0, 0, o.cam?.[2] || 0); mist.forEach((m, i) => m.position.x = -24 + i * 6 + Math.sin(t * .2 + i) * 4);
  } };
}

// ---------------------------------------------------------------- 3b: house interior
export function houseInt() {
  const s = base('house_404_interior', 0x06080e, .02, [0x6d86b8, 0x32282a, 1.0]); const b = new Builder('house_int'), r = rng(41), W = 0x5e6b5a;
  b.box(22, .5, 24, 0, -.5, 0, 0x6a4a34, { kind: 'wood', rough: .6 }).box(22, .5, 24, 0, 11, 0, 0x2a2826);
  b.box(22, 11, .5, 0, 0, -12, W, { kind: 'wallpaper' }).box(.5, 11, 24, 11, 0, 0, W, { kind: 'wallpaper' }).box(.5, 11, 24, -11, 0, 0, W, { kind: 'wallpaper' });
  b.box(8, 11, .5, -7, 0, 12, W, { kind: 'wallpaper' }).box(8, 11, .5, 7, 0, 12, W, { kind: 'wallpaper' }).box(6, 3, .5, 0, 8, 12, W, { kind: 'wallpaper' });
  b.box(22, .9, .3, 0, 0, -11.7, 0x2f241c).box(.3, .9, 24, 10.7, 0, 0, 0x2f241c).box(.3, .9, 24, -10.7, 0, 0, 0x2f241c);
  b.box(7, .35, 3.6, 0, 3.1, -8.6, 0x4a3222, { kind: 'wood' }); for (const x of [-3.2, 3.2]) for (const z of [-10.1, -7.1]) b.box(.35, 3.1, .35, x, 0, z, 0x3a271a);
  b.box(4.3, 3.5, 2.4, 0, 3.9, -9.2, 0xb8b09a, { grad: .85 }).box(3.2, 2.6, 1, 0, 4.3, -10.6, 0x9a927e).box(2.4, .5, 1.8, 0, 3.45, -9.2, 0x9a927e).box(3.6, .22, 1.2, 0, 3.45, -7.4, 0xb8b09a, { rx: .06 }); // CRT
  for (let i = 0; i < 11; i++) for (let j = 0; j < 4; j++) b.box(.22, .1, .2, -1.42 + i * .285, 3.68, -7.75 + j * .25, 0xd8d0ba, { grad: 1 });
  b.box(1.3, 3.2, 2.6, 2.7, 0, -8.7, 0xb0a892, { grad: .8 }).box(.8, .15, .06, 2.7, 2.4, -7.38, 0x222).box(.14, .14, .06, 2.4, 2, -7.38, 0x30ff60, { em: 5 });
  b.box(8, 1.7, 3.4, -7.6, .3, 1.5, 0x8d8a86, { ry: P / 2 }).box(8, 2.6, 1, -9.4, 1.9, 1.5, 0x8d8a86, { ry: P / 2 }).box(1, 2.6, 3.4, -7.6, .3, -2.9, 0x817e7a, { ry: P / 2 }); // sofa under a sheet
  b.box(3.4, 8, 1.8, 8.8, 0, -9.8, 0x3f2b1e, { kind: 'wood' }); for (let q = 0; q < 4; q++) for (let j = 0; j < 7; j++) if (r() > .35) b.box(.32, 1.2 + r() * .3, 1, 7.5 + j * .4, .6 + q * 1.9, -9.05, [0x6b3030, 0x30506b, 0x5b5530, 0x3a5a40][r() * 4 | 0], { rz: r() > .8 ? .2 : 0 });
  for (const [x, y, z, a] of [[-10.6, 5.5, -6, .08], [-10.6, 6.2, 6, -.14], [10.6, 5.8, 4, .1]]) { b.box(.2, 3, 2.4, x, y, z, 0x7a5a2c, { rx: a }).box(.26, 2.4, 1.8, x, y + .3, z, 0x14161a, { rx: a }); }
  b.box(.3, 6, 5, 10.7, 3, -3.2, 0x2f241c).box(.34, 5.2, 4.2, 10.64, 3.4, -3.2, 0x5f86d8, { em: .9 }); for (const [y, a] of [[4, .1], [5.6, -.13], [7.4, .06]]) b.box(.3, .9, 5.6, 10.4, y, -3.2, 0x4a3626, { kind: 'wood', rx: a });
  b.box(2, 2, 2, 7.6, 0, 6, 0x9a7a50, { ry: .3 }).box(1.6, 1.5, 1.6, 7.4, 2, 6, 0xa88860, { ry: -.2 }).box(2, 2, 2, 5.6, 0, 7.4, 0x927248, { ry: -.12 }).box(7, .06, 9, 0, 0, -1.5, 0x5e2b2b, { kind: 'carpet' });
  s.add(b.build());
  const cord = new THREE.Group(), cb = new Builder('bulb'); cb.box(.08, 3, .08, 0, -3, 0, 0x111111).box(.4, .4, .4, 0, -3.3, 0, 0x222222); cord.add(cb.build()); const bl = emissiveBox(.45, .55, .45, 0, -3.85, 0, 0xffb060, 5); cord.add(bl); cord.position.set(0, 11, 1); s.add(cord);
  const scr = screen(3.5, 2.63, 1024, 768); put(s, scr.mesh, 0, 5.72, -7.98); scr.mesh.material.color.setScalar(1.7);
  const mon = light(s, 'spot', 0x9fd0ff, 120, [0, 6, -7.8], { angle: 1.15, pen: 1, to: [0, 3.6, 4], shadow: 1024, dist: 32, far: 34 }); const bulb = light(s, 'point', 0xffa050, 50, [0, 6.6, 1], { dist: 24 }); const win = light(s, 'spot', 0x5f86d8, 500, [22, 12, -3.2], { angle: .5, to: [-3, 0, 0], dist: 50 }); const shaft = lightCone(3.4, 15, 0x5f86d8, .13); shaft.position.set(10, 7.4, -3.2); shaft.rotation.z = -1.05; s.add(shaft);
  const dt = dust([20, 10, 22], 240, 0xa8c4ff, 2.6); s.add(dt);
  return { scene: s, scr, exposure: 1.35, ao: 1.1, grade: 'green', update(t, o) {
    cord.rotation.z = Math.sin(t * 1.1) * .09; const f = (o.bulb ?? 1) * (noise(t * 9, 7) > -.45 ? 1 : .3); bl.userData.set(5 * f); bulb.intensity = 50 * f; bulb.position.x = Math.sin(t * 1.1) * .5; dt.material.uniforms.t.value = t;
    mon.color.set(o.monColor || 0x9fd0ff); mon.intensity = 120 * (o.mon ?? 1) * (1 + .07 * noise(t * 14, 2)); win.intensity = 500 + (o.flash || 0) * 5000; shaft.material.uniforms.a.value = .13 + (o.flash || 0) * .5;
  } };
}

// ---------------------------------------------------------------- 4: dark corridor
export function corridor() {
  const s = base('dark_corridor', 0x030407, .022, [0x5a6c94, 0x2a2024, .55]); const b = new Builder('corridor'), r = rng(51), W = 0x59615f;
  const ground = new THREE.Mesh(new THREE.PlaneGeometry(9, 100), null); ground.rotation.x = -P / 2; ground.position.z = -34; ground.receiveShadow = true; ground.name = 'floor'; s.add(ground);
  b.box(9, .5, 100, 0, 10, -34, 0x2f3332, { kind: 'concrete', grad: 1 }).box(9, 10, .5, 0, 0, -80, W, { kind: 'plain' }).box(9, 10, .5, 0, 0, 15, W);
  for (const sd of [-1, 1]) { b.box(.5, 6.3, 100, sd * 4.7, 3.7, -34, W, { kind: 'concrete', grad: 1 }).box(.54, 3.7, 100, sd * 4.7, 0, -34, 0x2f4744, { kind: 'plain', grad: .6 }).box(.6, .22, 100, sd * 4.66, 3.7, -34, 0x1f2a2a).box(.6, .7, 100, sd * 4.64, 0, -34, 0x161a1c);
    for (let i = 0; i < 9; i++) { const z = 8 - i * 10; b.box(.4, 7.4, 4.2, sd * 4.55, 0, z, 0x14181a).box(.42, 7, 3.6, sd * 4.45, 0, z, i % 3 === 1 ? 0x4d2c26 : 0x37322c, { kind: 'wood' }).box(.3, .3, .3, sd * 4.15, 3.4, z + 1.4 * sd, 0xb08a40); const n = sign(String(404), 1.1, .55, { bg: '#0e1012', fg: '#d9b45a', em: .5, size: .8 }); put(s, n, sd * 4.2, 5.8, z, -sd * P / 2); } }
  for (let i = 0; i < 14; i++) b.box(.25, .25, 100, -3.4 + (i % 2) * .6, 9.5, -34, i % 2 ? 0x3a2a24 : 0x2a3438, { grad: 1 });
  for (let i = 0; i < 30; i++) { const z = 8 - r() * 76; b.box(.5 + r() * .8, .04, .4 + r() * .8, (r() - .5) * 7.4, .01, z, 0xaaa590, { ry: r() * 3, grad: 1 }); }
  b.box(2.2, .7, .2, 0, 8.6, -79.6, 0xff2018, { em: 1.1 });
  s.add(b.build());
  const L = []; for (let i = 0; i < 9; i++) { const z = 6 - i * 9, e = emissiveBox(3, .2, 1, 0, 9.72, z, 0xdff2ff, 5); s.add(e); const c = lightCone(3.8, 9.5, 0xbfe0ff, .13); c.position.set(0, 9.7, z); s.add(c); const p = blob(9, 11, 0xbfe0ff, .4); p.position.set(0, .04, z); s.add(p); L.push({ e, c, p, z }); }
  const key = light(s, 'spot', 0xcfe4ff, 380, [0, 9.4, 3], { angle: 1, pen: .9, to: [0, 0, -1], shadow: 1024, dist: 34, far: 30 }); const p1 = light(s, 'point', 0xbfdcff, 110, [0, 8.6, -12], { dist: 22 }), p2 = light(s, 'point', 0xbfdcff, 110, [0, 8.6, -30], { dist: 22 }), back = light(s, 'spot', 0xff2c1c, 0, [0, 7, -52], { angle: .6, pen: 1, to: [0, 3, -20], dist: 70 }), rim = light(s, 'point', 0x6fa0ff, 0, [0, 6, 7], { dist: 22 });
  const dt = dust([9, 9, 30], 160, 0xbfd8ff, 2.4); s.add(dt);
  return { scene: s, ground, reflect: { strength: .55, color: 0x6a7472, kind: 'tile' }, exposure: 1.3, ao: 1, grade: 'red', L, key, rim, back, update(t, o) {
    const on = o.on || (() => 1); L.forEach((l, i) => { const k = on(i); l.e.userData.set(5 * k + .02); l.c.material.uniforms.a.value = .13 * k; l.p.material.uniforms.a.value = .4 * k; });
    key.intensity = 380 * (o.key ?? on(0)); key.color.set(o.keyColor || 0xcfe4ff); p1.intensity = 110 * on(2); p2.intensity = 110 * on(4); back.intensity = o.back ?? 0; rim.intensity = (o.rim ?? 0) * .4; if (o.keyPos) { key.position.set(...o.keyPos); } else key.position.set(0, 9.4, 3); key.target.position.set(0, 0, o.keyPos ? o.keyPos[2] - 3 : -1); key.target.updateMatrixWorld(); dt.position.z = (o.cam?.[2] || 0) - 8; dt.material.uniforms.t.value = t;
  } };
}
export const ENVS = { room: () => room('first'), roomFinal: () => room('final'), lobby, city, houseExt, houseInt, corridor };

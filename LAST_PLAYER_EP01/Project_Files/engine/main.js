import * as THREE from 'three';
import { ENVS } from './envs.js';
import { Rig } from './rig.js';
import { Pipeline } from './post.js';
import { clamp, noise } from './core.js';
import * as UI from './ui.js';
import { buildShots } from './shots.js';

const W = 1920, H = 1080, params = new URLSearchParams(location.search);
const out = document.getElementById('out'), g2 = out.getContext('2d', { alpha: false });
const gl = new THREE.WebGLRenderer({ antialias: false, preserveDrawingBuffer: true, powerPreference: 'high-performance' });
gl.setPixelRatio(1); gl.setSize(W, H, false); gl.shadowMap.enabled = true; gl.shadowMap.type = THREE.PCFShadowMap; gl.info.autoReset = true;
const pipe = new Pipeline(gl, W, H), cam = new THREE.PerspectiveCamera(45, W / H, .1, 300), envs = {}, rigs = {};
for (const k of ['karim', 'yousef', 'unknown']) rigs[k] = new Rig(k);
const FILL = { room: 9, roomFinal: 7, city: 16, houseExt: 14, houseInt: 9, corridor: 6, lobby: 0 };
const env = n => { if (!envs[n]) { const e = envs[n] = ENVS[n](); if (FILL[n]) { e.fill = new THREE.PointLight(0xc4d4ff, FILL[n], 15, 1.4); e.scene.add(e.fill); } } return envs[n]; };
// glow behind UNKNOWN so that the black figure always reads as a silhouette
const halo = new THREE.Mesh(new THREE.PlaneGeometry(1, 1), new THREE.ShaderMaterial({ transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, uniforms: { c: { value: new THREE.Color() }, a: { value: 0 } }, vertexShader: 'varying vec2 u;void main(){u=uv*2.-1.;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}', fragmentShader: 'varying vec2 u;uniform vec3 c;uniform float a;void main(){float k=max(0.,1.-length(u));gl_FragColor=vec4(c*a*k*k,1.);}' })); halo.renderOrder = 4;
const TL = await (await fetch('../timeline.json')).json(); await Promise.all([document.fonts.load('700 40px Cairo', 'سلام abc'), document.fonts.load('900 40px Cairo', 'سلام abc')]);
const byId = Object.fromEntries(TL.items.map(i => [i.id, i]));
const flash = t => { let f = 0; for (const s of TL.flashes) { const d = t - s; if (d >= 0 && d < 1.1) f += d < .07 ? 1 : d < .14 ? .25 : d < .22 ? .85 : .85 * Math.exp(-(d - .22) * 6); } return f; };
const map = { karim: 'karim', yousef: 'yousef', unknown: 'unknown' };
function talk(who, t) { for (const i of TL.items) if (map[i.who] === who && t >= i.s && t < i.e) { const f = (t - i.s) * 60; const m = i.env ? (i.env[Math.min(i.env.length - 1, f | 0)] || 0) : clamp(.55 + .6 * noise(t * 9, 4)); return { talk: 1, mouth: m > .95 ? .9 : m }; } return { talk: 0, mouth: 0 }; }

const snaps = {};
function grab(w, h, sx = 0, sy = 0, sw = W, sh = H) { const c = document.createElement('canvas'); c.width = w; c.height = h; c.getContext('2d').drawImage(gl.domElement, sx, sy, sw, sh, 0, 0, w, h); return c; }
function draw3d(o, t) {
  const e = env(o.env); for (const k in rigs) { const p = o.chars?.[k]; if (p) { if (rigs[k].group.parent !== e.scene) e.scene.add(rigs[k].group); rigs[k].pose({ ...(p.auto === false ? {} : talk(k, t)), ...p }, t); } else rigs[k].group.visible = false; }
  const c = o.cam, hh = c.hand ?? .05, sh = c.shake || 0, q = (s, f, a) => noise(t * f, s) * a; cam.fov = c.fov || 40; cam.position.set(c.p[0] + q(1, .5, hh) + q(4, 17, sh), c.p[1] + q(2, .43, hh) + q(5, 19, sh), c.p[2] + q(3, .47, hh)); cam.up.set(0, 1, 0);
  const L = [c.l[0] + q(6, .4, hh * 1.3) + q(9, 21, sh * 1.4), c.l[1] + q(7, .37, hh * 1.3) + q(10, 20, sh * 1.4), c.l[2]]; cam.lookAt(...L); if (c.roll && !e.reflect) cam.rotateZ(c.roll); cam.updateProjectionMatrix(); cam.updateMatrixWorld();
  const cp = cam.position.toArray(); if (e.fill) { e.fill.position.copy(cam.position); e.fill.position.y += .8; e.fill.intensity = FILL[o.env] * (o.fill ?? 1); }
  const h = o.halo; halo.visible = !!h && !!o.chars?.unknown; if (halo.visible) { if (halo.parent !== e.scene) e.scene.add(halo); const q = o.chars.unknown; halo.position.set(q.x || 0, (q.y || 0) + 3.6, q.z || 0); const dir = halo.position.clone().sub(cam.position).setY(0).normalize(); halo.position.addScaledVector(dir, 1.6); halo.lookAt(cam.position.x, halo.position.y, cam.position.z); halo.scale.set(h.w || 13, h.h || 13, 1); halo.material.uniforms.c.value.set(h.c || 0xff3020); halo.material.uniforms.a.value = h.a ?? .8; } e.update(t, { flash: flash(t), cam: cp, ...(o.envOpt || {}) }); o.pre?.(e);
  const foc = c.focus || Math.hypot(L[0] - cp[0], L[1] - cp[1], L[2] - cp[2]); pipe.render(e, cam, { focus: foc, ap: c.ap ?? 1.1, t, ...(o.fx || {}) });
}
function snap(name, o, t, crop) { if (!snaps[name]) { draw3d(o, t); snaps[name] = crop ? grab(crop[4], crop[5], ...crop.slice(0, 4)) : grab(960, 540); } return snaps[name]; }
const X = { THREE, TL, I: byId, UI, env, snap, talk, flash };
const shots = buildShots(X); shots.sort((a, b) => a.s - b.s); shots.forEach((s, i) => s.e = i + 1 < shots.length ? shots[i + 1].s : TL.duration);
const shotAt = t => { let r = shots[0]; for (const s of shots) if (s.s <= t + 1e-6) r = s; return r; };

function renderAt(t) {
  const s = shotAt(t), lt = t - s.s, u = clamp(lt / (s.e - s.s)); UI.setCtx(g2); X.prep = s.prep?.(t); const o = s.f(t, u, lt);
  if (o.env) { draw3d(o, t); g2.drawImage(gl.domElement, 0, 0); } else { g2.fillStyle = '#000'; g2.fillRect(0, 0, W, H); }
  UI.setCtx(g2); g2.save(); o.ui?.(g2); g2.restore(); UI.vignetteLetterbox(o.bars ?? 46);
  if (!params.has('nosub')) for (const i of TL.items) if (i.text && !i.nocap && t >= i.s && t < i.e + .12) UI.caption(i, TL.speakers[i.who], t);
  if (o.black) { g2.fillStyle = `rgba(0,0,0,${o.black})`; g2.fillRect(0, 0, W, H); }
}
window.LP = { renderAt, pipe, gl, shots: shots.map(s => ({ id: s.id, s: s.s, e: s.e })), duration: TL.duration, rigs, env, THREE,
  async run(a, b, fps, url, q = .95) { let inflight = []; const t0 = performance.now(); for (let f = a; f < b; f++) { renderAt(f / fps); const bl = await new Promise(r => out.toBlob(r, 'image/jpeg', q)); inflight.push(fetch(`${url}/${f}`, { method: 'POST', body: bl })); if (inflight.length > 6) await inflight.shift(); } await Promise.all(inflight); return performance.now() - t0; } };
if (!params.has('job')) { const bar = document.getElementById('bar'), sk = document.getElementById('sk'); bar.style.display = 'block'; const go = () => renderAt(sk.value * TL.duration); sk.oninput = go; go(); }
window.ready = 1;

// Shared helpers, procedural materials and the merged-geometry builder.
import * as THREE from 'three';
import { mergeGeometries } from './vendor/addons/utils/BufferGeometryUtils.js';

export const clamp = (x, a = 0, b = 1) => Math.min(b, Math.max(a, x));
export const lerp = (a, b, k) => a + (b - a) * k;
export const lerp3 = (a, b, k) => [lerp(a[0], b[0], k), lerp(a[1], b[1], k), lerp(a[2], b[2], k)];
export const ss = (a, b, x) => { const k = clamp((x - a) / (b - a)); return k * k * (3 - 2 * k); };
export const ease = k => { k = clamp(k); return k * k * k * (k * (k * 6 - 15) + 10); };
export const easeOut = k => 1 - Math.pow(1 - clamp(k), 3);
export const back = k => { k = clamp(k) - 1; return 1 + 2.4 * k * k * k + 1.4 * k * k; };
export const hash = n => { const s = Math.sin(n * 127.1 + 311.7) * 43758.5453; return s - Math.floor(s); };
export const noise = (x, seed = 0) => { const i = Math.floor(x), f = x - i, u = f * f * (3 - 2 * f); return lerp(hash(i + seed * 57.3), hash(i + 1 + seed * 57.3), u) * 2 - 1; };
export const rng = seed => { let s = seed; return () => hash(++s * 1.37 + seed); };

function canvasTex(size, draw, srgb = true) {
  const c = document.createElement('canvas'); c.width = c.height = size;
  draw(c.getContext('2d'), size);
  const t = new THREE.CanvasTexture(c); t.wrapS = t.wrapT = THREE.RepeatWrapping;
  t.anisotropy = 4; if (srgb) t.colorSpace = THREE.SRGBColorSpace; return t;
}
const speckle = (g, s, n, lo, hi, a) => { const r = rng(n); for (let i = 0; i < n; i++) { const v = lerp(lo, hi, r()) | 0; g.fillStyle = `rgba(${v},${v},${v},${a})`; const q = 1 + r() * 3; g.fillRect(r() * s, r() * s, q, q); } };
const blotch = (g, s, n, a) => { const r = rng(n + 9); for (let i = 0; i < n; i++) { const x = r() * s, y = r() * s, q = 30 + r() * 90, v = r() > .5 ? 255 : 0; for (const dx of [-s, 0, s]) for (const dy of [-s, 0, s]) { const d = g.createRadialGradient(x + dx, y + dy, 0, x + dx, y + dy, q); d.addColorStop(0, `rgba(${v},${v},${v},${a})`); d.addColorStop(1, `rgba(${v},${v},${v},0)`); g.fillStyle = d; g.fillRect(0, 0, s, s); } } };

const TEX = {
  plain: [8, (g, s) => { g.fillStyle = '#f4f4f4'; g.fillRect(0, 0, s, s); blotch(g, s, 10, .05); speckle(g, s, 1500, 200, 255, .12); }],
  concrete: [10, (g, s) => { g.fillStyle = '#e2e2e2'; g.fillRect(0, 0, s, s); blotch(g, s, 26, .13); speckle(g, s, 6000, 90, 255, .16); }],
  brick: [6, (g, s) => { g.fillStyle = '#8b8b8b'; g.fillRect(0, 0, s, s); const r = rng(4), rows = 12, h = s / rows, w = s / 6; for (let y = 0; y < rows; y++) for (let x = -1; x < 7; x++) { const v = 195 + ((x + 6) % 6 * 13 + y * 29) % 60; g.fillStyle = `rgb(${v},${v},${v})`; g.fillRect(x * w + (y % 2) * w / 2 + 2, y * h + 2, w - 4, h - 4); } speckle(g, s, 4000, 80, 255, .13); }],
  wood: [8, (g, s) => { const n = 6, w = s / n, r = rng(7); for (let i = 0; i < n; i++) { const v = 190 + r() * 60; g.fillStyle = `rgb(${v},${v},${v})`; g.fillRect(0, i * w, s, w); for (let k = 0; k < 26; k++) { g.strokeStyle = `rgba(0,0,0,${.03 + r() * .1})`; g.lineWidth = .6 + r() * 1.6; const y = i * w + r() * w; g.beginPath(); g.moveTo(0, y); g.bezierCurveTo(s * .3, y + 5 * (r() - .5), s * .6, y + 5 * (r() - .5), s, y); g.stroke(); } g.fillStyle = 'rgba(0,0,0,.55)'; g.fillRect(0, i * w, s, 2.5); g.fillRect(r() * s, i * w, 2.5, w); } }],
  tile: [8, (g, s) => { g.fillStyle = '#777'; g.fillRect(0, 0, s, s); for (let y = 0; y < 4; y++) for (let x = 0; x < 4; x++) { const v = (x + y) % 2 ? 235 : 205; g.fillStyle = `rgb(${v},${v},${v})`; g.fillRect(x * s / 4 + 2, y * s / 4 + 2, s / 4 - 4, s / 4 - 4); } blotch(g, s, 14, .1); }],
  asphalt: [12, (g, s) => { g.fillStyle = '#c4c4c4'; g.fillRect(0, 0, s, s); blotch(g, s, 20, .16); speckle(g, s, 16000, 40, 255, .22); }],
  wallpaper: [6, (g, s) => { g.fillStyle = '#dcdcdc'; g.fillRect(0, 0, s, s); for (let i = 0; i < 8; i++) { g.fillStyle = i % 2 ? 'rgba(0,0,0,.13)' : 'rgba(255,255,255,.15)'; g.fillRect(i * s / 8, 0, s / 8, s); } for (let y = 0; y < 8; y++) for (let x = 0; x < 4; x++) { g.fillStyle = 'rgba(0,0,0,.18)'; g.save(); g.translate(x * s / 4 + s / 8 + (y % 2) * s / 8, y * s / 8 + 20); g.rotate(Math.PI / 4); g.fillRect(-7, -7, 14, 14); g.restore(); } blotch(g, s, 24, .14); }],
  carpet: [6, (g, s) => { g.fillStyle = '#ddd'; g.fillRect(0, 0, s, s); speckle(g, s, 22000, 120, 255, .3); }]
};
const texCache = {};
export function texOf(kind) { return texCache[kind] ||= canvasTex(512, TEX[kind][1]); }

export class Builder {
  constructor(name) { this.name = name; this.std = {}; this.em = []; }
  // y is the bottom of the box; colours are sRGB hex; em > 0 makes it emissive (HDR)
  box(w, h, d, x, y, z, color, o = {}) {
    const g = new THREE.BoxGeometry(w, h, d);
    const kind = o.kind || 'plain', sc = 1 / (TEX[kind][0]);
    const p = g.attributes.position, n = g.attributes.normal, uv = g.attributes.uv, col = new Float32Array(p.count * 3);
    const c = new THREE.Color(color), gr = o.grad ?? (h > 1.5 && !o.em ? .72 : 1);
    for (let i = 0; i < p.count; i++) {
      const nx = Math.abs(n.getX(i)), ny = Math.abs(n.getY(i));
      const X = p.getX(i) + x, Y = p.getY(i) + y + h / 2, Z = p.getZ(i) + z;
      if (nx > .5) uv.setXY(i, Z * sc, Y * sc); else if (ny > .5) uv.setXY(i, (o.turn ? Z : X) * sc, (o.turn ? X : Z) * sc); else uv.setXY(i, X * sc, Y * sc);
      const k = (p.getY(i) < 0 ? gr : 1) * (o.em || 1);
      col[i * 3] = c.r * k; col[i * 3 + 1] = c.g * k; col[i * 3 + 2] = c.b * k;
    }
    g.setAttribute('color', new THREE.BufferAttribute(col, 3));
    const e = new THREE.Euler(o.rx || 0, o.ry || 0, o.rz || 0);
    g.applyMatrix4(new THREE.Matrix4().makeRotationFromEuler(e)); g.translate(x, y + h / 2, z);
    if (o.em) this.em.push(g); else { const key = kind + '|' + (o.rough ?? .85) + '|' + (o.noshadow ? 1 : 0); (this.std[key] ||= []).push(g); }
    return this;
  }
  build() {
    const G = new THREE.Group(); G.name = this.name;
    for (const key in this.std) {
      const [kind, rough, ns] = key.split('|');
      const m = new THREE.Mesh(mergeGeometries(this.std[key]), new THREE.MeshStandardMaterial({ map: texOf(kind), vertexColors: true, roughness: +rough, metalness: 0 }));
      m.castShadow = ns === '0'; m.receiveShadow = true; m.name = `${this.name}_${kind}`; G.add(m);
    }
    if (this.em.length) { const m = new THREE.Mesh(mergeGeometries(this.em), new THREE.MeshBasicMaterial({ vertexColors: true })); m.name = this.name + '_emissive'; G.add(m); }
    return G;
  }
}

export function emissiveBox(w, h, d, x, y, z, color, em = 1) {
  const m = new THREE.Mesh(new THREE.BoxGeometry(w, h, d), new THREE.MeshBasicMaterial({ color }));
  m.position.set(x, y + h / 2, z); m.userData.base = new THREE.Color(color); m.material.color.multiplyScalar(em);
  m.userData.set = k => m.material.color.copy(m.userData.base).multiplyScalar(k); return m;
}

// Fake volumetric cone
export function lightCone(r, h, color, a = .12) {
  const g = new THREE.CylinderGeometry(r * .08, r, h, 24, 1, true); g.translate(0, -h / 2, 0);
  const m = new THREE.Mesh(g, new THREE.ShaderMaterial({ transparent: true, depthWrite: false, side: THREE.DoubleSide, blending: THREE.AdditiveBlending,
    uniforms: { c: { value: new THREE.Color(color) }, a: { value: a } },
    vertexShader: 'varying vec2 u;varying vec3 n,v;void main(){u=uv;vec4 p=modelViewMatrix*vec4(position,1.);n=normalMatrix*normal;v=-p.xyz;gl_Position=projectionMatrix*p;}',
    fragmentShader: 'varying vec2 u;varying vec3 n,v;uniform vec3 c;uniform float a;void main(){float f=abs(dot(normalize(n),normalize(v)));gl_FragColor=vec4(c*a*pow(f,1.8)*pow(u.y,1.4),1.);}' }));
  m.renderOrder = 5; return m;
}

// Soft additive/multiply blob on a plane (light pools, contact shadows)
export function blob(w, d, color, a, additive = true) {
  const m = new THREE.Mesh(new THREE.PlaneGeometry(w, d), new THREE.ShaderMaterial({ transparent: true, depthWrite: false, blending: additive ? THREE.AdditiveBlending : THREE.NormalBlending,
    uniforms: { c: { value: new THREE.Color(color) }, a: { value: a } },
    vertexShader: 'varying vec2 u;void main(){u=uv*2.-1.;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',
    fragmentShader: additive ? 'varying vec2 u;uniform vec3 c;uniform float a;void main(){float k=max(0.,1.-length(u));gl_FragColor=vec4(c*a*k*k,1.);}'
      : 'varying vec2 u;uniform vec3 c;uniform float a;void main(){float k=max(0.,1.-length(u));gl_FragColor=vec4(c,a*smoothstep(0.,.8,k));}' }));
  m.rotation.x = -Math.PI / 2; m.renderOrder = 2; return m;
}

// Falling rain, position computed from time in the shader
export function rain(area = [40, 22, 40], count = 1400, opacity = .3) {
  const q = new THREE.PlaneGeometry(.025, 1.1), g = new THREE.InstancedBufferGeometry(); g.index = q.index; g.setAttribute('position', q.attributes.position); g.setAttribute('uv', q.attributes.uv);
  const s = new Float32Array(count * 4), r = rng(5); for (let i = 0; i < s.length; i++) s[i] = r();
  g.setAttribute('s', new THREE.InstancedBufferAttribute(s, 4)); g.instanceCount = count;
  const m = new THREE.Mesh(g, new THREE.ShaderMaterial({ transparent: true, depthWrite: false, side: THREE.DoubleSide, blending: THREE.AdditiveBlending,
    uniforms: { t: { value: 0 }, A: { value: new THREE.Vector3(...area) }, C: { value: new THREE.Vector3() }, o: { value: opacity } },
    vertexShader: `attribute vec4 s;uniform float t;uniform vec3 A,C;varying float v;varying vec2 u;void main(){u=uv;
      vec3 b=vec3(s.x*A.x,mod(s.y*A.y-t*(24.+s.w*10.),A.y),s.z*A.z);b.xz=mod(b.xz-C.xz+A.xz*.5,A.xz)-A.xz*.5+C.xz;
      vec4 p=viewMatrix*vec4(b,1.);p.x+=position.x*(1.+s.w);p.y+=position.y*(.8+s.w*.6);p.x+=position.y*.05;v=(.5+.5*s.w)*smoothstep(1.,5.,-p.z);gl_Position=projectionMatrix*p;}`,
    fragmentShader: 'varying float v;varying vec2 u;uniform float o;void main(){gl_FragColor=vec4(vec3(.55,.68,.9)*o*v*smoothstep(0.,.3,u.y)*smoothstep(1.,.7,u.y),1.);}' }));
  m.frustumCulled = false; m.renderOrder = 6; return m;
}

export function dust(area = [16, 9, 16], count = 160, color = 0xffe2b0, size = 2.4) {
  const g = new THREE.BufferGeometry(), p = new Float32Array(count * 3), r = rng(11); for (let i = 0; i < p.length; i++) p[i] = r();
  g.setAttribute('position', new THREE.BufferAttribute(p, 3));
  const m = new THREE.Points(g, new THREE.ShaderMaterial({ transparent: true, depthWrite: false, blending: THREE.AdditiveBlending,
    uniforms: { t: { value: 0 }, A: { value: new THREE.Vector3(...area) }, c: { value: new THREE.Color(color) }, z: { value: size } },
    vertexShader: `uniform float t,z;uniform vec3 A;varying float a;void main(){vec3 b=fract(position+vec3(sin(t*.11+position.y*20.)*.03+t*.003,t*.006*(.5+position.x),cos(t*.09+position.x*20.)*.03));a=sin(b.y*3.1416)*(.4+.6*sin(t*.8+position.x*40.));vec4 p=modelViewMatrix*vec4((b-vec3(.5,0.,.5))*A,1.);gl_PointSize=clamp(z*14./-p.z,1.,7.);gl_Position=projectionMatrix*p;}`,
    fragmentShader: 'uniform vec3 c;varying float a;void main(){float d=length(gl_PointCoord-.5);gl_FragColor=vec4(c*max(0.,a)*smoothstep(.5,.1,d)*.5,1.);}' }));
  m.frustumCulled = false; m.renderOrder = 6; return m;
}

export function sign(text, w, h, { bg = '#111', fg = '#fff', em = 1.6, font = 900, size = .62, border = null } = {}) {
  const c = document.createElement('canvas'); c.width = 1024; c.height = Math.round(1024 * h / w); const g = c.getContext('2d');
  g.fillStyle = bg; g.fillRect(0, 0, c.width, c.height);
  if (border) { g.strokeStyle = border; g.lineWidth = c.height * .06; g.strokeRect(c.height * .08, c.height * .08, c.width - c.height * .16, c.height * .84); }
  let px = c.height * size; g.direction = /[\u0600-\u06ff]/.test(text) ? 'rtl' : 'ltr'; g.textAlign = 'center'; g.textBaseline = 'middle';
  do { g.font = `${font} ${px}px Cairo`; px *= .94; } while (g.measureText(text).width > c.width * .86);
  g.fillStyle = fg; g.fillText(text, c.width / 2, c.height * .54);
  const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 4;
  const m = new THREE.Mesh(new THREE.PlaneGeometry(w, h), new THREE.MeshBasicMaterial({ map: t })); m.material.color.setScalar(em); m.name = 'sign'; return m;
}

export function screen(w, h, cw = 1280, ch = 720) {
  const c = document.createElement('canvas'); c.width = cw; c.height = ch; const g = c.getContext('2d');
  const t = new THREE.CanvasTexture(c); t.colorSpace = THREE.SRGBColorSpace; t.generateMipmaps = true; t.anisotropy = 4;
  const m = new THREE.Mesh(new THREE.PlaneGeometry(w, h), new THREE.MeshBasicMaterial({ map: t })); m.name = 'screen';
  return { mesh: m, g, c, cw, ch, flush() { t.needsUpdate = true; } };
}

// Render pipeline: scene + planar reflection -> AO -> depth of field -> bloom -> grade.
import * as THREE from 'three';
import { texOf } from './core.js';
const VS = 'varying vec2 u;void main(){u=uv;gl_Position=vec4(position.xy,0.,1.);}';
const GRADE = { // lift, gain, saturation
  violet: [[.012, .004, .03], [1.02, .98, 1.06], 1.14], cold: [[.0, .008, .03], [.92, .99, 1.1], .92], bright: [[.01, .01, .01], [1.02, 1.01, .98], 1.16],
  teal: [[.0, .012, .022], [1.04, .99, .97], 1.08], green: [[.0, .012, .012], [.98, 1.02, .97], .96], red: [[.012, .002, .008], [1.02, .97, .98], .94] };
export class Pipeline {
  constructor(r, W, H) {
    this.r = r; this.W = W; this.H = H; const F = THREE.HalfFloatType; const rt = (w, h, o = {}) => new THREE.WebGLRenderTarget(w, h, { type: F, depthBuffer: false, ...o });
    this.main = rt(W, H, { depthBuffer: true, samples: 4 }); this.main.depthTexture = new THREE.DepthTexture(W, H, THREE.UnsignedIntType);
    this.refl = rt(W >> 1, H >> 1, { depthBuffer: true, generateMipmaps: true, minFilter: THREE.LinearMipmapLinearFilter });
    const w = W >> 1, h = H >> 1; this.half = rt(w, h); this.dof = rt(w, h); this.ao = rt(w, h); this.b1 = rt(w >> 1, h >> 1); this.b2 = rt(w >> 1, h >> 1); this.c1 = rt(w >> 3, h >> 3); this.c2 = rt(w >> 3, h >> 3);
    this.cam = new THREE.OrthographicCamera(-1, 1, 1, -1, 0, 1); this.qs = new THREE.Scene(); this.q = new THREE.Mesh(new THREE.PlaneGeometry(2, 2)); this.q.frustumCulled = false; this.qs.add(this.q); this.rcam = new THREE.PerspectiveCamera();
    const m = (fs, un) => new THREE.ShaderMaterial({ vertexShader: VS, fragmentShader: fs, depthTest: false, depthWrite: false, uniforms: Object.fromEntries(Object.entries(un).map(([k, v]) => [k, { value: v }])) }); const px = (a, b) => new THREE.Vector2(1 / a, 1 / b);
    const LIN = 'uniform sampler2D D;uniform float n,f;float lz(vec2 p){float d=texture2D(D,p).x*2.-1.;return 2.*n*f/(f+n-d*(f-n));}';
    this.mHalf = m(`varying vec2 u;uniform sampler2D T;${LIN}uniform float foc,ap;uniform vec2 px;void main(){vec3 c=(texture2D(T,u+px*vec2(.5,.5)).rgb+texture2D(T,u+px*vec2(-.5,.5)).rgb+texture2D(T,u+px*vec2(.5,-.5)).rgb+texture2D(T,u-px*.5).rgb)*.25;float z=lz(u);gl_FragColor=vec4(min(c,vec3(24.)),clamp((z-foc)/z*ap,-1.,1.));}`, { T: null, D: null, n: .1, f: 300, foc: 10, ap: 0, px: px(W, H) });
    this.mDof = m(`varying vec2 u;uniform sampler2D T;uniform vec2 px;void main(){vec4 c=texture2D(T,u);vec3 a=c.rgb;float w=1.;for(int i=1;i<22;i++){float q=float(i),r=sqrt(q/21.)*13.,t=q*2.39996;vec2 o=vec2(cos(t),sin(t))*r;vec4 s=texture2D(T,u+o*px);float k=s.a<0.?abs(s.a):min(abs(s.a),max(abs(c.a),0.));float g=smoothstep(r-2.,r+2.,k*13.);a+=s.rgb*g;w+=g;}gl_FragColor=vec4(a/w,abs(c.a));}`, { T: null, px: px(w, h) });
    this.mAO = m(`varying vec2 u;${LIN}uniform vec2 px;uniform float th,as,str;vec3 P(vec2 p){float z=lz(p);return vec3((p*2.-1.)*vec2(as,1.)*th*z,-z);}void main(){vec3 p=P(u);vec3 dx=dFdx(p),dy=dFdy(p);vec3 N=normalize(cross(dx,dy));float s=0.;float a0=fract(52.9829189*fract(dot(gl_FragCoord.xy,vec2(.06711056,.00583715))))*6.2831;float R=1.3;float sr=min(R/(-p.z*th)*.5,.16);for(int i=0;i<9;i++){float q=(float(i)+.5)/9.;float t=a0+float(i)*2.39996;vec2 o=vec2(cos(t)/as,sin(t))*sr*q;vec3 v=P(u+o)-p;float d=length(v);s+=max(0.,dot(v,N)/(d+.001)-.12)*smoothstep(R*1.6,R*.3,d);}float a=1.-clamp(s/9.*2.4,0.,1.);gl_FragColor=vec4(vec3(mix(1.,a,str*smoothstep(90.,30.,-p.z))),1.);}`, { D: null, n: .1, f: 300, px: px(w, h), th: 1, as: W / H, str: 1 });
    this.mBr = m('varying vec2 u;uniform sampler2D T;uniform vec2 px;void main(){vec3 c=vec3(0.);for(int y=-1;y<2;y+=2)for(int x=-1;x<2;x+=2)c+=texture2D(T,u+vec2(x,y)*px).rgb;c*=.25;float l=max(c.r,max(c.g,c.b));gl_FragColor=vec4(c*smoothstep(.75,1.9,l),1.);}', { T: null, px: px(w, h) });
    this.mBl = m('varying vec2 u;uniform sampler2D T;uniform vec2 d;void main(){vec3 c=texture2D(T,u).rgb*.2;c+=(texture2D(T,u+d*1.4).rgb+texture2D(T,u-d*1.4).rgb)*.2;c+=(texture2D(T,u+d*3.3).rgb+texture2D(T,u-d*3.3).rgb)*.13;c+=(texture2D(T,u+d*5.2).rgb+texture2D(T,u-d*5.2).rgb)*.07;gl_FragColor=vec4(c,1.);}', { T: null, d: new THREE.Vector2() });
    this.mF = m(`varying vec2 u;uniform sampler2D T,H,A,B,C;uniform vec2 px;uniform float ex,vig,gr,ca,gl,fade,sat,t,bl,red,hasD,flashW;uniform vec3 lift,gain;
      float h(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
      vec3 aces(vec3 x){x*=1.02;return clamp((x*(2.51*x+.03))/(x*(2.43*x+.59)+.14),0.,1.);}
      vec3 S(vec2 p){vec3 c=texture2D(T,p).rgb;if(hasD>.5){vec4 d=texture2D(H,p);c=mix(c,d.rgb,smoothstep(.10,.42,d.a));}return c;}
      void main(){vec2 p=u;float T0=floor(t*22.);if(gl>0.){float r=floor(p.y*(14.+h(vec2(T0,3.))*40.));float k=h(vec2(r,T0));if(k<gl*.55)p.x+=(h(vec2(r+7.,T0))-.5)*.22*gl;if(h(vec2(T0,9.))<gl*.3)p.y=fract(p.y+(h(vec2(T0,5.))-.5)*.1*gl);}
      vec2 q=p-.5;float cc=ca+gl*.014;vec2 o=q*cc+vec2(gl*.006,0.);vec3 c=vec3(S(p+o).r,0.,0.);if(cc>.0004){c.g=S(p).g;c.b=S(p-o).b;}else c=S(p);
      vec2 e=px*2.;float ao=(texture2D(A,p+e).r+texture2D(A,p-e).r+texture2D(A,p+vec2(e.x,-e.y)).r+texture2D(A,p+vec2(-e.x,e.y)).r)*.25;c*=ao;
      c+=texture2D(B,p).rgb*.5*bl+texture2D(C,p).rgb*.55*bl;c*=ex;c=aces(c);c=c*gain+lift*(1.-c);float l=dot(c,vec3(.2126,.7152,.0722));c=mix(vec3(l),c,sat);c=mix(c,vec3(l*1.25+.02,l*.12,l*.1),red);
      c=pow(max(c,0.),vec3(1./2.2));c=mix(c,c*c*(3.-2.*c),.12);c*=1.-vig*smoothstep(.28,.95,length(q*vec2(1.12,1.)));if(gl>0.&&h(floor(p*vec2(30.,60.))+T0)<gl*.05)c=1.-c;if(gl>0.)c*=1.-.25*gl*step(.5,fract(p.y*270.));
      c=mix(c,vec3(.93,.96,1.),flashW);c+=(h(u*vec2(1920.,1080.)+fract(t)*61.)-.5)*gr;gl_FragColor=vec4(c*(1.-fade),1.);}`,
      { T: null, H: null, A: null, B: null, C: null, px: px(w, h), ex: 1, vig: .55, gr: .035, ca: .0012, gl: 0, fade: 0, sat: 1, t: 0, bl: 1, red: 0, hasD: 0, flashW: 0, lift: new THREE.Vector3(), gain: new THREE.Vector3(1, 1, 1) });
  }
  pass(mat, to) { this.q.material = mat; this.r.setRenderTarget(to); this.r.render(this.qs, this.cam); }
  groundMat(env) {
    if (env.ground.material?.userData.ok) return; const R = env.reflect; const tx = texOf(R.kind).clone(); tx.repeat.set(1, 1);
    const m = new THREE.MeshStandardMaterial({ color: R.color, roughness: .8 }); m.userData.ok = 1; const self = this; const plain = texOf(R.kind), wet = texOf('concrete');
    m.onBeforeCompile = s => { Object.assign(s.uniforms, { rT: { value: self.refl.texture }, gT: { value: plain }, wT: { value: wet }, rS: { value: R.strength }, rP: { value: new THREE.Vector2(1 / self.W, 1 / self.H) } });
      s.vertexShader = s.vertexShader.replace('#include <common>', '#include <common>\nvarying vec3 wP;').replace('#include <begin_vertex>', '#include <begin_vertex>\nwP=(modelMatrix*vec4(position,1.)).xyz;');
      s.fragmentShader = s.fragmentShader.replace('#include <common>', '#include <common>\nvarying vec3 wP;uniform sampler2D rT,gT,wT;uniform float rS;uniform vec2 rP;').replace('#include <map_fragment>', 'vec3 gC=texture2D(gT,wP.xz/9.).rgb;diffuseColor.rgb*=gC;')
        .replace('#include <opaque_fragment>', `float wl=smoothstep(.36,.62,texture2D(wT,wP.xz/47.).r*.6+texture2D(wT,wP.zx/19.).r*.5-.42);vec2 sp=gl_FragCoord.xy*rP;sp.y=1.-sp.y;vec2 rj=(gC.rg-.6)*.022*(1.4-wl);vec3 rc=textureLod(rT,sp+rj,mix(3.4,1.,wl)).rgb;vec3 vd=normalize(vViewPosition);float fr=pow(1.-clamp(dot(vd,normalize(vNormal)),0.,1.),2.2);outgoingLight=outgoingLight*(1.-.35*wl*rS)+min(rc,vec3(6.))*rS*(.12+.88*fr)*mix(.35,1.,wl);\n#include <opaque_fragment>`); };
    env.ground.material = m; env.ground.updateMatrixWorld();
  }
  render(env, cam, fx) {
    const r = this.r, sc = env.scene; r.toneMapping = THREE.NoToneMapping;
    if (env.reflect) { this.groundMat(env); const rc = this.rcam; rc.copy(cam); const d = new THREE.Vector3(); cam.getWorldDirection(d); rc.position.set(cam.position.x, -cam.position.y, cam.position.z); rc.up.set(0, 1, 0); rc.lookAt(cam.position.x + d.x, -cam.position.y - d.y, cam.position.z + d.z); rc.updateMatrixWorld(); env.ground.visible = false; r.setRenderTarget(this.refl); r.render(sc, rc); env.ground.visible = true; r.shadowMap.autoUpdate = false; }
    r.setRenderTarget(this.main); r.render(sc, cam); r.shadowMap.autoUpdate = true;
    const D = this.main.depthTexture, U = (m, o) => { for (const k in o) m.uniforms[k].value = o[k]; }; const ap = (fx.ap ?? 1.2) * .62;
    U(this.mHalf, { T: this.main.texture, D, n: cam.near, f: cam.far, foc: fx.focus || 10, ap }); this.pass(this.mHalf, this.half);
    if (ap > 0) { U(this.mDof, { T: this.half.texture }); this.pass(this.mDof, this.dof); }
    U(this.mAO, { D, n: cam.near, f: cam.far, th: Math.tan(cam.fov * Math.PI / 360), str: env.ao }); this.pass(this.mAO, this.ao);
    U(this.mBr, { T: this.half.texture }); this.pass(this.mBr, this.b1); const v = this.mBl.uniforms.d.value;
    for (let i = 0; i < 1; i++) { U(this.mBl, { T: this.b1.texture }); v.set(1 / this.b1.width, 0); this.pass(this.mBl, this.b2); U(this.mBl, { T: this.b2.texture }); v.set(0, 1 / this.b1.height); this.pass(this.mBl, this.b1); }
    U(this.mBl, { T: this.b1.texture }); v.set(1 / this.c1.width, 0); this.pass(this.mBl, this.c1); U(this.mBl, { T: this.c1.texture }); v.set(0, 1 / this.c1.height); this.pass(this.mBl, this.c2); U(this.mBl, { T: this.c2.texture }); v.set(2 / this.c1.width, 0); this.pass(this.mBl, this.c1); U(this.mBl, { T: this.c1.texture }); v.set(0, 2 / this.c1.height); this.pass(this.mBl, this.c2);
    const g = GRADE[env.grade] || GRADE.cold; U(this.mF, { T: this.main.texture, H: this.dof.texture, hasD: ap > 0 ? 1 : 0, A: this.ao.texture, B: this.b1.texture, C: this.c2.texture, ex: env.exposure * (fx.ex ?? 1), gl: fx.glitch || 0, fade: fx.fade || 0, t: fx.t % 100, red: fx.red || 0, vig: fx.vig ?? .42, sat: g[2] * (fx.sat ?? 1), ca: fx.ca ?? .0012, flashW: fx.white || 0, gr: fx.grain ?? .035, bl: fx.bloom ?? 1 }); this.mF.uniforms.lift.value.set(...g[0]); this.mF.uniforms.gain.value.set(...g[1]); this.pass(this.mF, null);
  }
}

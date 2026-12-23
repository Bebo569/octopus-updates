"""Original score, sound effects and final mix. Everything here is synthesised from scratch (no samples)."""
import json, os, subprocess, sys
import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve, resample_poly
from scipy.ndimage import maximum_filter1d, uniform_filter1d
from timeline import ROOT, SR, decode
OUT = os.path.dirname(ROOT); TL = json.load(open(os.path.join(ROOT, 'timeline.json'), encoding='utf-8')); SH = {s['id']: s for s in json.load(open(os.path.join(ROOT, 'shots.json')))}
I = {i['id']: i for i in TL['items']}; DUR = TL['duration']; N = int(DUR * SR) + SR; R = np.random.default_rng(404)
def at(i, k=0, d=0):
    it = I[i]
    if 'map' in it and 0 < k < 1: m = np.array(it['map']); return float(np.interp(k, m[:, 0], m[:, 1])) + d
    return it['s'] + (it['e'] - it['s']) * k + d
T = lambda d: np.arange(int(d * SR)) / SR
def filt(x, f, kind='low', o=2): return sosfilt(butter(o, np.array(f) / (SR / 2), kind, output='sos'), x, axis=0)
noise = lambda d: R.standard_normal(int(d * SR))
def env(n, a, r, p=1.0):
    e = np.ones(n); a, r = min(n, int(a * SR)), min(n, int(r * SR))
    if a: e[:a] = np.linspace(0, 1, a) ** p
    if r: e[-r:] *= np.linspace(1, 0, r) ** p
    return e
def st(x, pan=0.0): return x if x.ndim == 2 else np.stack([x * np.cos((pan + 1) * np.pi / 4), x * np.sin((pan + 1) * np.pi / 4)], 1) * 1.2
def ir(d, bright=6000): n = int(d * SR); t = np.arange(n) / SR; h = R.standard_normal((n, 2)) * np.exp(-t * 6.9 / d)[:, None]; h[:int(.012*SR)] *= .1; h = filt(h, bright); return h / np.sqrt((h ** 2).sum(0))
HALL, ROOM, BIG = ir(2.8, 5000), ir(.5, 7000), ir(5, 3000)
def rev(x, h, wet=.3, tail=True): x = st(x); w = np.stack([fftconvolve(x[:, c], h[:, c]) for c in (0, 1)], 1); w[:len(x)] = w[:len(x)] * wet + x * (1 - wet * .5); w[len(x):] *= wet; return w
def put(bus, x, t, g=1.0, pan=0.0):
    x = st(x, pan); i = int(t * SR); j = 0
    if i < 0: j, i = -i, 0
    n = min(len(x) - j, len(bus) - i)
    if n > 0: bus[i:i+n] += x[j:j+n] * g
hz = lambda m: 440 * 2 ** ((m - 69) / 12)
def saw(f, d, ph=0):  # band-limited
    t = T(d); y = np.zeros(len(t)); k = 1
    while k * f < 7000 and k < 26: y += np.sin(2*np.pi*k*f*t + ph * k) / k; k += 1
    return y
def pad(ms, d, cut=900, a=2, r=2.5, det=.004):
    y = np.zeros((int(d * SR), 2)); t = T(d)
    for m in ms:
        for c in (0, 1):
            for q in (-1, 1): y[:, c] += saw(hz(m) * (1 + q * det * (1 + .4 * c)), d, R.random() * 6)
    y = filt(y, cut); return y * (env(len(y), a, r) * (.8 + .2 * np.sin(2*np.pi*.17*t)))[:, None] / (len(ms) * 2.4)
def strings(ms, d, trem=11, cut=3200, a=1.5, r=.6):
    y = pad(ms, d, cut, a, r, .006); t = T(d); return y * (.6 + .4 * np.sin(2*np.pi*trem*t + 2*np.sin(3*t)))[:, None]
def piano(m, d=3.2, v=1.0):
    t = T(d); f = hz(m); y = sum(np.sin(2*np.pi*f*k*np.sqrt(1+.0004*k*k)*t) * np.exp(-t*(1.1+.55*k)) / k**1.25 for k in range(1, 9)); y += filt(noise(d), [800, 3000], 'band') * np.exp(-t*90) * .3; return y * env(len(y), .003, .3) * v * .5
def box(m, d=2.2, wob=0):
    t = T(d); f = hz(m); p = 2*np.pi*f*t + wob*np.sin(2*np.pi*4.3*t); return (np.sin(p)*np.exp(-t*2.4) + .45*np.sin(p*2.76)*np.exp(-t*6) + .2*np.sin(p*5.4)*np.exp(-t*12)) * env(len(t), .002, .1) * .4
def drone(m, d, a=2, r=2): t = T(d); f = hz(m); y = np.sin(2*np.pi*f*t + .8*np.sin(2*np.pi*f*.5*t)) + .5*np.sin(2*np.pi*f*1.006*t) + .35*filt(noise(d), [60, 220], 'band'); return y * env(len(y), a, r) * .4
def heart(g=1): t = T(.9); b = lambda t0, f: np.where(t > t0, np.sin(2*np.pi*(f*(t-t0) + 26*(1-np.exp(-(t-t0)*22))/22)) * np.exp(-np.clip(t-t0, 0, 9)*15), 0); return (b(0, 44) + .7*b(.24, 40)) * g
def tick(): t = T(.06); return filt(noise(.06), [2500, 6000], 'band') * np.exp(-t*110)
# ---------------------------------------------------------------- effects
def impact(d=3.5, hard=1): t = T(d); y = np.sin(2*np.pi*(34*t + 80*(1-np.exp(-t*13))/13)) * np.exp(-t*1.7) * 1.1 + filt(noise(d), 900) * np.exp(-t*5) * .7 * hard + filt(noise(d), [1500, 6000], 'band') * np.exp(-t*24) * .5 * hard; return rev(np.tanh(y*1.5), HALL, .35)
def riser(d): t = T(d); k = t/d; f = 90*2**(k*3.4); n = noise(d); lo, hi = filt(n, [300, 1200], 'band'), filt(n, [2500, 9000], 'band'); y = (lo*(1-k) + hi*k)*k**2*.7 + np.sin(2*np.pi*np.cumsum(f)/SR)*k**2.4*.3 + np.sin(2*np.pi*np.cumsum(f*1.06)/SR)*k**2.4*.25; return rev(y*env(len(y), .01, .02), HALL, .25)
def whoosh(d=.7): t = T(d); y = filt(noise(d), [400, 3000], 'band') * np.sin(np.pi*t/d)**2.5; return y*.7
def glitch(d=.5): n = int(d*SR); y = np.zeros(n); i = 0
def glitch(d=.5):
    n = int(d*SR); y = np.zeros(n); i = 0
    while i < n:
        l = int(R.uniform(.008, .05)*SR); t = np.arange(l)/SR; c = R.integers(0, 4); f = R.choice([180, 420, 990, 1700, 3100])
        s = np.sign(np.sin(2*np.pi*f*t)) * .35 if c == 0 else R.standard_normal(l)*.35 if c == 1 else np.sin(2*np.pi*f*t*(1+t*20))*.5 if c == 2 else np.zeros(l)
        y[i:i+l] = s[:n-i]; i += l
    return filt(np.round(y*10)/10, 8000) * env(n, .002, .03)
def thunder(d=6): t = T(d); y = filt(noise(d), 160, o=3)*3.2*np.exp(-t*.75)*(.6+.4*np.abs(uniform_filter1d(noise(d), 9000)*60).clip(0, 1.6)) + filt(noise(d), [300, 2500], 'band')*np.exp(-t*7)*.55; return rev(np.tanh(y*env(len(y), .02, 1.5)), BIG, .3)
def rainbed(d, close=1.0): y = np.stack([filt(noise(d), [500, 7000], 'band')*.16 + filt(noise(d), 500)*.12 for _ in range(2)], 1); p = np.zeros(int(d*SR)); n = int(d*70*close); idx = R.integers(0, len(p)-1, n); p[idx] = R.uniform(.2, 1, n)*R.choice([-1, 1], n); p = filt(p, [1800, 6000], 'band')*2.2; return y + st(p)
def step(surf='road', heavy=0): d = .24; t = T(d); lo = {'road': 150, 'wood': 105, 'hall': 130, 'grass': 90}[surf]; y = np.sin(2*np.pi*(lo*t*(1-t)))*np.exp(-t*38)*(.8+heavy) + filt(noise(d), {'road': [900, 4200], 'wood': [300, 1400], 'hall': [700, 3000], 'grass': [1500, 6000]}[surf], 'band')*np.exp(-t*(44 if surf != 'grass' else 24))*.55; return y*R.uniform(.8, 1)
def key(): t = T(.05); return filt(noise(.05), [1500, 5500], 'band')*np.exp(-t*130)*.5
def click(): return np.concatenate([key()*1.6, np.zeros(int(.05*SR)), key()*.9])
def ding(ms=(83, 88), g=.11): y = np.zeros(int(1.2*SR)); [y.__setitem__(slice(int(i*g*SR), None), y[int(i*g*SR):] + (box(m, 1.2))[:len(y)-int(i*g*SR)]) for i, m in enumerate(ms)]; return y
def hum(d, f=60): t = T(d); return (np.sin(2*np.pi*f*t)*.3 + np.sin(2*np.pi*2*f*t)*.18 + np.sin(2*np.pi*8*f*t)*.03 + filt(noise(d), [150, 900], 'band')*.13)*env(len(t), .4, .4)
def creak(d=1.6): t = T(d); f = 260 + 120*np.sin(2*np.pi*.7*t) + 60*uniform_filter1d(noise(d), 4000)*60; p = np.cumsum(f)/SR; y = np.sign(np.sin(2*np.pi*p))*(np.sin(2*np.pi*23*t+3*np.sin(5*t)) > .1); return rev(filt(y, [500, 2600], 'band')*np.sin(np.pi*t/d)*.35, HALL, .3)
def clunk(): t = T(.5); return rev(np.sin(2*np.pi*70*t)*np.exp(-t*20) + filt(noise(.5), [600, 3500], 'band')*np.exp(-t*50)*.8, HALL, .4)
def screech(d=2.5): return rev(strings([85, 86, 87, 91, 92], d, 14, 6500, .03, .8)*1.4, HALL, .3)
def poweroff(): t = T(1.1); f = 1400*np.exp(-t*4.5)+40; return np.sin(2*np.pi*np.cumsum(f)/SR)*np.exp(-t*2.6)*.6 + filt(noise(1.1), [100, 900], 'band')*np.exp(-t*9)*.8
def wind(d): m = uniform_filter1d(noise(d), 24000); m = m/np.abs(m).max(); return np.stack([filt(noise(d), [180, 620], 'band')*(.55+.45*m), filt(noise(d), [200, 700], 'band')*(.55+.45*m[::-1])], 1)*.5

def music():
    b = np.zeros((N, 2)); S = TL['scenes']; q = lambda i: S[str(i)]['s']
    def seq(fn, notes, t0, dt, g, wet=.4): [put(b, rev(fn(m), HALL, wet), t0 + i*dt, g, .3*np.sin(i*1.7)) for i, m in enumerate(notes) if m]
    motif = [74, None, 77, 81, None, 76, None, None]  # D F A E – "Last Player" theme
    # 1: calm night -> unease -> title
    t1, tn, tt = 0, at('b1_notif'), at('nt'); put(b, rev(pad([38, 50, 57, 62, 65], tn+1.5, 800, 3, 2), HALL, .3), t1, .5); seq(box, motif*2, 2.2, .62, .33); seq(box, [74, 77, 76, 69], at('n2'), .9, .3)
    lob = SH['s1_lobby']; seq(lambda m: filt(np.sign(box(m, .22))*.12, 1800), [69, 72, 76, 72, 74, 77, 81, 77, 76, 72, 69, 72, 74, 76, 77, 81, 79, 76], lob['s'], .165, .3, .2)
    put(b, rev(drone(26, at('b1_click')-tn+2, 1.5, .5), HALL, .2), tn, .5); put(b, rev(pad([50, 53, 57, 61], at('b1_click')-tn+1, 700, 3, 1), HALL, .3), tn+.5, .42)
    k = at('n3')
    while k < at('b1_click', 1): put(b, tick(), k, .32, .4*(-1)**int(k*2)); k += .5
    put(b, rev(pad([26, 38, 41, 45, 50, 53], 7, 1500, .02, 4), HALL, .4), tt-.4, .85); seq(box, [74, 77, 81, 76, 75], at('nt', .42), .55, .4, .6)
    # 2: abandoned city
    a, e = q(2), at('u1', 0, -.6); put(b, rev(pad([38, 45, 52, 53], e-a, 520, 4, .4), BIG, .4), a, .62); put(b, drone(26, e-a, 3, .3), a, .33)
    for i, m in enumerate([62, 65, 69, 64, 61, 62, 57, 56]): put(b, rev(piano(m), BIG, .5), a+1.2+i*2.6, .42, -.2)
    k, dt = at('b2_list'), .95
    while k < e: put(b, heart(), k, .7*np.clip((k-at('b2_list'))/8+.35, 0, 1)); k += dt; dt = max(.55, dt*.975)
    put(b, rev(strings([74, 75, 81], e-at('y4'), 9, 2600, 6, .1), HALL, .3), at('y4'), .3)
    rv = at('b2_rev'); put(b, drone(25, 4.5, .2, 1), at('u1'), .6); put(b, screech(3), rv+.15, .5); r0, r1 = at('k5'), at('b2_run', 1)
    k = r0
    while k < r1: put(b, rev(impact(.35, .2)[:int(.35*SR)], ROOM, .2), k, .5); put(b, tick(), k+.14, .4); k += .28
    put(b, rev(strings([50, 57, 62, 63], r1-r0+.6, 7, 1900, .2, .8), HALL, .3), r0, .6)
    # 3: house 404
    a, e = q(3), at('b3_flick'); put(b, rev(drone(24, e-a, 3, .6), HALL, .2), a, .5); put(b, rev(pad([36, 43, 48, 51, 54], e-a, 480, 4, .4), BIG, .4), a, .55)
    for i, m in enumerate([72, 75, 78, 74, None, 71, 72, None]*2): 
        if m: put(b, rev(box(m-.35, 2.4, .5), BIG, .55), a+2+i*1.35, .28, .3)
    k = at('n9')
    while k < e: put(b, tick(), k, .22, .5*(-1)**int(k)); k += 1.0
    e2 = q(4); u = at('u2', 0, -.4); put(b, drone(25, e2-u, .3, .4), u, .55); put(b, rev(strings([61, 62, 68], e2-at('n11')+.3, 8, 1700, 3, .3), HALL, .35), at('n11'), .5); k = at('n11')
    while k < e2-.5: put(b, heart(), k, .75); k += .9
    # 4: corridor
    a = q(4); e = at('k7'); put(b, rev(drone(23, e-a+1, 1, 1), BIG, .3), a, .6); put(b, rev(pad([35, 47, 48, 54], e-a, 420, 5, .8), BIG, .4), a, .55); put(b, rev(strings([71, 72, 78], e-at('n12', .5), 10, 2600, 5, .15), HALL, .3), at('n12', .5), .42); k, dt = at('n12', .8), 1.0
    while k < e: put(b, heart(), k, .85); k += dt; dt *= .96
    y = at('y7')  # sad confession theme
    for i, ch in enumerate([[50, 57, 62, 65], [46, 53, 58, 65], [41, 53, 57, 60], [45, 52, 57, 61]]): d = (at('k8')-y)/4; put(b, rev(pad(ch, d+1.6, 850, .8, 1.5), HALL, .4), y+i*d, .55); [put(b, rev(piano(m), HALL, .45), y+i*d+j*d/4, .4) for j, m in enumerate([ch[3]+12, ch[2]+12, ch[1]+12, ch[2]+12])]
    c = at('y8', .5); e = at('b4_end', 1); put(b, rev(pad([25, 37, 38, 44], e-c+.4, 900, .03, .4), BIG, .4), c, .75); put(b, rev(strings([68, 69, 74, 75], e-at('b4_imp')+.2, 12, 3000, 2.5, .15), HALL, .3), at('b4_imp'), .42)
    # 5: last player
    v = at('n16', .66); o = at('b5_off', 0, -.35); put(b, rev(drone(23, o-v, .1, .1), HALL, .2), v, .6); k, dt = at('n17'), .5
    while k < o: put(b, tick(), k, .5); put(b, heart(), k, .55) if int((k-at('n17'))/dt) % 2 == 0 else None; k += dt; dt = max(.2, dt*.965)
    put(b, rev(strings([62, 63, 69, 70], o-at('n17'), 13, 2800, 5, .05), HALL, .2), at('n17'), .5)
    a, e = at('n18'), at('b5_req'); put(b, rev(pad([38, 50, 57, 62, 65], e-a, 700, 2.5, 1), HALL, .35), a, .5); seq(box, motif+[74, None, 77, 80, None, 75], a+.6, .75, .3, .5)
    z = at('b5_zoom'); put(b, rev(drone(24, z-e+3.6, 1, .1), BIG, .3), e, .6); put(b, rev(pad([36, 43, 48, 49, 54], z-e+3.4, 620, 3, .1), BIG, .4), e, .55); put(b, rev(strings([72, 73, 79], z-at('n20')+3.4, 9, 2400, 7, .1), HALL, .3), at('n20'), .4)
    k = at('n21')
    while k < z+3.4: put(b, heart(), k, .9); k += .72
    f = at('b5_zoom', 1); put(b, rev(drone(26, DUR-f-.4, .3, 2.4), BIG, .3), f, .5); put(b, rev(pad([38, 45, 53], DUR-f-.6, 500, 1.5, 2.4), BIG, .4), f, .45); seq(lambda m: box(m, 2.4, .35), [74, 77, 81, 76, 75], at('n22', .3), .85, .36, .6)
    return b

def sfx():
    b = np.zeros((N, 2)); S = TL['scenes']; s, e = lambda i: SH[i]['s'], lambda i: SH[i]['e']
    def bed(x0, x1, y, g, f=.25): d = x1-x0; x = y(d); put(b, x*env(len(x), f, f)[:, None] if x.ndim == 2 else x*env(len(x), f, f), x0, g)
    inside = lambda d: filt(rainbed(d, .5), 1600)*1.5; quiet = lambda d: hum(d, 55)
    t_title = SH['s1_title']['s']; bed(0, t_title, inside, .5, .8); bed(0, t_title, quiet, .1)
    bed(t_title, at('b2_run', 1, -.2), rainbed, .3, .4); bed(t_title, at('b2_run', 1), wind, .3, .6)
    hs = s('s3_path'); hi = s('s3_enter'); h4 = TL['scenes']['4']['s']; bed(hs, hi, rainbed, .45, .5); bed(hs, hi, wind, .35, .5); bed(hi, h4, inside, .3); bed(hi, at('b3_end'), lambda d: hum(d, 100), .13)
    off = s('s5_off'); bed(h4, off, lambda d: wind(d)*.8, .4, .5); L0 = at('b4_lights', 0, .9); bed(h4, L0+2.7, lambda d: hum(d, 120), .16); z = s('s5_back'); fe = s('s5_final'); bed(z, fe, inside, .55, .8); bed(z, fe, quiet, .1)
    for i, f in enumerate(TL['flashes']): put(b, thunder(), f+.25, .62 if i in (0, 3, 5, 11) else .4, .3*(-1)**i)
    def steps(a, z, sp, surf, g, wet, run=0, pan=0, off=0, dist0=0):
        per = np.pi/(.95 if run else 1.25)/sp; k = a+off
        while k < z: put(b, rev(step(surf), HALL if wet > .25 else ROOM, wet), k, g*R.uniform(.8, 1.1), pan+R.uniform(-.15, .15)); k += per
    for o, p in ((0, -.2), (.31, .25)):
        steps(s('s2_walk'), e('s2_walk'), 3.4, 'road', .4, .2, 0, p, o); steps(s('s2_street'), e('s2_street'), 3, 'road', .32, .25, 0, p, o); steps(s('s2_run'), e('s2_run'), 14, 'road', .5, .2, 1, p, o*.4)
        steps(s('s3_path'), e('s3_path'), 4.2, 'grass', .4, .1, 0, p, o); steps(s('s3_door'), e('s3_door'), 1.8*1.25, 'wood', .55, .15, 0, p, o); steps(s('s3_enter')+.1, s('s3_enter')+4.6, 2.6, 'wood', .55, .2, 0, p, o); steps(s('s4_corr')+.1, s('s4_corr')+1.6, 2.4, 'hall', .5, .4, 0, p, o)
    steps(s('s4_k7'), s('s4_k7')+.85, 5, 'hall', .6, .35, 1)
    k = at('n13')
    while k < at('b4_walk', 1): put(b, rev(step('hall', 1.4), BIG, .5), k, .95); k += .98
    for n in range(26):  # keyboard
        k = R.uniform(.8, t_title-9); 
        if s('s1_lobby') < k < e('s1_lobby') or s('s1_y1') < k < e('s1_y1'): continue
        put(b, rev(key(), ROOM, .2), k, .3, .1)
    put(b, rev(ding((76, 83, 88)), ROOM, .25), at('b1_notif', 0, .15), .75); put(b, glitch(.35), at('b1_notif', 0, .2), .25); put(b, whoosh(.4), at('k2'), .4); put(b, glitch(.3), at('k2', .3), .18)
    c = at('b1_click', 0, -.1); put(b, click(), c, .9); put(b, riser(t_title-c+.05), c, .75); put(b, glitch(1.6), c+.8, .3); put(b, impact(), t_title, .55); put(b, impact(4.5), at('nt', 0, -.35), .9); put(b, impact(3), at('nt', .42), .7); put(b, glitch(.45), at('nt', .42), .35); put(b, whoosh(.6), at('b1_title', 1, -.5), .5)
    a = at('b2_arrive'); put(b, glitch(.7), a+.7, .45); put(b, whoosh(1.1), a, .5); put(b, ding((72, 79), .07), at('b2_list', 0, -.3), .35); put(b, whoosh(.4), at('b2_list', 0, -.35), .4); put(b, rev(ding((61, 60)), HALL, .4), at('b2_list', 0, .8), .6); put(b, glitch(.4), at('b2_list', 0, .8), .35); put(b, glitch(.4), at('y4', .8), .35); m = at('y5', .3)
    for j in range(4): put(b, rev(ding((86,)), HALL, .4), m+j*1.05, .22)
    u = at('u1', 0, -.55); put(b, riser(2.2), u-2.2, .5); put(b, impact(4), u, 1); put(b, glitch(.5), u, .5); r = at('b2_rev'); put(b, glitch(.5), r+.1, .6); put(b, impact(3), r+.15, .8); put(b, glitch(.45), r+2.95, .5); put(b, whoosh(.5), at('b2_run'), .5)
    put(b, rev(glitch(.25), ROOM, .2), at('n8', .8), .2); put(b, creak(2), at('b3_door', 0, .1), .9); put(b, rev(step('wood', 1), HALL, .4), e('s3_door')-.1, .7)
    k = np.ceil(s('s3_enter')/1.25)*1.25  # photo shutter
    while k < at('b3_flick'): put(b, click(), k, .5 if s('s3_photos') < k < e('s3_photos') else .22); k += 1.25
    f = at('b3_flick'); bed(f, at('u2', 0, -.4), lambda d: filt(noise(d), [1000, 9000], 'band')*.4, .5, .02); put(b, glitch(1.2), f, .5); u = at('u2', 0, -.4); put(b, impact(4), u, 1); put(b, glitch(.5), u, .5); put(b, clunk(), at('b3_end', 0, .35), .9); put(b, poweroff(), at('b3_end', 0, .35), .5)
    for j in range(9): put(b, clunk(), L0+(8-j)*.28+(.5 if j == 0 else 0), .35+.07*(8-j) if j else 1.1)
    put(b, impact(3), L0+8*.28+.5, .6); v = at('n12', .84); put(b, riser(2), v-2.2, .45); put(b, impact(4), v-.2, .9); put(b, glitch(.5), v-.2, .5); put(b, glitch(.4), at('n13', .85), .4); put(b, whoosh(.5), at('k7'), .4)
    c = at('y8', .5); put(b, impact(4), c, .8); put(b, glitch(.4), c, .4); put(b, impact(4.5), at('b4_imp'), .8); put(b, riser(2.6), at('b4_end', 1)-2.6, .5); v = at('n16', .66); put(b, glitch(.9), v, .7); put(b, whoosh(.8), v, .7); put(b, impact(4), v+.1, .8); u = at('u3', 0, -.5); put(b, impact(4), u, .9); put(b, glitch(.5), u, .5)
    for k in (.36, .45, .56, .595, .63, .66, .69, .715): put(b, click(), at('n17', k), .9); put(b, rev(ding((50, 49), .05), ROOM, .2), at('n17', k)+.04, .4)
    put(b, riser(2), off-2, .5); put(b, poweroff(), off, 1); put(b, impact(2.5, .3), off, .6); put(b, rev(noise(.5)*0+filt(noise(.5), [500, 2500], 'band')*np.sin(np.pi*T(.5)/.5)**2*.3, ROOM, .2), z, .6)
    put(b, rev(ding((79, 86)), ROOM, .25), at('b5_notif', 0, .15), .8)
    for k in (0, .3, .67): put(b, rev(ding((84,)), ROOM, .2), at('yr', k), .3)
    q = at('b5_req', 0, .1); put(b, rev(ding((62, 61, 56)), HALL, .4), q, .9); put(b, glitch(.5), q, .5); put(b, impact(3, .5), q, .5); put(b, impact(3), at('n21', .62), .6); put(b, glitch(.3), at('n21', .62), .3)
    g = at('b5_zoom'); put(b, riser(1.7), g, .6); put(b, glitch(1), g+.65, .5); put(b, screech(1.7), g+2.25, .85); put(b, impact(4), g+2.25, 1); put(b, impact(5), fe, .9); put(b, rev(clunk(), BIG, .5), at('n22', .42), .5)
    return b

def voices():
    b = np.zeros((N, 2)); os.makedirs(os.path.join(OUT, 'Voice', 'processed'), exist_ok=True)
    for it in TL['items']:
        if 'voice' not in it: continue
        x = decode(os.path.join(OUT, it['voice'])).astype(float); n = int((it['e']-it['s'])*SR); o = int(it['off']*SR); x = x[o:o+n]; x = x*env(len(x), .008, .03)
        a = np.abs(x); act = x[uniform_filter1d(a, 2400) > .02]; x = x*(.115/np.sqrt((act**2).mean())); w, i, sc = it['who'], it['id'], it['scene']; x = filt(x, 75, 'high')
        g = maximum_filter1d(np.abs(x), 480); g = uniform_filter1d(g, 2400); x = x*np.where(g > .3, (.3/np.maximum(g, 1e-6))**.45, 1)  # gentle compression
        if w == 'narrator': y = rev(x + filt(x, 180)*.25, ROOM, .06)
        elif w == 'unknown':
            lo = resample_poly(x, 5, 4)  # deeper and slower body under the whisper
            y = np.zeros(max(len(lo), len(x))); y[:len(lo)] += np.tanh(lo*2.2)*.42; y[:len(x)] += x*.55; y = rev(y, BIG, .42)
        elif i == 'yr': y = rev(filt(filt(x, 260, 'high'), 4200), ROOM, .1)*1.15
        elif i == 'k3': y = rev(x, BIG, .3); m = np.zeros((len(y)+int(2.2*SR), 2)); m[:len(y)] += y; [m.__setitem__(slice(int(k*.42*SR), int(k*.42*SR)+len(x)), m[int(k*.42*SR):int(k*.42*SR)+len(x)] + st(filt(x, 2200), .5*(-1)**k)*.42**k) for k in (1, 2, 3, 4)]; y = m
        else: y = rev(x, {2: HALL, 4: HALL, 5: HALL}.get(sc, ROOM) if not (sc == 5 and i == 'k9') else ROOM, {1: .1, 2: .1, 3: .14, 4: .2, 5: .1}[sc])
        put(b, y, it['s']); wav(os.path.join(OUT, 'Voice', 'processed', f"s{sc}_{i}_{w}.wav"), y)
    return b

def wav(path, x, codec=('-c:a', 'pcm_s16le')):
    x = st(x); os.makedirs(os.path.dirname(path), exist_ok=True); subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(SR), '-ac', '2', '-i', '-', *codec, path], input=np.clip(x, -1, 1).astype(np.float32).tobytes(), check=True)

if __name__ == '__main__':
    # audio.py [voices|music|sfx] renders one bus into the cache; audio.py mix combines them
    C = os.environ.get('LP_CACHE', os.path.join(ROOT, '.cache')); os.makedirs(C, exist_ok=True); what = sys.argv[1]
    if what != 'mix': np.save(os.path.join(C, what + '.npy'), {'voices': voices, 'music': music, 'sfx': sfx}[what]().astype(np.float32)); sys.exit()
    V, M, X = [np.load(os.path.join(C, n + '.npy')).astype(np.float64) for n in ('voices', 'music', 'sfx')]
    lev = uniform_filter1d(np.abs(V).max(1), int(.12*SR)); act = maximum_filter1d((lev > .012).astype(float), int(.5*SR)); duck = uniform_filter1d(act, int(.35*SR))
    V = V*1.7; M = M*(.62*(1 - .68*duck))[:, None]; X = X*(.72*(1 - .5*duck))[:, None]; mix = (V + M + X)[:int(DUR*SR)]
    def limit(m, c=.89): pk = np.abs(m).max(1); g = np.minimum(1, c/np.maximum(maximum_filter1d(pk, 1440), 1e-6)); g = uniform_filter1d(g, 1200); return np.clip(m*g[:, None], -c, c)
    mix = limit(mix); wav(os.path.join(C, 'mix.wav'), mix)
    r = subprocess.run(['ffmpeg', '-hide_banner', '-i', os.path.join(C, 'mix.wav'), '-af', 'ebur128=peak=true', '-f', 'null', '-'], capture_output=True, text=True).stderr; L = float(r.split('Integrated loudness:')[1].split('I:')[1].split('LUFS')[0]); k = 10**((-14.5 - L)/20); mix = limit(mix*k); wav(os.path.join(OUT, 'Audio', 'full_mix.wav'), mix); print('loudness before %.1f LUFS, gain %.2f' % (L, k))
    MP3 = ('-c:a', 'libmp3lame', '-b:a', '256k')
    for kk, s in TL['scenes'].items():
        a, b = int(s['s']*SR), int(min(s['e'], DUR)*SR)
        for n, d, y in (('voice', 'Audio', V), ('music', 'Music', M), ('sfx', 'SFX', X), ('mix', 'Audio', mix)): wav(os.path.join(OUT, d, f'scene{kk}_{n}.mp3'), y[a:b]*(1 if n == 'mix' else k*.8), MP3)
    rms = lambda y: 20*np.log10(np.sqrt((y[:len(act)][act[:len(y)] > .5]**2).mean())+1e-9); print('during speech: voice %.1f dB  music %.1f dB  sfx %.1f dB' % (rms(V), rms(M), rms(X)))

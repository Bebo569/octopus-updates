"""Builds timeline.json from story.json and the real durations of the voice files.
Lines without a voice file get an estimated duration (preview only)."""
import json, os, re, subprocess, sys
import numpy as np
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VOICE = os.path.join(os.path.dirname(ROOT), 'Voice')
SR = 48000

def decode(path):
    raw = subprocess.run(['ffmpeg','-v','error','-i',path,'-ac','1','-ar',str(SR),'-f','f32le','-'],
                         capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.float32)

def envelope(x):
    hop = SR // 60
    n = len(x) // hop
    if n == 0: return []
    e = np.sqrt((x[:n*hop].reshape(n, hop) ** 2).mean(1))
    e = e / (np.percentile(e, 95) + 1e-6)
    return [round(float(min(1.2, v)), 2) for v in e]

def norm_words(s):
    return [w for w in re.sub(r'\[[^\]]*\]', ' ', s).split() if re.search(r'\w', w)]

def bounds(x):
    """First/last audible sample with a little air around it."""
    h = SR // 200; n = len(x) // h; e = np.sqrt((x[:n*h].reshape(n, h) ** 2).mean(1)); idx = np.where(e > .008)[0]
    return max(0, idx[0] * h - int(.03 * SR)), min(len(x), (idx[-1] + 1) * h + int(.1 * SR))

def word_times(path, off, dur):
    """Start time of every spoken word, relative to the trimmed clip."""
    a = json.load(open(path, encoding='utf-8')); out, depth, inw = [], 0, False
    for c, s in zip(a['chars'], a['s']):
        if c == '[': depth += 1; inw = False
        elif c == ']': depth -= 1
        elif depth == 0:
            if c.isspace(): inw = False
            elif not inw and c.isalnum(): inw = True; out.append(round(min(dur, max(0, s - off)), 3))
    return out

def main():
    story = json.load(open(os.path.join(ROOT, 'story.json'), encoding='utf-8'))
    t, out, missing = 0.0, [], []
    for it in story['items']:
        o = {k: it[k] for k in ('id','scene','who','text','nocap') if k in it}
        t += it.get('gap', 0.3 if 'who' in it else 0.0)
        o['s'] = round(t, 4)
        if 'beat' in it:
            t += it['beat']
        else:
            p = os.path.join(VOICE, f"scene{it['scene']}", it['id'] + '.wav')
            if os.path.exists(p):
                x = decode(p); a, b = bounds(x); x = x[a:b]; o['off'] = round(a / SR, 4); o['voice'] = os.path.relpath(p, os.path.dirname(ROOT)); o['env'] = envelope(x)
                d = len(x) / SR; w = word_times(p[:-4] + '.align.json', a / SR, d); dw = it['text'].split(); cum, pos = [], 0
                for q in dw: cum.append(pos); pos += len(q) + 1
                m = min(len(w), len(dw)); o['words'] = [round(t + v, 3) for v in w[:m]]
                o['map'] = [[0, round(t, 3)]] + [[round(cum[i] / pos, 4), o['words'][i]] for i in range(1, m)] + [[1, round(t + d, 3)]]
                t += d
            else:
                missing.append(it['id']); t += 0.5 + len(it['text']) / 12.5
        o['e'] = round(t, 4)
        t += it.get('after', 0.15 if 'who' in it else 0.0)
        out.append(o)
    scenes = {}
    for o in out:
        s = scenes.setdefault(str(o['scene']), {'s': o['s'], 'e': o['e']}); s['e'] = o['e']
    ks = sorted(scenes)
    scenes[ks[0]]['s'] = 0.0
    for a, b in zip(ks, ks[1:]): scenes[a]['e'] = scenes[b]['s']
    scenes[ks[-1]]['e'] = round(t, 4)
    I = {o['id']: o for o in out}
    at = lambda i, d=0: round(I[i]['s'] + d, 3)
    flashes = [at('b1_open', 1.3), at('n2', 1.0), at('b1_click', -1.2), at('nt', -.45), at('b2_echo', .5), at('b2_rev', .15),
               at('n8', .4), at('b3_door', .9), at('n11', .3), at('n18', 1.4), at('k9', .1), at('b5_zoom', 2.25)]
    json.dump({'flashes': flashes, 'fps': 60, 'duration': round(t, 4), 'title': story['title'], 'speakers': story['speakers'],
               'scenes': scenes, 'items': out, 'missing': missing},
              open(os.path.join(ROOT, 'timeline.json'), 'w', encoding='utf-8'), ensure_ascii=False)
    print(f'duration {t:.1f}s  frames {int(t*60)}  missing voices {len(missing)}')
if __name__ == '__main__': main()

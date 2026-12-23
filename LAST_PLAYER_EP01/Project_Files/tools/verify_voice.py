"""Transcribes every voice line back to text and compares it with the script."""
import json, os, re, subprocess, difflib
from concurrent.futures import ThreadPoolExecutor
from voice import ROOT, VOICE
def norm(s):
    s = re.sub(r'[\u064b-\u0652\u0670\u0640]', '', s); s = re.sub('[أإآٱ]', 'ا', s).replace('ى', 'ي').replace('ة', 'ه').lower(); s = s.replace('روبلوكس', 'roblox').replace('_', ' ')
    return ' '.join(re.findall(r'\w+', s))
def one(i):
    f = os.path.join(VOICE, f"scene{i['scene']}", i['id'] + '.wav')
    if not os.path.exists(f): return i['id'], 0, 'MISSING'
    r = subprocess.run(['curl', '-s', '-m', '60', '--retry', '3', '-X', 'POST', 'https://api.elevenlabs.io/v1/speech-to-text', '-F', 'model_id=scribe_v2', '-F', 'language_code=ar', '-F', 'file=@' + f], capture_output=True, text=True).stdout
    t = json.loads(r).get('text', r[:200]); return i['id'], round(difflib.SequenceMatcher(None, norm(i['text']), norm(t)).ratio(), 2), t
items = [i for i in json.load(open(os.path.join(ROOT, 'story.json'), encoding='utf-8'))['items'] if 'tts' in i]
with ThreadPoolExecutor(4) as ex: res = list(ex.map(one, items))
for r in res: print(*r) if r[1] < .97 else None
print('lines', len(res), 'exact or near', sum(r[1] >= .97 for r in res))

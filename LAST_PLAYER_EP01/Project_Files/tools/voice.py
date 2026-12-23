"""Generates the Arabic voice lines with ElevenLabs (eleven_v3) incl. character timestamps.
Usage: voice.py [--force] [ids...]   Key: xi-api-key is injected by the network proxy, or set ELEVENLABS_API_KEY."""
import base64, json, os, re, subprocess, sys, time, urllib.request, urllib.error
from concurrent.futures import ThreadPoolExecutor
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); VOICE = os.path.join(os.path.dirname(ROOT), 'Voice')
VOICES = {'narrator': ('JBFqnCBsd6RMkjVDRZzb', 'George'), 'karim': ('TX3LPaxmHKxFdv7VOQHJ', 'Liam'), 'yousef': ('iP95p4xoKVk53GoZ742B', 'Chris'),
          'yousef_real': ('iP95p4xoKVk53GoZ742B', 'Chris'), 'unknown': ('N2lVS1w4EtoT3dr4eOWO', 'Callum')}
words = lambda s: [w for w in re.sub(r'\[[^\]]*\]', ' ', s).split() if re.search(r'\w', w)]

def gen(it):
    d = os.path.join(VOICE, f"scene{it['scene']}"); os.makedirs(d, exist_ok=True); base = os.path.join(d, it['id'])
    if os.path.exists(base + '.wav') and '--force' not in sys.argv: return it['id'], 'kept'
    body = json.dumps({'text': it['tts'], 'model_id': 'eleven_v3', 'language_code': 'ar', 'seed': it.get('seed', 7), 'voice_settings': {'stability': .5, 'similarity_boost': .8}}).encode()
    h = {'Content-Type': 'application/json'}; k = os.environ.get('ELEVENLABS_API_KEY')
    if k: h['xi-api-key'] = k
    url = f"https://api.elevenlabs.io/v1/text-to-speech/{VOICES[it['who']][0]}/with-timestamps?output_format=mp3_44100_128"
    for a in range(5):
        try: r = json.load(urllib.request.urlopen(urllib.request.Request(url, body, h), timeout=90)); break
        except urllib.error.HTTPError as e:
            m = e.read().decode()[:300]
            if e.code not in (429, 500, 503) or a == 4: return it['id'], f'HTTP {e.code} {m}'
            time.sleep(3 * (a + 1))
    mp3 = base + '.mp3'; open(mp3, 'wb').write(base64.b64decode(r['audio_base64']))
    # trim silence at both ends but remember the offset so timestamps stay valid
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', mp3, '-ac', '1', '-ar', '48000', '-c:a', 'pcm_s16le', base + '.wav'], check=True); os.remove(mp3)
    al = r.get('alignment') or {}; json.dump({'chars': al.get('characters', []), 's': al.get('character_start_times_seconds', []), 'e': al.get('character_end_times_seconds', [])}, open(base + '.align.json', 'w', encoding='utf-8'), ensure_ascii=False)
    return it['id'], 'ok'

if __name__ == '__main__':
    items = [i for i in json.load(open(os.path.join(ROOT, 'story.json'), encoding='utf-8'))['items'] if 'tts' in i]; ids = [a for a in sys.argv[1:] if not a.startswith('-')]
    for i in items:
        a, b = words(i['text']), words(i['tts'])
        if len(a) != len(b): print('word count differs', i['id'], len(a), len(b))
    if '--check' in sys.argv: sys.exit()
    with ThreadPoolExecutor(2) as ex:
        for r in ex.map(gen, [i for i in items if not ids or i['id'] in ids]): print(*r)

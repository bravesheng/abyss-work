"""Sounds of update 1.6.0: 沉鐘海溝 (bells under water, stolen laughter), 海上商人, 壽司店 and friends. Borrows the helpers of audio.py and audio_130.py without running them."""
import ast, os
H = os.path.dirname(os.path.abspath(__file__)); keep = {'SR', 'O', 'rng', 'T', 'nz', 'env', 'm2f', 'hat'}
for f, names in (('audio.py', None), ('audio_130.py', {'voice', 'A'})):
    body = ast.parse(open(f'{H}/{f}').read()).body; __file__ = f'{H}/audio.py'
    if names is None: part = [n for n in body if isinstance(n, (ast.Import, ast.ImportFrom, ast.FunctionDef)) or isinstance(n, ast.Assign) and getattr(n.targets[0], 'id', '') in keep]
    else: part = [n for n in body if isinstance(n, ast.FunctionDef) and n.name in names or isinstance(n, ast.Assign) and isinstance(n.targets[0], ast.Tuple) and n.targets[0].elts[0].id == 'A']
    exec(compile(ast.Module(part, []), f, 'exec'))
def toll(f, d=7., k=1.): # a big cracked bronze bell heard through water: partials beat against each other
    t = T(d); r = np.random.default_rng(int(f*10)); x = np.zeros_like(t)
    for q, a, w in ((.5, .8, .35), (1, 1, .5), (1.19, .7, .7), (1.5, .45, .9), (2., .6, 1.1), (2.52, .32, 1.8), (2.67, .22, 2.2), (3.01, .24, 2.6), (4.1, .14, 3.8), (5.4, .09, 5.5)): x += a*np.exp(-t*w*k)*(np.sin(2*np.pi*f*q*t+r.random()*6)+.8*np.sin(2*np.pi*(f*q+.35+.5*r.random())*t+r.random()*6))
    return x*np.minimum(t/.006, 1)+.5*filt(r.normal(size=len(t)), 120, 900)*np.exp(-t*26)
save('toll', filt(verb(toll(73.4), 4.5, .45, 61, 1700)[:, 0], None, 1500), .9)
# 借音鰩: a woman shrieking with laughter, and a clown
def ha(f, d, seed, V=A, br=.28, rough=.15): return voice(d, lambda t: f*(1.10-.28*t/d), [(0, *V), (d, 620, 1150, 2500)], [(0, 0), (.018, 1), (d*.45, .7), (d, 0)], br, 1.05, seed, rough=rough)
n = int(SR*3.0); x = np.zeros(n); t = T(1.25); add(x, 0, voice(1.25, lambda t: np.interp(t, (0, .16, .55, .9, 1.25), (520, 1050, 1180, 980, 620)), [(0, 700, 1500, 2900), (.2, 950, 1700, 3200), (1.25, 750, 1400, 2800)], [(0, 0), (.05, .9), (.5, 1), (.95, .8), (1.25, 0)], .34, 1.0, 81, rough=.35), .9)
for i in range(9): add(x, 1.18+.150*i+.008*(i % 3), ha(760-34*i+60*(i % 2), .135, 90+i, (880, 1500, 2950)), .85-.06*i)
save('shriek', verb(x, 3.2, .42, 62, 4200), .8)
x = np.zeros(int(SR*3.6)); p = 0.
for i in range(13): g = .205 if i < 8 else .26; add(x, .05+p, ha((210, 262, 232, 290)[i % 4]*(1.0+.05*np.sin(i)) if i < 8 else 330-26*(i-8), g*.82, 110+i, (760, 1180, 2550) if i % 2 else (560, 1750, 2600), .16, .30), .95-.03*i); p += g
t = T(.5); add(x, 2.95, sweep(t, 240+520*(t/.5)**1.6)*env(t, .02, .2), .25); save('clown', verb(x, 3.0, .36, 63, 3800), .8)
# 瞬移符籙: paper burns, the air folds
t = T(1.5); x = np.zeros(int(SR*2.6)); add(x, 0, filt(nz(1.5), 700, 7500)*(t/1.5)**2*np.exp(-np.maximum(t-1.1, 0)*9), .5); add(x, 0, sweep(t, 90+1500*(t/1.5)**3)*(t/1.5)**2*np.minimum((1.5-t)/.02, 1), .5); add(x, 1.5, drum(52, .9), .9); [add(x, 1.52+.05*i, bell(m2f(m), 1.0), .22) for i, m in enumerate((86, 81, 74, 69))]; save('warp', verb(x, 1.6, .28, 64), .8)
# flies over something that went bad; the merchant's little bell; a plate set down; a message; a friend comes aboard
t = T(1.6); x = sum(np.sign(np.sin(2*np.pi*np.cumsum(f+14*np.sin(2*np.pi*w*t+w))/SR))*(.4+.6*np.sin(2*np.pi*.7*t*w+f)**2) for f, w in ((172, 1.3), (214, .9), (243, 1.9))); save('flies', filt(x, 200, 2400)*np.minimum(t/.1, 1)*np.minimum((1.6-t)/.3, 1), .32)
x = np.zeros(int(SR*2.2)); [add(x, o, bell(f, 1.5), g) for o, f, g in ((0, 1244, .7), (.17, 1480, .6), (.42, 1108, .8))]; add(x, .02, toll(138, 2., 1.6)*.25, .6); save('trader', verb(x, 1.6, .3, 65, 3600), .6)
x = np.zeros(int(SR*.9)); t = T(.25); add(x, 0, np.sin(2*np.pi*880*t)*env(t, .001, .03)+.6*np.sin(2*np.pi*2310*t)*env(t, .001, .02)+.4*filt(nz(.25), 900, 4000)*env(t, .001, .012), .9); add(x, .11, mallet(m2f(83), .5, .4), .5); add(x, .19, mallet(m2f(88), .6, .4), .5); save('serve', verb(x, .5, .14, 66), .6)
x = np.zeros(int(SR*.8)); add(x, 0, mallet(m2f(88), .4, .3), .7); add(x, .09, mallet(m2f(93), .6, .3), .8); save('message', verb(x, .5, .15, 67), .5)
x = np.zeros(int(SR*1.6)); [add(x, .09*i, bell(m2f(m), 1.1), .4) for i, m in enumerate((74, 79, 83, 86))]; save('join', verb(x, 1.0, .22, 68), .6)
# 沉鐘海溝, 48 s: bells far below, chains, a choir that only breathes, a heartbeat in the water
L = 48.; n = int((L+8)*SR); x = np.zeros(n); tt = np.arange(n)/SR
add(x, 0, np.sin(2*np.pi*36.7*tt)*(.6+.4*np.sin(2*np.pi*tt/16))+.7*np.sin(2*np.pi*38.9*tt), .15); b = pn(n, 311, 25, 130); add(x, 0, b/b.std()*(.35+.65*np.sin(2*np.pi*tt/12)**2), .06)
for o, f, g in ((1.0, 73.4, .34), (9.0, 69.3, .28), (17.0, 73.4, .34), (21.0, 110., .13), (25.5, 58.3, .34), (33.0, 69.3, .28), (41.0, 65.4, .30), (44.0, 98., .12)): add(x, o, filt(toll(f, 7.5), None, 700), g*.45)
for k, (o, c) in enumerate(((0, (38, 45, 53)), (12, (37, 44, 52)), (24, (34, 41, 50)), (36, (36, 43, 51)))): add(x, o, pad(c, 12., 3.5, 4., 420), .42)
for i, (o, m) in enumerate(((5., 62), (14., 61), (20.5, 65), (29., 58), (38., 60))): add(x, o, voice(4.2, lambda t, m=m: m2f(m)*(1-.05*t/4.2), [(0, 430, 820, 2500), (4.2, 320, 700, 2300)], [(0, 0), (1.6, 1), (3., .7), (4.2, 0)], .9, 1.3, 130+i), .055)
for i in range(24): add(x, i*2.+.2, drum(33, .8), .22); add(x, i*2.+.55, drum(29, .7), .14)
r = np.random.default_rng(77)
for o in (7.2, 15.8, 23.4, 31.2, 39.6): [add(x, o+r.random()*.9, bell(r.uniform(900, 2400), .18), .03) for _ in range(9)]
save('mus_toll', loopify(verb(x, 3.6, .34, 69, 2000), int(L*SR)), .58); print('audio 1.6.0 ok')

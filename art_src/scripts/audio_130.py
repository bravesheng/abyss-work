"""Sounds of update 1.3.0: stolen voices, blows, hammer, chest, 溺流黑潮 and the boss. Borrows the helpers of audio.py without running it."""
import ast, os, sys
H = os.path.dirname(os.path.abspath(__file__)); src = open(f'{H}/audio.py').read(); keep = {'SR', 'O', 'rng', 'T', 'nz', 'env', 'm2f', 'hat'}; __file__ = f'{H}/audio.py'
exec(compile(ast.Module([n for n in ast.parse(src).body if isinstance(n, (ast.Import, ast.ImportFrom, ast.FunctionDef)) or isinstance(n, ast.Assign) and getattr(n.targets[0], 'id', '') in keep], []), 'audio.py', 'exec'))
def voice(d, f0, F, amp, breath=.10, tilt=1.15, seed=1, bw=(90, 120, 170), rough=.0):
    """additive vocal tract: f0(t) in Hz, F = [(time, F1, F2, F3)], amp = [(time, level)]"""
    t = T(d); r = np.random.default_rng(seed); jit = filt(r.normal(size=len(t)), None, 9); jit /= np.abs(jit).max(); f = f0(t)*(1+.012*jit+.022*np.sin(2*np.pi*5.4*t+r.random()*6)*np.minimum(t/.5, 1)); ph = 2*np.pi*np.cumsum(f)/SR; tk = [k[0] for k in F]; fm = [np.interp(t, tk, [k[i] for k in F]) for i in (1, 2, 3)]; x = np.zeros_like(t)
    gain = lambda q: sum(a/(1+((q-c)/w)**2) for c, w, a in zip(fm, bw, (1., .62, .34)))+.012
    for h in range(1, 34):
        q = f*h
        if q.min() > 5600: break
        x += np.sin(ph*h+r.random()*6)*gain(q)/h**(tilt-1)*(q < 6500)
    n = r.normal(size=len(t)); b = sum(filt(n, float(np.mean(c))*.85, float(np.mean(c))*1.15)*a for c, a in zip(fm, (1, .8, .6))); x = x/np.abs(x).max()+breath*b/b.std()*.35
    if rough: x = np.tanh(x*(1+rough*3))*(1+rough*.6*np.sin(2*np.pi*(38+9*jit)*t))
    return x*np.interp(t, *zip(*amp))
A, I_, OU, M_ = (820, 1250, 2700), (310, 2250, 3000), (430, 820, 2500), (260, 1100, 2300)
def help_(seed, k=1.):  # "jiu ming", the way somebody would say it who only ever heard it
    f0 = lambda t: k*np.interp(t, (0, .25, .62, .8, 1.15, 1.9, 2.3), (250, 330, 255, 240, 345, 265, 215)); return voice(2.3, f0, [(0, *I_), (.16, *I_), (.40, *OU), (.62, *OU), (.74, *M_), (.88, *M_), (1.0, *I_), (1.5, 340, 2100, 2900), (1.8, *M_), (2.3, *M_)], [(0, 0), (.05, .7), (.3, 1), (.60, .55), (.72, .30), (.9, .45), (1.08, 1), (1.6, .8), (2.05, .30), (2.3, 0)], .16, seed=seed)
def aah(seed, k=1., d=2.7): return voice(d, lambda t: k*np.interp(t, (0, .5, 1.3, d), (300, 420, 390, 230)), [(0, *A), (d*.6, *A), (d, *OU)], [(0, 0), (.12, .8), (.6, 1), (d*.7, .75), (d, 0)], .2, seed=seed)
def pil(x, n): return np.pad(x, (0, max(0, n-len(x))))[:n]
save('cry1', verb(help_(3), 3.4, .52, 21, 3400), .7); save('cry2', verb(aah(5), 3.8, .58, 22, 3000), .65); n = int(SR*2.5)
save('cry3', verb(pil(help_(7, .97), n)+.7*pil(np.pad(help_(8, .60), (int(.05*SR), 0)), n)+.45*pil(np.pad(help_(9, 1.34), (int(.11*SR), 0)), n), 3.2, .45, 23, 3000), .75)  # three throats at once
def scream(d, ks, seed): t = T(d); return sum(voice(d, lambda t, k=k: k*np.interp(t, (0, .12, .5, d), (420, 780, 700, 300)), [(0, 700, 1500, 2900), (.2, 950, 1650, 3100), (d, 600, 1100, 2500)], [(0, 0), (.04, 1), (d*.55, .85), (d, 0)], .5, 1.05, seed+i, rough=.7)*g for i, (k, g) in enumerate(ks))
s = scream(1.9, ((1, 1), (.74, .8), (.5, .8), (1.31, .5), (.37, .6)), 30); t = T(1.9); save('scream', verb(np.tanh(s*1.3)+.5*sweep(t, 70+60*np.exp(-t*2))*env(t, .02, .8), 2.6, .34, 24, 5200), .9)
t = T(1.05); g = sweep(t, 58+75*(t/1.05)**2)+.6*sweep(t, 87+112*(t/1.05)**2); save('warn', np.tanh(filt(g*(1+.7*np.sin(2*np.pi*(17+22*t)*t)), 50, 900)*2)*(t/1.05)**1.2*np.minimum((1.05-t)/.03, 1), .7)
t = T(.7); save('hurt', sweep(t, 52+190*np.exp(-t*22))*env(t, .001, .13)*1.1+filt(nz(.7), 250, 2600)*env(t, .001, .05)+.5*np.sign(np.sin(2*np.pi*71*t))*env(t, .002, .05), .9)
t = T(.55); x = filt(nz(.55), 500, 5200)*np.exp(-((t-.09)/.055)**2); b = bell(m2f(88), .5); x[:len(b)] += .28*b[:len(x)]; save('dodge', x, .6)
t = T(1.7); f = 210+90*np.sin(2*np.pi*1.1*t)+140*t; cr = filt(np.sign(np.sin(2*np.pi*np.cumsum(f*.31)/SR))*(.4+.6*np.abs(np.sin(2*np.pi*9*t))), 500, 2600)*np.exp(-((t-.36)/.22)**2)*.35; x = np.zeros(int(SR*3.4)); add(x, 0, cr); add(x, .02, np.sin(2*np.pi*130*T(.3))*env(T(.3), .002, .05), .8); [add(x, .62+i*.07, bell(m2f(m), 2.2), .35) for i, m in enumerate((74, 78, 81, 86, 90, 93))]
r = np.random.default_rng(71); [add(x, .7+r.random()*.9, bell(r.uniform(2600, 5200), .3), .10) for _ in range(16)]; save('chest', verb(x, 1.8, .28, 25), .75)
x = np.zeros(int(SR*2.2)); t = T(.3); kn = np.sin(2*np.pi*240*t)*env(t, .001, .035)+.6*np.sin(2*np.pi*610*t)*env(t, .001, .018)+.5*filt(nz(.3), 900, 5200)*env(t, .001, .010); [add(x, o, kn, g_) for o, g_ in ((.02, .8), (.30, .9), (.58, 1), (1.02, .8), (1.22, 1))]; add(x, 1.45, bell(m2f(81), .7), .28); save('build', verb(x, .7, .15, 26), .75)
t = T(.8); save('clank', sum(np.sin(2*np.pi*q*t)*np.exp(-t*k) for q, k in ((523, 9), (1187, 13), (1893, 17), (2741, 24)))*np.minimum(t/.001, 1)+.4*filt(nz(.8), 1200, 6000)*env(t, .001, .03), .55)
x = np.zeros(int(SR*1.0)); r = np.random.default_rng(72)
for k in range(6): y = filt(r.normal(size=int(SR*.16)), 180, 1900)*env(T(.16), .003, .035); add(x, .02+k*.13+r.random()*.04, y/np.abs(y).max(), r.uniform(.5, 1))
save('thrash', x, .7); save('sleep', verb(arp([81, 78, 74, 69, 66, 62], .26, bell, 2.8), 2.8, .4, 27), .55)
# 溺流黑潮: a drowned choir over a beating drone, 40 s
L = 40.; x = np.zeros(int((L+8)*SR)); CH = ((26, 33, 38, 41), (25, 32, 37, 44), (22, 34, 37, 41), (21, 33, 36, 40))
for k in range(4): add(x, k*10, pad(CH[k], 10, 3.5, 4., 360), .9); add(x, k*10+.2, drum(36, 2.4), .6); add(x, k*10+5.2, drum(31, 2.2), .35); add(x, k*10+5.9, drum(31, 2.0), .22)
def choir(f, d, V, seed): return voice(d, lambda t: f*(1-.03*t/d), [(0, *V), (d, *OU)], [(0, 0), (d*.35, 1), (d*.7, .8), (d, 0)], .35, 1.25, seed)
for i, (o, m, V) in enumerate(((2, 62, OU), (2.3, 57, OU), (11, 61, A), (11.4, 56, OU), (17.5, 65, I_), (22, 58, OU), (22.2, 65, A), (31.5, 57, OU), (32, 60, OU), (35.5, 64, A))): add(x, o, choir(m2f(m), 5.2, V, 40+i), .085)
b = pn(len(x), 201, 18, 80); add(x, 0, b/b.std()*(.5+.5*np.sin(np.arange(len(x))/SR*2*np.pi/10)), .17); save('mus_tide', loopify(verb(x, 5., .5, 28, 2300), int(L*SR)), .6)
# boss: 152 bpm, 12 bars, broken 7-note figure, screaming choir on the turn
bt = 60/152; B_ = 12; L = B_*4*bt; x = np.zeros(int((L+4)*SR)); RT = (38, 38, 39, 38, 36, 36, 34, 33, 38, 39, 41, 33)
for b in range(B_):
    rt = RT[b]; add(x, b*4*bt, pad((rt-12, rt, rt+1 if b % 4 == 3 else rt+7, rt+12), 4*bt, .05, .35, 900), .55)
    for s in range(16):
        p = (b*4+s*.25)*bt
        if s in (0, 3, 6, 10, 13): add(x, p, drum(48 if s in (0, 10) else 62, .6), .95 if s in (0, 10) else .5)
        if s in (4, 12): add(x, p, drum(132, .26), .7)
        if b % 4 == 3 and s >= 8: add(x, p, drum(80+14*(s-8), .24), .5)
        t = T(.17); add(x, p, filt(np.sign(np.sin(2*np.pi*m2f(rt+(0, 0, 12, 0, 1, 0, 12)[(b*16+s) % 7])*t))*np.exp(-t*13), None, 760), .34); add(x, p, hat(), .13 if s % 2 else .07)
        if s % 2 == 0: add(x, p, mallet(m2f(rt+36+(0, 1, 7, 6, 3, 1, 8, 7)[s//2]), .5, .9), .11)
for b, m in ((2, 74), (3, 75), (6, 70), (7, 69), (10, 77), (11, 76)): add(x, b*4*bt, voice(4*bt, lambda t, m=m: m2f(m)*np.ones_like(t), [(0, *A), (4*bt, *A)], [(0, 0), (.1, 1), (4*bt*.8, .8), (4*bt, 0)], .3, 1.1, 60+b, rough=.25), .20); add(x, b*4*bt, voice(4*bt, lambda t, m=m: m2f(m-7)*np.ones_like(t), [(0, *A), (4*bt, *OU)], [(0, 0), (.1, 1), (4*bt*.8, .8), (4*bt, 0)], .3, 1.1, 80+b, rough=.25), .15)
save('mus_boss', loopify(verb(x, 1.6, .2, 29, 4600), int(L*SR)), .64); print('audio 1.3.0 ok')

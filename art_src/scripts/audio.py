import numpy as np, wave, os, sys
SR = 44100; O = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'game', 'assets', 'audio'); rng = np.random.default_rng(4)
T = lambda d: np.arange(int(SR*d))/SR
def save(n, x, peak=.9):
    x = np.atleast_2d(x.T if x.ndim == 2 and x.shape[1] == 2 else x); x = x/np.max(np.abs(x))*peak; d = (np.clip(x, -1, 1)*32767).astype('<i2').T
    with wave.open(f'{O}/{n}.wav', 'wb') as w: w.setnchannels(d.shape[1]); w.setsampwidth(2); w.setframerate(SR); w.writeframes(d.tobytes())
def filt(x, lo=None, hi=None, o=2):
    F = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1/SR); g = np.ones_like(f)
    if hi: g /= np.sqrt(1+(f/hi)**(2*o))
    if lo: g *= 1/np.sqrt(1+(lo/np.maximum(f, 1e-3))**(2*o))
    return np.fft.irfft(F*g, len(x))
nz = lambda d: rng.normal(size=int(SR*d)); env = lambda t, a, d: np.minimum(t/a, 1)*np.exp(-np.maximum(t-a, 0)/d)
def sweep(t, f): return np.sin(2*np.pi*np.cumsum(f)/SR)
m2f = lambda m: 440*2**((m-69)/12)
def verb(x, d=1.8, mix=.3, seed=1, hi=4500):
    r = np.random.default_rng(seed); n = int(SR*d); out = []
    for c in (0, 1): ir = filt(r.normal(size=n)*np.exp(-np.arange(n)/SR*4.6/d), 160, hi); ir /= np.sqrt((ir**2).sum()); L = len(x)+n; out.append(np.fft.irfft(np.fft.rfft(x, L)*np.fft.rfft(ir, L), L))
    w = np.stack(out, 1); dry = np.zeros((len(w), 2)); dry[:len(x)] = x[:, None]; return dry*(1-mix)+w*mix
def mallet(f, d=1.6, b=.5): t = T(d); return (np.sin(2*np.pi*f*t)*np.exp(-t*3.2)+b*.5*np.sin(2*np.pi*f*3.93*t)*np.exp(-t*11)+b*.22*np.sin(2*np.pi*f*9.2*t)*np.exp(-t*28))*np.minimum(t/.002, 1)
def bell(f, d=2.6): t = T(d); return sum(a*np.sin(2*np.pi*f*r*t)*np.exp(-t*k) for r, a, k in ((1, 1, 1.7), (2.0, .55, 2.4), (2.98, .3, 3.6), (4.2, .18, 5.5), (5.4, .1, 8)))*np.minimum(t/.003, 1)
# ---- one-shots
t = T(.05); save('click', np.sin(2*np.pi*1500*t)*np.exp(-t*160)+.4*np.sin(2*np.pi*2600*t)*np.exp(-t*240), .5)
t = T(.3); save('page', filt(nz(.3), 900, 6500)*env(t, .06, .06)*(1+.5*np.sin(t*90)), .5)
save('ding', verb(np.concatenate([bell(1318, .11)[:int(.11*SR)], bell(1760, 1.4)]), 1., .2), .9)   # 叮! bite alert
x = np.zeros(int(SR*.9)); [np.add.at(x, np.arange(len(b))+int(o*SR), b*g) for o, b, g in ((0, bell(1975, .5), .8), (.07, bell(2637, .7), 1))]; save('coin', x, .6)
t = T(.28); save('deny', (np.sign(np.sin(2*np.pi*165*t))*.3+np.sin(2*np.pi*165*t))*np.exp(-((t % .14)*22))*(t < .27), .4)
def splash(d, lo, hi, dc): t = T(d); return filt(nz(d), lo, hi)*env(t, .008, dc)+.5*filt(nz(d), 1800, 9000)*env(t, .05, dc*.8)
save('splash', verb(splash(1.1, 180, 2600, .22), .6, .15), .85); t = T(.35); save('plop', sweep(t, 260+620*np.minimum(t/.09, 1))*env(t, .004, .045)+.25*splash(.35, 500, 5000, .06), .7)
t = T(.2); save('nibble', sweep(t, 520+300*t/.2)*env(t, .003, .03), .5)
t = T(.75); save('cast', filt(nz(.75), 500, 3200)*np.exp(-((t-.33)/.10)**2)+.25*filt(nz(.75), 2000, 7000)*np.exp(-((t-.5)/.16)**2)*(.5+.5*np.sign(np.sin(t*2*np.pi*70))), .6)
t = T(.6); c = np.zeros_like(t); [np.add.at(c, np.arange(int(.012*SR))+int(k*.032*SR), np.exp(-np.arange(int(.012*SR))/SR*500)*rng.normal(size=int(.012*SR))) for k in range(18)]; save('reel', filt(c, 1800, 7500), .45)
t = T(.5); save('hook', filt(nz(.5), 700, 5000)*env(t, .002, .03)+sweep(t, 180+520*np.exp(-t*14))*env(t, .002, .10), .8)
t = T(.13); save('tap', sweep(t, 330+240*np.exp(-t*60))*env(t, .002, .028)+.3*filt(nz(.13), 1500, 6000)*env(t, .001, .010), .6)
t = T(.9); save('lost', sweep(t, 520*np.exp(-t*1.5))*env(t, .01, .3)*(1+.3*np.sin(t*40)), .5)
t = T(.25); save('jump', filt(nz(.25), 300, 1500)*env(t, .02, .05), .35)
for n, lo, hi, d in (('step_sand', 350, 2600, .045), ('step_grass', 900, 5200, .05), ('step_wood', 90, 900, .03), ('step_water', 400, 4200, .08)):
    t = T(.22); x = filt(nz(.22), lo, hi)*env(t, .012, d); x = x/np.abs(x).max()
    if n == 'step_wood': x = x*.4+np.sin(2*np.pi*150*t)*env(t, .002, .03)+.4*np.sin(2*np.pi*410*t)*env(t, .001, .012)
    save(n, x, .5)
t = T(.4); save('wood', np.sin(2*np.pi*120*t)*env(t, .002, .05)+.5*np.sin(2*np.pi*330*t)*env(t, .001, .025)+.2*filt(nz(.4), 300, 2500)*env(t, .002, .03), .7)
def arp(ms, st, f=bell, d=2.2): x = np.zeros(int(SR*(st*len(ms)+d+.1))); [x.__setitem__(slice(int(i*st*SR), int(i*st*SR)+len(f(m2f(m), d))), x[int(i*st*SR):int(i*st*SR)+len(f(m2f(m), d))]+f(m2f(m), d)*(.7+.3*i/len(ms))) for i, m in enumerate(ms)]; return x
save('catch', verb(arp([74, 78, 81, 86, 90], .085, mallet, 1.4)+.0, 1.6, .3), .75); save('record', verb(arp([74, 79, 83, 86, 91, 95], .10, bell, 2.), 2., .3), .7)
t = T(2.6); sh = sum(np.sin(2*np.pi*m2f(m)*t*(1+.002*np.sin(t*5+i)))*np.exp(-((t-.35-i*.11)/.42)**2) for i, m in enumerate((74, 81, 86, 90, 93, 98))); wh = filt(nz(2.6), 1500, 9000)*np.exp(-((t-.75)/.28)**2)*.35
hit = np.zeros_like(t); b = bell(m2f(86), 1.6); hit[int(.9*SR):int(.9*SR)+len(b)] = b[:len(hit)-int(.9*SR)]; save('peel', verb(sh*.35+wh+hit, 2., .35), .8)
save('equip', verb(arp([62, 69, 74, 81], .06, bell, 2.), 2., .35), .65); t = T(1.6); save('cook', filt(nz(1.6), 2500, 9000)*(.4+.6*rng.random(len(t)//400+1).repeat(400)[:len(t)])*env(t, .1, .7), .4); t = T(.7); save('eat', sum(filt(nz(.7), 500, 3200)*env(np.maximum(t-o, 0), .006, .04)*(t > o) for o in (0, .2, .4)), .5)
# ---- loops (tail wrapped to the head so they are gapless)
def loopify(x, n): y = x[:n].copy(); r = x[n:]; y[:len(r)] += r; return y
def pn(n, seed, lo, hi):  # periodic noise
    r = np.random.default_rng(seed); f = np.fft.rfftfreq(n, 1/SR); F = (r.normal(size=len(f))+1j*r.normal(size=len(f)))/np.sqrt(1+(f/hi)**4)/np.sqrt(1+(lo/np.maximum(f, .01))**4); return np.fft.irfft(F, n)
n = SR*16; t = np.arange(n)/SR; ch = []
for c in (0, 1): e = .35+.65*(.5+.5*np.sin(2*np.pi*t/8+c*.7))**2.2; e2 = (.5+.5*np.sin(2*np.pi*t/5.333+1.7+c))**4; a = pn(n, 10+c, 90, 700); b = pn(n, 20+c, 900, 4500); w = pn(n, 30+c, 200, 420); ch.append(a/a.std()*.5*e+b/b.std()*.22*(e**2)+b/b.std()*.12*e2+w/w.std()*.12)
save('amb_sea', np.stack(ch, 1), .5)
n = SR*4; t = np.arange(n)/SR; k = np.sin(2*np.pi*55*t+1.2*np.sin(2*np.pi*27.5*t))+.5*np.sign(np.sin(2*np.pi*27.5*t))*np.exp(-((t*27.5) % 1)*4); save('motor', filt(k, 40, 900)+.25*pn(n, 5, 300, 2000)/pn(n, 5, 300, 2000).std()*.4, .45)
e = np.maximum(np.sin(2*np.pi*t/2), 0)**1.6; a = pn(n, 6, 250, 2200); save('row', a/a.std()*(e*.8+.18), .4)
def pad(ms, d, a=1.2, r=1.6, br=1400):
    t = T(d+r); x = np.zeros_like(t)
    for m in ms:
        for dt in (-.06, 0, .07): f = m2f(m+dt); x += sum(np.sin(2*np.pi*f*h*t+rng.random()*6)/h**1.6 for h in (1, 2, 3, 4))
    return filt(x*np.minimum(t/a, 1)*np.minimum((d+r-t)/r, 1), None, br)/len(ms)
def add(x, o, y, g=1.): i = int(o*SR); m = min(len(y), len(x)-i); x[i:i+m] += y[:m]*g
# calm: D major pentatonic marimba over warm pads, 76 bpm, 16 bars
bt = 60/76; bars = 16; L = bars*4*bt; x = np.zeros(int((L+6)*SR)); mel = np.zeros_like(x); CH = [(50, 57, 62, 66, 69), (47, 54, 62, 66, 69), (43, 55, 59, 62, 66), (45, 57, 61, 64, 69)]
for b in range(bars): c = CH[(b//1) % 4] if b % 8 < 6 else CH[(3-b) % 4]; add(x, b*4*bt, pad(c[1:], 4*bt), .30); add(x, b*4*bt, mallet(m2f(c[0]), 2., .15), .42); add(x, (b*4+2.5)*bt, mallet(m2f(c[0]+(7 if b % 2 else 0)), 1.6, .15), .25)
r = np.random.default_rng(12); sc = [62, 64, 66, 69, 71, 74, 76, 78, 81, 83]; i = 5; mot = []
for b in range(8):
    row = []
    for s in range(8):
        if r.random() < (.62 if s % 2 == 0 else .36): i = int(np.clip(i+r.integers(-2, 3), 1, 9)); row.append((s, sc[i], r.uniform(.55, 1)))
    mot.append(row)
for b in range(bars):
    for s, m, v in (mot[b % 8] if b % 4 < 3 else mot[b % 8][:3]): add(mel, (b*4+s*.5)*bt, mallet(m2f(m), 1.8, .5), .24*v); add(mel, (b*4+s*.5+.75)*bt, mallet(m2f(m), 1.4, .2), .06*v)
w = verb(x+mel, 2.4, .28); save('mus_calm', loopify(w, int(L*SR)), .6)
# title: abyss drone, sonar pings, distant bells
L = 48.; x = np.zeros(int((L+8)*SR))
for k in range(4): add(x, k*12, pad(((38, 45, 50, 57), (34, 46, 53, 58), (36, 43, 51, 58), (33, 45, 52, 57))[k], 12, 4., 5., 620), .8)
for k in range(8): t = T(3.); add(x, k*6+1.5, np.sin(2*np.pi*(1180-8*t)*t)*np.exp(-t*2.3)*np.minimum(t/.01, 1), .055); add(x, k*6+2.4, np.sin(2*np.pi*1176*t)*np.exp(-t*2.6), .02)
for o, m in ((3, 81), (7.5, 77), (9, 74), (15, 82), (19, 77), (21.5, 74), (27, 79), (31, 75), (33, 70), (39, 81), (42, 76), (45, 73)): add(x, o, bell(m2f(m), 5.), .085)
b = pn(len(x), 77, 25, 130); add(x, 0, b/b.std()*(.5+.5*np.sin(np.arange(len(x))/SR*2*np.pi/12)), .12); w = verb(x, 4.5, .45, 3, 3000); save('mus_title', loopify(w, int(L*SR)), .6)
# fight: taiko pulse + marimba ostinato, 144 bpm, 8 bars
bt = 60/144; L = 8*4*bt; x = np.zeros(int((L+3)*SR))
def drum(f, d, g=1): t = T(d); return (sweep(t, f*(1+1.6*np.exp(-t*38)))*np.exp(-t*9/d*.5)+.25*filt(nz(d), 200, 2400)*np.exp(-t*60))*g
hat = lambda: filt(nz(.08), 5500, 12000)*np.exp(-T(.08)*70)
for b in range(8):
    for s in range(16):
        p = (b*4+s*.25)*bt
        if s in (0, 3, 6, 8, 11, 14): add(x, p, drum(62 if s in (0, 8) else 84, .5), .75 if s in (0, 8) else .42)
        if s in (4, 12): add(x, p, drum(150, .22), .5)
        add(x, p, hat(), .10 if s % 2 else .18)
        rt = (38, 38, 41, 36, 38, 38, 34, 36)[b]; 
        if s % 2 == 0: t = T(.2); add(x, p, filt(np.sign(np.sin(2*np.pi*m2f(rt)*t))*np.exp(-t*12), None, 520), .30)
        add(x, p, mallet(m2f((62, 69, 65, 69, 62, 70, 65, 69, 62, 69, 67, 69, 65, 70, 67, 65)[s]+(rt-38 if b in (2, 3, 6, 7) else 0)), .5, .6), .13)
w = verb(x, 1.1, .16); save('mus_fight', loopify(w, int(L*SR)), .62); print('audio ok')

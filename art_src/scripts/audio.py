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
w = verb(x, 1.1, .16); save('mus_fight', loopify(w, int(L*SR)), .62); 
# ---- diving update: underwater loops, submarine, pressure, distant things
n = SR*12; t = np.arange(n)/SR; ch = []
for c in (0, 1): a = pn(n, 60+c, 30, 220); b = pn(n, 70+c, 240, 900); e = .6+.4*np.sin(2*np.pi*t/6+c); ch.append(a/a.std()*.7*e+b/b.std()*.10)
save('amb_under', np.stack(ch, 1), .5)
n = SR*20; t = np.arange(n)/SR; ch = []
for c in (0, 1): a = pn(n, 80+c, 18, 70); x = a/a.std()*(.5+.5*np.sin(2*np.pi*t/10+c*.6)); x += .5*np.sin(2*np.pi*36.7*t+2.0*np.sin(2*np.pi*t/20*3))*(.5+.5*np.sin(2*np.pi*t/20*2+c))+.28*np.sin(2*np.pi*55.05*t+1.4*np.sin(2*np.pi*t/20*5+c))*(.5+.5*np.sin(2*np.pi*t/20*3)); ch.append(x)
save('amb_deep', np.stack(ch, 1), .6)
n = SR*4; t = np.arange(n)/SR; k = np.sin(2*np.pi*48*t+.6*np.sin(2*np.pi*3*t))+.5*np.sin(2*np.pi*96*t)+.22*np.sin(2*np.pi*192*t+.8*np.sin(2*np.pi*12*t)); b = pn(n, 90, 200, 900); save('sub_hum', k+.35*b/b.std(), .4)
n = int(SR*1.0); x = np.zeros(n); t = T(.32)
for o, g in ((.02, 1), (.30, .7)): y = sweep(t, 62*(1+.9*np.exp(-t*30)))*env(t, .006, .07)*g; x[int(o*SR):int(o*SR)+len(y)] += y
save('heart', x, .85)
def bub(f, d=.09): t = T(d); return sweep(t, f*(1+.55*t/d))*env(t, .006, d*.35)
x = np.zeros(int(SR*1.5)); r = np.random.default_rng(31)
for k in range(17): add(x, .03+k*.055+r.random()*.05, bub(r.uniform(240, 760), r.uniform(.06, .13)), r.uniform(.3, 1)*(1-k/24))
b = filt(nz(1.5), 180, 700); t = T(1.5); save('bubble', x+.35*b*env(t, .15, .35), .6)
t = T(2.4); save('ping', verb(np.sin(2*np.pi*(1020-6*t)*t)*np.exp(-t*2.6)*np.minimum(t/.008, 1), 3., .5, 5, 2600), .5)
t = T(3.4); f = 58+16*np.sin(2*np.pi*.31*t+.6)+7*np.sin(2*np.pi*1.3*t); x = sum(np.sin(h*2*np.pi*np.cumsum(f)/SR+h)/h**.9 for h in range(1, 9)); g = filt(nz(3.4), 60, 380); save('groan', verb(filt(x*(.6+.5*np.sin(2*np.pi*7.3*t)*np.sin(2*np.pi*.7*t))+.8*g/g.std()*.4, 40, 620)*np.minimum(t/.7, 1)*np.minimum((3.4-t)/1.1, 1), 3.2, .5, 6, 1500), .75)
t = T(4.2); f = 210+150*np.exp(-((t-1.5)/.8)**2)-60*np.minimum(t/4.2, 1)+4*np.sin(2*np.pi*5.2*t); save('call', verb(filt(sum(np.sin(h*2*np.pi*np.cumsum(f)/SR)/h**1.7 for h in (1, 2, 3)), 100, 1200)*np.exp(-((t-1.8)/1.05)**2), 4.5, .72, 7, 1300), .5)
x = np.zeros(int(SR*2.2)); t = T(.4); kn = sweep(t, 96*(1+1.2*np.exp(-t*60)))*env(t, .002, .07)+.35*filt(nz(.4), 200, 1300)*env(t, .001, .02)+.25*np.sin(2*np.pi*417*t)*env(t, .001, .09); [add(x, o, kn, g) for o, g in ((.05, .8), (.55, .9), (1.05, 1))]; save('knock', verb(x, 2.4, .35, 8, 1800), .85)
t = T(2.6); x = np.zeros_like(t); r = np.random.default_rng(41); o = .1
while o < 2.1: d = r.uniform(.09, .26); tt = T(d); c = r.uniform(900, 2600); v = filt(r.normal(size=len(tt)), c*.8, c*1.25)+.5*filt(r.normal(size=len(tt)), 3200, 5600); add(x, o, v/v.std()*np.sin(np.pi*tt/d)**1.4, r.uniform(.3, 1)); o += d*r.uniform(.75, 1.5)
save('whisper', verb(x*np.minimum(t/.4, 1)*np.minimum((2.6-t)/.8, 1), 2.6, .55, 9, 5200), .5)
t = T(.8); save('harpoon', filt(nz(.8), 300, 4200)*env(t, .002, .05)+sweep(t, 150+900*np.exp(-t*30))*env(t, .001, .05)+.35*filt(nz(.8), 600, 2400)*np.exp(-((t-.16)/.11)**2)+.3*np.sin(2*np.pi*880*t)*env(t, .001, .12), .75)
t = T(1.3); save('ink', verb(filt(nz(1.3), 60, 700)*env(t, .03, .30)+sweep(t, 170*np.exp(-t*2.2)+40)*env(t, .01, .28)*.8, 1.6, .3, 10, 1500), .7)
t = T(.6); save('whoosh', filt(nz(.6), 160, 1300)*np.exp(-((t-.2)/.11)**2), .55)
t = T(1.1); rise = sweep(t, 220*2**(t/1.1*2.2))*(t/1.1)**1.5*.35+filt(nz(1.1), 800, 7000)*(t/1.1)**3*.3; x = np.zeros(int(SR*3.6)); add(x, 0, rise*np.minimum((1.1-t)/.04, 1)); [add(x, 1.06+i*.035, bell(m2f(m), 2.4), .55) for i, m in enumerate((69, 76, 81, 85, 88, 93))]; add(x, 1.06, drum(70, .6), .6); save('merge', verb(x, 2.4, .32), .8)
save('levelup', verb(arp([62, 66, 69, 74, 78, 81, 86], .075, bell, 2.2)+0, 2.2, .3), .7)
# deep: slow dark pads, a detuned music-box figure, far booms
L = 64.; x = np.zeros(int((L+9)*SR)); CH = ((26, 38, 45, 52, 53), (24, 36, 43, 51, 55), (22, 34, 46, 50, 53), (21, 33, 45, 49, 56))
for k in range(8): add(x, k*8, pad(CH[k % 4], 8, 3., 4., 420), .85)
for k in range(8): add(x, k*8+.3, drum(38, 2.2), .55); add(x, k*8+4.8, drum(33, 2.0), .28)
r = np.random.default_rng(52); fig = (74, 77, 81, 80, 77, 73, 74, 69)
for k in range(4):
    for i, m in enumerate(fig):
        if r.random() < .82: add(x, k*16+2.2+i*1.02+r.uniform(-.03, .06), mallet(m2f(m-.18*(i % 3 == 1)-(12 if k % 2 else 0)), 2.6, .22), .16)
for k in range(5): t = T(5.); add(x, 6+k*12.4, filt(np.sin(2*np.pi*np.cumsum(m2f(86-k)-3.4*t*2)/SR)*np.exp(-((t-2.2)/1.0)**2), None, 1500), .05)
b = pn(len(x), 97, 20, 90); add(x, 0, b/b.std()*(.5+.5*np.sin(np.arange(len(x))/SR*2*np.pi/16)), .16); w = verb(x, 5., .5, 11, 2200); save('mus_deep', loopify(w, int(L*SR)), .6)
# ---- 渡劫 and night
def thunder(seed, near):
    r = np.random.default_rng(seed); n = int(SR*4.2); t = np.arange(n)/SR; x = np.zeros(n); o = .004
    while o < (.55 if near else 1.4): d = r.uniform(.02, .12); tt = T(d); y = r.normal(size=len(tt))*np.exp(-tt*r.uniform(30, 90)); add(x, o, y, r.uniform(.3, 1)*np.exp(-o*3.)); o += r.uniform(.006, .07)
    x = filt(x, 120, 7500 if near else 1200); b = filt(r.normal(size=n), 28, 170 if near else 120); e = np.interp(t, (0, .05, .5, 1.1, 1.7, 2.6, 4.2), (0, 1, .75, .95, .5, .28, 0)); return x/np.abs(x).max()*(1. if near else .35)*np.exp(-t*1.4)+b/b.std()*.34*e
save('thunder1', verb(thunder(61, True), 2.6, .28, 12, 3600), .95); save('thunder2', verb(thunder(62, True), 2.6, .30, 13, 3200), .95); save('rumble', verb(thunder(63, False), 3.2, .45, 14, 1200), .7)
t = T(1.15); f = 90+900*(t/1.15)**2.6; save('charge', filt((np.sin(2*np.pi*np.cumsum(f)/SR)+.5*np.sign(np.sin(2*np.pi*np.cumsum(f*.501)/SR)))*(.5+.5*np.sin(2*np.pi*(14+40*t)*t))+.5*filt(nz(1.15), 1500, 8000)*(t/1.15)**2, 120, 6000)*(t/1.15)**1.6*np.minimum((1.15-t)/.03, 1), .5)
t = T(1.3); save('ward', verb((bell(m2f(81), 1.3)+.6*bell(m2f(88), 1.3))*.8+filt(nz(1.3), 900, 7000)*env(t, .002, .05)*.6+sweep(t, 90+300*np.exp(-t*25))*env(t, .002, .12), 1.4, .28, 15), .75)
t = T(1.8); x = filt(nz(1.8), 1800, 11000)*env(t, .002, .07)*.6; r = np.random.default_rng(64)
for k in range(22): add(x, .02+r.random()**1.7*1.0, bell(r.uniform(1800, 5200), .4), r.uniform(.05, .3)*(1-k/30))
save('shatter', verb(x+sweep(t, 60+260*np.exp(-t*9))*env(t, .002, .25)*.8, 1.8, .3, 16), .8)
save('ascend', verb(np.concatenate([arp([50, 57, 62, 66, 69, 74, 78, 81, 86, 90, 93, 98], .085, bell, 3.2), np.zeros(int(SR*.4))])+np.pad(pad((50, 57, 62, 66, 74), 2.6, .25, 1.6, 2600), (0, 10**6))[:int(SR*(.085*12+3.3))+int(SR*.4)]*1.1, 3., .36, 17), .8)
n = SR*12; t = np.arange(n)/SR; ch = []; r = np.random.default_rng(65)  # night on the island: crickets over a soft sea breeze
for c in (0, 1):
    x = pn(n, 110+c, 120, 520); x = x/x.std()*.16
    for f, rate, ph, g in ((4180, 3, .1, .13), (4630, 2, .55, .09), (3720, 4, .33, .07)): u = (t*rate*.5+ph+c*.013) % 1; x += np.sin(2*np.pi*f*t)*g*(u < .30)*np.sin(np.pi*np.clip(u/.30, 0, 1))*(.5+.5*np.sin(2*np.pi*33*t))*(.45+.55*np.sin(2*np.pi*t/12*(2 if rate == 3 else 1)+ph*9+c)**2)
    ch.append(x)
save('amb_night', np.stack(ch, 1), .42)
n = SR*10; t = np.arange(n)/SR; ch = []  # wind and rain around the altar
for c in (0, 1): a = pn(n, 120+c, 140, 620); b = pn(n, 130+c, 1400, 9000); e = .55+.45*np.sin(2*np.pi*t/5+c); ch.append(a/a.std()*.7*e+b/b.std()*.30*(.8+.2*np.sin(2*np.pi*t/2.5+c)))
save('amb_storm', np.stack(ch, 1), .5)
# storm: war drums, a rising ostinato and low brass, 132 bpm, 8 bars
bt = 60/132; L = 8*4*bt; x = np.zeros(int((L+4)*SR)); RT = (38, 38, 34, 36, 38, 41, 34, 33)
for b in range(8):
    rt = RT[b]; add(x, b*4*bt, pad((rt, rt+7, rt+12, rt+(15 if b in (0, 1, 4) else 16)), 4*bt, .12, .5, 760), .62)
    for s in range(16):
        p = (b*4+s*.25)*bt
        if s in (0, 6, 10): add(x, p, drum(50 if s == 0 else 66, .7), .95 if s == 0 else .55)
        if s in (4, 12): add(x, p, drum(118, .3), .6)
        if b % 4 == 3 and s >= 12: add(x, p, drum(90+12*(s-12), .3), .5)
        add(x, p, mallet(m2f(rt+24+(0, 7, 12, 7, 3, 7, 12, 15, 0, 7, 12, 7, 14, 12, 7, 3)[s]), .5, .8), .12+.05*(s % 4 == 0)); add(x, p, hat(), .07)
w = verb(x, 1.8, .22, 18, 4200); save('mus_storm', loopify(w, int(L*SR)), .62)
print('audio ok')

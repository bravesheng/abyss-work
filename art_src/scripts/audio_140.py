"""Sounds of update 1.4.0: 死音盲區, picking things up under water, the guild stamp and 重生. Borrows the helpers of audio.py without running it."""
import ast, os
H = os.path.dirname(os.path.abspath(__file__)); src = open(f'{H}/audio.py').read(); keep = {'SR', 'O', 'rng', 'T', 'nz', 'env', 'm2f', 'hat'}; __file__ = f'{H}/audio.py'
exec(compile(ast.Module([n for n in ast.parse(src).body if isinstance(n, (ast.Import, ast.ImportFrom, ast.FunctionDef)) or isinstance(n, ast.Assign) and getattr(n.targets[0], 'id', '') in keep], []), 'audio.py', 'exec'))
# picked up: two soft wooden notes in a bubble
x = np.zeros(int(SR*.7)); t = T(.16); add(x, 0, sweep(t, 300+700*(t/.16)**1.5)*env(t, .01, .05), .6); add(x, .05, mallet(m2f(79), .5, .4), .7); add(x, .13, mallet(m2f(86), .5, .4), .8); save('pickup', verb(x, .5, .15, 41), .55)
# an eyeball: wet and small
t = T(.42); x = filt(nz(.42), 300, 1500)*np.exp(-((t-.05)/.035)**2)+.8*sweep(t, 190+260*np.exp(-((t-.10)/.05)**2))*np.exp(-((t-.12)/.06)**2)+.35*filt(nz(.42), 900, 3800)*np.exp(-((t-.20)/.03)**2); save('squish', x, .6)
# the guild stamp, then a short fanfare for a finished job
t = T(.35); st = np.sin(2*np.pi*95*t)*env(t, .001, .05)+.6*filt(nz(.35), 200, 1800)*env(t, .001, .025)+.4*np.sin(2*np.pi*260*t)*env(t, .001, .03); save('stamp', st, .75)
x = np.zeros(int(SR*2.4)); add(x, 0, st, .8); [add(x, .16+.10*i, bell(m2f(m), 1.6), .30) for i, m in enumerate((67, 71, 74, 79))]; [add(x, .62, mallet(m2f(m), 1.4, .4), .32) for m in (67, 71, 74, 79, 83)]; save('quest', verb(x, 1.4, .24, 42), .7)
# 重生: everything is drawn in, one heartbeat of silence, then it opens
x = np.zeros(int(SR*6.2)); t = T(2.2); rise = filt(nz(2.2), 200, 4200)*(t/2.2)**3+.5*sweep(t, 70+420*(t/2.2)**3)*(t/2.2)**2; add(x, 0, rise/np.abs(rise).max(), .75); add(x, 2.42, drum(36, 2.6), 1.0)
for i, m in enumerate((50, 57, 62, 66, 69, 74, 78, 81, 86)): add(x, 2.44+.055*i, bell(m2f(m), 3.4), .24)
add(x, 2.44, pad((38, 50, 57, 62, 66), 3.2, .15, 1.6, 1800), .8); save('reborn', verb(x, 3.0, .35, 43, 5200), .85)
# 死音盲區, 44 s: mostly nothing. A floor of sub bass, one far bell without echo, a breath played backwards, a slow pulse that sometimes misses
L = 44.; x = np.zeros(int((L+6)*SR)); n = len(x); tt = np.arange(n)/SR
add(x, 0, np.sin(2*np.pi*34.6*tt)*(.55+.45*np.sin(2*np.pi*tt/22))+.6*np.sin(2*np.pi*36.1*tt), .16); b = pn(n, 211, 25, 110); add(x, 0, b/b.std()*(.4+.6*np.sin(2*np.pi*tt/11)**2), .05)
for o, m, g in ((3.0, 61, .20), (14.5, 60, .16), (25.2, 61, .20), (36.0, 54, .22)): t = T(1.6); add(x, o, (np.sin(2*np.pi*m2f(m)*t)+.35*np.sin(2*np.pi*m2f(m)*2.76*t)*np.exp(-t*5))*np.minimum(t/.004, 1)*np.exp(-t*3.4), g)
for o in (8.2, 19.6, 31.0, 40.4): t = T(2.6); add(x, o, filt(nz(2.6), 350, 1500)*(t/2.6)**3*np.minimum((2.6-t)/.05, 1), .10)
for i in range(11):
    if i in (4, 9): continue
    add(x, 1.2+i*4., drum(30, .9), .30); add(x, 1.55+i*4., drum(27, .8), .18)
t = T(5.); add(x, 21.5, sweep(t, m2f(49)+6*np.sin(2*np.pi*.7*t))*np.exp(-((t-2.5)/1.2)**2)+.7*sweep(t, m2f(50)+5*np.sin(2*np.pi*.9*t))*np.exp(-((t-2.7)/1.2)**2), .07)
save('mus_dead', loopify(verb(x, 1.2, .12, 44, 1200), int(L*SR)), .55); print('audio 1.4.0 ok')

import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
def palm(name, H, lean, seed, nf=13):
    reset(); r = random.Random(seed); b = B('Palm'); tr = lambda t: Vector((lean*t**1.9, .12*math.sin(t*4+seed), H*t))
    n = 46; pts = []; rs = []
    for i in range(n): t = i/(n-1); pts.append(tr(t)-Vector((0, 0, .35*(1-t)))); rs.append((.20*(1-t)**2+.105-.02*t)*(1+(.10 if i % 2 else -.02))+.10*max(0, .06-t)*12*.4)
    b.tube(pts, rs, '#c2a07a', 'wood', seg=12, cf=lambda c: mul(hexc('#c9ab86'), .82+.3*(int(c.z*9) % 2)))
    top = tr(1.)
    for i in range(5): a = i*1.3+seed; b.ball(.115, top+Vector((math.cos(a)*.17, math.sin(a)*.17, -.10-.05*(i % 2))), (1, 1, 1.15), ('#6f7f3a', '#8a6a3a')[i % 2], sub=2)
    g0, g1, g2 = hexc('#2f7a34'), hexc('#69b53f'), hexc('#c9c552')
    for i in range(nf):
        a = i/nf*2*math.pi*2.0+r.uniform(-.2, .2)+(.24 if i >= nf//2 else 0); lay = i/nf; el = 1.05-1.15*lay+r.uniform(-.1, .1); Ln = 2.35*r.uniform(.9, 1.1); d = Vector((math.cos(a), math.sin(a), 0)); sd = Vector((-math.sin(a), math.cos(a), 0)); P = []; p = top.copy(); ang = el; ns = 18
        for k in range(ns+1): P.append(p.copy()); p += (d*math.cos(ang)+Vector((0, 0, math.sin(ang))))*Ln/ns; ang -= (1.55+.35*lay)/ns*(1+.5*k/ns)
        b.tube(P[::2], [.026*(1-.85*q/9)+.004 for q in range(10)], '#a9b04a', 'leaf', seg=5)
        bm = b.bm; mi = b._mi('leaf')
        for k in range(1, ns+1):
            for sx in (-1, 1):
                for h in (0, .5):
                    t = (k-h)/ns; q = P[k-1].lerp(P[k], 1-h); tan = (P[k]-P[k-1]).normalized(); up = sd.cross(tan)*1.; up = up if up.z > 0 else -up
                    ll = .66*math.sin(math.pi*min(1, t*.86+.13))**.7*r.uniform(.9, 1.08); out = (sd*sx*.86+tan*.62+up*.10).normalized(); w = tan*.036; tw = up*.012
                    m = q+out*ll*.5+up*.02-Vector((0, 0, .05*ll)); e = q+out*ll-Vector((0, 0, .32*ll)); vs = [bm.verts.new(v) for v in (q-w*.7, q+w*.7, m+w+tw, m-w-tw, e)]
                    c0 = [x*(1-t*.6)+y*t*.6 for x, y in zip(g0, g1)]; c1 = [x*(1-t*.35)+y*t*.35 for x, y in zip(g1, g2)]; cs = (c0, c0, [(x+y)/2 for x, y in zip(c0, c1)], [(x+y)/2 for x, y in zip(c0, c1)], c1); uvs = ((t, 0), (t, 0), (t, .5), (t, .5), (t, 1))
                    for ix in ((0, 1, 2, 3), (3, 2, 4)):
                        f = bm.faces.new([vs[j] for j in ix]); f.material_index = mi; f.smooth = True
                        for l, j in zip(f.loops, ix): l[b.uv].uv = uvs[j]; l[b.co] = (*cs[j], 1)
    o = b.done(); bake([o], 1.2, 0., .8); export(name, [o])
def rocks():
    reset(); obs = []
    for i, (sc, f) in enumerate((((1, .85, .8), 11), ((1.25, .8, .62), 9), ((.8, .9, 1.25), 12), ((1.4, 1.1, .5), 10))):
        b = B(f'Rock{i}'); b.rock(1., (0, 0, .18), sc, (0, 0, i*50), '#ffffff', 5, 11+i*7, f, .2); o = b.done(ratio=.10); obs.append(o)
    smooth_angle(obs, 40)
    for o in obs: 
        for q in obs: q.hide_render = q is not o
        bake([o], 1.2, -.1, 1.)
    export('rocks', obs)
def plants():
    reset(); obs = []; r = random.Random(4)
    def blade(b, base, d, L, w, bend, c0, c1, seg=3):
        bm = b.bm; mi = b._mi('leaf'); sd = Vector((-d.y, d.x, 0)); rows = []
        for i in range(seg+1): t = i/seg; p = base+d*(bend*L*t*t)+Vector((0, 0, L*(t-.28*bend*t*t))); ww = w*(1-t**1.6); rows.append((t, [bm.verts.new(p-sd*ww), bm.verts.new(p+sd*ww)] if i < seg else [bm.verts.new(p)]))
        for (t0, a), (t1, c) in zip(rows, rows[1:]):
            vs = [a[0], a[1], c[1], c[0]] if len(c) == 2 else [a[0], a[1], c[0]]; ts = [t0, t0, t1, t1]; f = bm.faces.new(vs); f.material_index = mi; f.smooth = True
            for l, t in zip(f.loops, ts): l[b.uv].uv = (.5, t); l[b.co] = (*[x*(1-t)+y*t for x, y in zip(c0, c1)], .35+.65*t)
    for nm, n, L, w, c0, c1 in (('Grass', 11, .34, .013, '#2f6f2a', '#8fc24a'), ('GrassTall', 13, .62, .015, '#4a7a30', '#c9c868')):
        b = B(nm)
        for i in range(n): a = r.uniform(0, 6.28); blade(b, Vector((math.cos(a)*.07*r.random(), math.sin(a)*.07*r.random(), 0)), Vector((math.cos(a), math.sin(a), 0)), L*r.uniform(.65, 1.1), w, r.uniform(.25, .75), hexc(c0), hexc(c1))
        obs.append(b.done(weld=False))
    b = B('Flower')
    for i in range(5):
        a = i*1.26; p = Vector((math.cos(a)*.09, math.sin(a)*.09, 0)); h = r.uniform(.2, .32); b.tube([p, p+Vector((0, 0, h))], .004, '#5a8f3a', 'leaf', seg=4); c = ('#f7e9f2', '#f0c64a', '#e87a8f', '#ffffff', '#c98ae0')[i]
        for k in range(6): q = k/6*6.28; b.ball(.019, p+Vector((math.cos(q)*.022, math.sin(q)*.022, h+.004)), (1.2, .8, .35), c, 'leaf', sub=1, rot=(0, -15, math.degrees(q)))
        b.ball(.012, p+Vector((0, 0, h+.006)), color='#e8a02f', mat='leaf', sub=1)
    obs.append(b.done())
    b = B('Bush'); g0, g1 = hexc('#2a6a34'), hexc('#7dbb45')
    for i in range(210):
        z = r.uniform(-.1, 1); a = r.uniform(0, 6.28); n = Vector((math.cos(a)*math.sqrt(1-z*z), math.sin(a)*math.sqrt(1-z*z), z)); p = Vector((n.x*.62, n.y*.62, max(.04, n.z*.5+.06)))*r.uniform(.78, 1.05); t = (n+Vector((r.uniform(-.6, .6), r.uniform(-.6, .6), r.uniform(-.1, .5)))).normalized(); sd = t.cross(Vector((0, 0, 1))).normalized(); L = r.uniform(.15, .24); up = sd.cross(t); vs = [b.bm.verts.new(v) for v in (p, p+t*L*.45+sd*L*.27, p+t*L-Vector((0, 0, .035)), p+t*L*.45-sd*L*.27, p+t*L*.5-up*.022)]; mi = b._mi('leaf'); k = r.random()*.6+.4*max(0, n.z)
        for ix in ((0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4)):
            f = b.bm.faces.new([vs[j] for j in ix]); f.material_index = mi; f.smooth = True
            for l, j in zip(f.loops, ix): l[b.uv].uv = (.5, .15 if j == 0 else .5); l[b.co] = (*[x*(1-k)+y*k for x, y in zip(g0, g1)], (.35+.65*max(0, n.z))*(.6 if j == 0 else 1))
    obs.append(b.done(weld=False))
    b = B('Kelp')
    for i in range(7):
        a = i*.9; ph = r.uniform(0, 6); H = r.uniform(2.2, 4.4); base = Vector((math.cos(a)*.35, math.sin(a)*.35, 0))
        f = lambda u, v, base=base, ph=ph, H=H: base+Vector((math.sin(v*5+ph)*.18*v+(u-.5)*.17*math.sin(math.pi*min(1, v*.93+.06))*math.cos(v*3+ph), math.cos(v*4+ph)*.16*v+(u-.5)*.17*math.sin(v*3+ph), H*v))
        b.grid(f, 2, 16, cfuv=lambda u, v: [x*(1-v)+y*v for x, y in zip(hexc('#1d4a3a'), hexc('#8a9a3a'))], mat='leaf')
    obs.append(b.done(weld=False))
    export('plants', obs)
a = sys.argv[-1]
if a == 'palm1': palm('palm1', 5.4, 1.5, 1)
elif a == 'palm2': palm('palm2', 4.3, -1.0, 5, 12)
elif a == 'rocks': rocks()
elif a == 'plants': plants()

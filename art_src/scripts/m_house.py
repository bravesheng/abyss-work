"""Update 1.3.0 (設計稿/深淵作業設計稿 5.jpeg): the five houses, the empty plot, 垃圾, 寶箱, materials and the human-shaped lure of 複聲腔鰻. Front = +Y."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
P = math.pi
def poly(b, pts, th, xf, color, mat='wood'):  # outline in local x/z, extruded th along y
    bm = bmesh.new(); n = len(pts); f = [bm.verts.new((x, th/2, z)) for x, z in pts]; k = [bm.verts.new((x, -th/2, z)) for x, z in pts]; bm.faces.new(f[::-1]); bm.faces.new(k)
    for i in range(n): j = (i+1) % n; bm.faces.new([f[i], f[j], k[j], k[i]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); s = max(abs(p[0]) for p in pts); b.put(bm, mat, color, xf, lambda fc, l: (l.vert.co.x/1.7+.3, .2+l.vert.co.z*.12), smooth=False)
def side(b, L, z0, z1, xf, c, w=.24, mat='wood', gap=(), th=.07):  # vertical planks along local x, gap: (x0, x1, z0, z1) holes
    n = max(1, int(round(L/w))); w = L/n
    for i in range(n):
        x = -L/2+w*(i+.5); segs = [(z0, z1)]
        for g in gap:
            if g[0] < x < g[1]: segs = [q for s in segs for q in ((s[0], min(s[1], g[2])), (max(s[0], g[3]), s[1])) if q[1]-q[0] > .03]
        for a, e in segs: b.box((w-.012, th+rnd.uniform(-.012, .012), e-a), (x, 0, (a+e)/2), (0, rnd.uniform(-.4, .4), 0), color=c, mat=mat, bevel=.010, seg=1, xf=xf)
def logs(b, L, z0, z1, xf, c, h=.20, gap=(), th=.11, mat='wood'):  # horizontal boards
    n = max(1, int(round((z1-z0)/h))); h = (z1-z0)/n
    for i in range(n):
        z = z0+h*(i+.5); segs = [(-L/2, L/2)]
        for g in gap:
            if g[2] < z < g[3]: segs = [q for s in segs for q in ((s[0], min(s[1], g[0])), (max(s[0], g[1]), s[1])) if q[1]-q[0] > .03]
        for a, e in segs: b.box((e-a, th, h-.014), ((a+e)/2, 0, z), color=c, mat=mat, bevel=.016, seg=1, xf=xf)
def frames(w, d): return [M((0, d/2, 0)), M((0, -d/2, 0), (0, 0, 180)), M((w/2, 0, 0), (0, 0, -90)), M((-w/2, 0, 0), (0, 0, 90))]  # front, back, right, left: local +y points out
def window(b, xf, x, z, w=.62, h=.72, c='#f3ead6', box=None, shut=None):
    b.box((w, .03, h), (x, .02, z), color='#ffd88a', mat='glow', bevel=0, xf=xf)
    for s in (-1, 1): b.box((.07, .12, h+.14), (x+s*(w/2+.02), .05, z), color=c, bevel=.012, seg=1, xf=xf); b.box((w+.18, .13, .075), (x, .05, z+s*(h/2+.03)), color=c, bevel=.012, seg=1, xf=xf)
    b.box((.035, .06, h), (x, .05, z), color=c, bevel=.006, seg=1, xf=xf); b.box((w, .06, .035), (x, .05, z+.03), color=c, bevel=.006, seg=1, xf=xf)
    if shut:
        for s in (-1, 1): b.box((w*.48, .045, h+.06), (x+s*(w*.78+.06), .06, z), color=shut, bevel=.012, seg=1, xf=xf); [b.box((w*.38, .02, .035), (x+s*(w*.78+.06), .09, z+q), color=shut, bevel=.004, seg=1, xf=xf) for q in (-.2, 0, .2)]
    if box:
        b.box((w+.1, .2, .14), (x, .17, z-h/2-.1), color='#a8693c', bevel=.014, seg=1, xf=xf)
        for i in range(9): b.ball(.055, (x-w/2+w*i/8, .18+.03*(i % 2), z-h/2+.02+.03*(i % 3)), color=(box, '#4f9a46', '#5fae52')[i % 3], sub=1, xf=xf)
def door(b, xf, x=0, w=.86, h=1.86, c='#7c4a2c', z=.12, arch=False):
    side(b, w, z, z+h, xf@M((x, .02, 0)), c, .17, th=.06)
    for q in (.35, 1.45): b.box((w, .03, .07), (x, .07, z+q), color='#4a4f55', mat='metal', bevel=.006, seg=1, xf=xf)
    for s in (-1, 1): b.box((.1, .16, h+.1), (x+s*(w/2+.05), .05, z+h/2+.03), color='#e9dcc0', bevel=.014, seg=1, xf=xf)
    b.box((w+.34, .19, .12), (x, .06, z+h+.1), color='#e9dcc0', bevel=.014, seg=1, xf=xf); b.ball(.04, (x+w*.36, .09, z+.92), color='#e0b25a', mat='metal', sub=2, xf=xf)
def gable(b, w, d, z, h, over, c, xf=None, rows=7, wall='#c99b66', cols=9, trim='#e9dcc0', wmat='wood'):  # ridge along x; slopes fall to +y and -y
    xf = xf or Matrix(); D = d/2+over; W = w+over*1.4; L = math.hypot(D, h*D/(d/2)); H = h*D/(d/2); an = math.degrees(math.atan2(H, D))
    for s in (-1, 1): poly(b, [(-d/2, 0), (d/2, 0), (0, h)], .09, xf@M((s*(w/2-.05), 0, z), (0, 0, 90)), wall, wmat)
    for s in (-1, 1):
        S = xf@M((0, 0, z+h+.05), (0, 0, 0 if s > 0 else 180))@M((0, 0, 0), (-an, 0, 0)); b.box((W-.06, L, .05), (0, L/2, -.02), color='#7a5a3a', bevel=.01, seg=1, xf=S)
        for r in range(rows):
            y = L*(r+.5)/rows; o = (r % 2)*.5/cols
            for k in range(cols+(r % 2)):
                x0 = max(-W/2, W*(k/cols-.5-o)); x1 = min(W/2, W*((k+1)/cols-.5-o))
                if x1-x0 > .05: b.box((x1-x0-.012, L/rows*1.30, .045), ((x0+x1)/2, y+L/rows*.1, .035+rnd.uniform(-.006, .008)), (-3.2, 0, rnd.uniform(-1, 1)), color=mul(hexc(c), rnd.uniform(.82, 1.14)), mat='cloth', bevel=.010, seg=1, xf=S)
        for e in (-1, 1): b.box((.07, L+.04, .15), (e*(W/2+.01), L/2, .01), color=trim, bevel=.012, seg=1, xf=S)
    b.box((W+.08, .2, .1), (0, 0, z+h+.10), color=trim, bevel=.03, xf=xf)
def chimney(b, x, y, z, h=1.5, c='#a99a88'):
    b.box((.52, .46, h), (x, y, z+h/2), color=c, mat='rock', bevel=.03, seg=1, cuts=4, jitter=.012); b.box((.66, .60, .14), (x, y, z+h+.04), color=c, mat='rock', bevel=.03, seg=1); b.cyl(.13, .2, (x, y, z+h+.1), color='#3a3f45', mat='metal')
def lamp(b, xf, x, z): b.tube([(x, .04, z+.16), (x, .22, z+.2), (x, .26, z+.10)], .014, '#33383e', 'metal', seg=6, xf=xf); b.lathe([(0, 0), (.07, 0), (.085, .05), (.085, .2), (.06, .25), (0, .25)], (x, .26, z-.16), color='#ffcf7a', mat='glow', seg=8, xf=xf); b.lathe([(.05, .24), (.13, .25), (.04, .34), (0, .35)], (x, .26, z-.16), color='#33383e', mat='metal', seg=8, xf=xf)
def deck(b, w, y0, y1, z=.10, c='#b98a58'):
    n = int(w/.22)
    for i in range(n): b.box((w/n-.014, y1-y0, .06), (-w/2+w/n*(i+.5), (y0+y1)/2, z), color=c, bevel=.008, seg=1, jitter=.003)
    b.box((w, .1, .12), (0, y1-.06, z-.06), color='#8f6a42', seg=1)
def barrel(b, loc, h=.72, r=.25, c='#c08a55'):
    pr = [(0, 0), (r*.84, 0), (r*.86, .02)]+[(r*(.86+.16*math.sin(P*t)), h*t) for t in np.linspace(.05, .95, 7)]+[(r*.86, h-.02), (r*.8, h), (0, h-.03)]; b.lathe(pr, loc, color=c, mat='wood', seg=16)
    for t in (.12, .5, .88): R = r*(.86+.16*math.sin(P*t)); b.lathe([(R+.002, h*t-.018), (R+.01, h*t-.012), (R+.01, h*t+.012), (R+.002, h*t+.018)], loc, color='#4a4f55', mat='metal', seg=16)
def base(b, w, d, z=.12, c='#b9ae9f'):
    for i, F in enumerate(frames(w+.16, d+.16)):
        L = (w if i < 2 else d)+.24; n = int(L/.5)
        for k in range(n): b.box((L/n-.02, .3, z+.35), (-L/2+L/n*(k+.5), -.10, z/2-.17), color=mul(hexc(c), rnd.uniform(.85, 1.1)), mat='rock', bevel=.04, seg=1, xf=F, jitter=.01)
    b.box((w, d, .1), (0, 0, z), color='#a87a4a', bevel=.01, seg=1)
def fish_sign(b, xf, x, z): b.box((.8, .05, .34), (x, .10, z), color='#e2c28e', bevel=.02, seg=1, xf=xf); b.text('作業員', .2, (0, 0, 0), (0, 0, 0), '#20323a', .008) if False else b.tube([(x-.22, .14, z), (x-.06, .15, z+.08), (x+.1, .15, z+.02), (x+.22, .14, z+.09), (x+.22, .14, z-.09), (x+.1, .15, z-.02), (x-.06, .15, z-.08)], .014, '#c8432f', 'vcol', seg=5, xf=xf, closed=True)
def ring_mark(b, xf, R=.5, g='glow', c='#7feaff'):  # the 魚環 of the design sheet
    A = np.linspace(0, 2*P, 41)[:-1]; b.tube([(math.cos(a)*R, 0, math.sin(a)*R) for a in A], .045, c, g, seg=8, xf=xf, closed=True); b.tube([(math.cos(a)*R*1.16, 0, math.sin(a)*R*1.16) for a in A], .02, '#e8b25a', 'metal', seg=6, xf=xf, closed=True)
    for q in range(4): a = q*P/2; e = Vector((math.cos(a), 0, math.sin(a))); s = Vector((-math.sin(a), 0, math.cos(a))); b.tube([e*R*1.16+s*.14*R, e*R*1.62, e*R*1.16-s*.14*R], .022, '#e8b25a', 'metal', seg=6, xf=xf)

def plot():
    reset(); b = B('Plot'); C = [(-2.3, -1.9), (2.3, -1.9), (2.3, 1.9), (-2.3, 1.9)]
    for x, y in C: b.box((.09, .09, .9), (x, y, .32), (rnd.uniform(-4, 4), rnd.uniform(-4, 4), 20), color='#a87a4a', bevel=.012, seg=1)
    for i in range(4): p, q = Vector((*C[i], .6)), Vector((*C[(i+1) % 4], .6)); b.tube([p.lerp(q, t)-Vector((0, 0, .12*math.sin(P*t))) for t in np.linspace(0, 1, 9)], .014, '#d9c79a', 'cloth', seg=5)
    b.box((.1, .1, 1.5), (0, 2.1, .6), color='#a87a4a', bevel=.012); b.box((1.25, .06, .62), (0, 2.17, 1.12), (0, 2, 0), color='#e2c28e', bevel=.02); b.text('空地', .36, (0, 2.21, 1.13), (90, 2, 180), '#20323a')
    for i in range(7): b.box((.2, 1.9, .06), (-1.2+rnd.uniform(-.04, .04)+(i % 3)*.24, -.5, .06+.065*(i//3)), (0, 0, rnd.uniform(-4, 4)), color='#c99b66', bevel=.008, seg=1)
    for i in range(7): b.rock(rnd.uniform(.16, .28), (1.1+rnd.uniform(-.4, .4), -.6+rnd.uniform(-.5, .5), .08+(.2 if i > 4 else 0)), seed=i, sub=2)
    finish('house0', b, floor=0, dist=.5, ang=35)
def h1():  # 海邊小屋: driftwood shack
    reset(); b = B('House1'); w, d = 3.3, 2.7; F = frames(w, d); base(b, w, d, .08, '#a79c8b'); deck(b, 2.0, d/2+.05, d/2+1.0, .06, '#a98357')
    pal = ('#b8936a', '#a98a6a', '#c4a27a', '#8fa3a0'); g = [(-.95, -.09, .1, 2.0), (.42, 1.18, .95, 1.6)]
    for i, xf in enumerate(F):
        L = w if i < 2 else d; n = int(L/.25)
        for k in range(n): side(b, L/n, .1, 2.15+rnd.uniform(-.03, .05), xf@M((-L/2+L/n*(k+.5), 0, 0)), pal[rnd.randrange(4)], .25, gap=[(q[0]+L/2-L/n*(k+.5), q[1]+L/2-L/n*(k+.5), q[2], q[3]) for q in g] if i == 0 else ())
    door(b, F[0], -.52, .78, 1.82, '#5f7f86', .1); window(b, F[0], .80, 1.28, .62, .58, '#d9c39a'); window(b, F[2], 0, 1.3, .6, .55, '#d9c39a')
    gable(b, w, d, 2.12, .95, .32, '#8b7a63', rows=5, cols=7, wall='#a98a6a', trim='#8f6a42'); b.box((.9, .7, .03), (.7, .95, 2.72), (-33, 0, 8), color='#5d8f9b', mat='metal', bevel=.006, seg=1)
    barrel(b, (-1.95, 1.2, 0)); lamp(b, F[0], .10, 1.75); b.tube([(1.5, 1.42, 1.9), (1.2, 1.5, 1.55), (.9, 1.5, 1.45), (.6, 1.46, 1.6)], .012, '#d9c79a', 'cloth', seg=5); b.ball(.12, (1.7, 1.55, 1.5), color='#d8562f', mat='vcol', sub=2)
    finish('house1', b, floor=0, dist=.8, ang=35)
def h2():  # 木造小屋
    reset(); b = B('House2'); w, d = 4.2, 3.2; F = frames(w, d); base(b, w, d, .22); deck(b, w-.2, d/2+.05, d/2+1.35, .2)
    c = '#5f97a6'; z1 = 2.45; logs(b, w, .24, z1, F[0], c, gap=[(-.5, .5, .2, 2.2), (-1.82, -.95, 1.0, 1.95), (.95, 1.82, 1.0, 1.95)]); logs(b, w, .24, z1, F[1], c); logs(b, d, .24, z1, F[2], c, gap=[(-.42, .42, 1.0, 1.95)]); logs(b, d, .24, z1, F[3], c)
    for x in (-1, 1):
        for y in (-1, 1): b.box((.18, .18, z1-.2), (x*w/2, y*d/2, z1/2+.1), color='#f3ead6', bevel=.02, seg=1)
    door(b, F[0], 0, .9, 1.88, '#b5523a', .22); [window(b, F[0], s*1.38, 1.47, .7, .76, box='#f08a9c', shut=None) for s in (-1, 1)]; window(b, F[2], 0, 1.47, .7, .76, shut='#b5523a'); window(b, F[3], 0, 1.47, .7, .76, shut='#b5523a')
    gable(b, w, d, z1, 1.35, .34, '#b0452f', rows=7, cols=9, wall=c); chimney(b, -1.35, -.55, 2.6, 1.55)
    for x in (-w/2+.2, -.75, .75, w/2-.2): b.box((.1, .1, 2.05), (x, d/2+1.22, 1.22), color='#f3ead6', bevel=.014, seg=1)
    b.box((w+.3, .1, .12), (0, d/2+1.22, 2.27), color='#f3ead6', bevel=.014, seg=1)
    for i in range(12): b.box((w/12+.01, 1.62, .05), (-w/2+(w)/12*(i+.5), d/2+.62, 2.46), (-9, 0, 0), color=mul(hexc('#b0452f'), rnd.uniform(.85, 1.1)), mat='cloth', bevel=.008, seg=1)
    for s in (-1, 1):
        b.box((1.25, .06, .07), (s*1.32, d/2+1.22, .98), color='#f3ead6', bevel=.01, seg=1); [b.box((.05, .05, .74), (s*(.82+.2*k), d/2+1.22, .6), color='#f3ead6', bevel=.008, seg=1) for k in range(6)]
    b.box((1.4, .34, .12), (0, d/2+1.55, .06), color='#b98a58', seg=1); lamp(b, F[0], .72, 1.95); barrel(b, (w/2+.35, 1.1, 0)); finish('house2', b, floor=0, dist=.9, ang=35)
def two(b, w, d, up, roof, dc, z1=2.7, z2=5.0, jut=.22):  # stone ground floor, timbered first floor
    F = frames(w, d); base(b, w, d, .22, '#a79d90'); stone = '#c9bfae'; gp = [(-.52, .52, .2, 2.25), (-w/2+.45, -w/2+1.35, 1.0, 1.98), (w/2-1.35, w/2-.45, 1.0, 1.98)]
    for i, xf in enumerate(F):
        L = (w if i < 2 else d)+.1; g = gp if i == 0 else [(-.45, .45, 1.0, 1.98)]; r = 0; z = .24
        while z < z1-.01:
            h = min(rnd.uniform(.26, .36), z1-z); h = z1-z if z1-z-h < .15 else h; x = -L/2; r += 1
            while x < L/2-.01:
                q = min(rnd.uniform(.38, .66), L/2-x); q = L/2-x if L/2-x-q < .2 else q; xc = x+q/2; zc = z+h/2
                if not any(a-q*.35 < xc < e+q*.35 and lo-.02 < zc < hi+.1 for a, e, lo, hi in g): b.box((q-.022, .22, h-.022), (xc, -.02, zc), color=mul(hexc(stone), rnd.uniform(.78, 1.12)), mat='rock', bevel=.035, seg=1, xf=xf)
                x += q
            z += h
        b.box((L-.16, .1, z1-.3), (0, -.10, z1/2+.12), color='#8d8478', mat='rock', bevel=0, xf=xf) if i else [b.box((e-a, .1, z1-.3), ((a+e)/2, -.10, z1/2+.12), color='#8d8478', mat='rock', bevel=0, xf=xf) for a, e in ((-w/2, -w/2+.45), (-w/2+1.35, -.55), (.55, w/2-1.35), (w/2-.45, w/2))]
    W, D = w+jut*2, d+jut*2; b.box((W, D, .16), (0, 0, z1+.04), color='#8a5f3a', bevel=.02, seg=1); G = frames(W, D)
    for i, xf in enumerate(G):
        L = W if i < 2 else D; b.box((L, .10, z2-z1-.1), (0, -.06, (z1+z2)/2+.05), color=up, mat='cloth', bevel=0, xf=xf); n = max(3, int(round(L/1.15)))
        for k in range(n+1): b.box((.13, .15, z2-z1-.05), (-L/2+L*k/n, -.02, (z1+z2)/2+.05), color='#7a5232', bevel=.014, seg=1, xf=xf)
        for z in (z1+.16, z2-.06): b.box((L+.1, .15, .13), (0, -.02, z), color='#7a5232', bevel=.014, seg=1, xf=xf)
        for k in (0, n-1): x0, x1 = -L/2+L*k/n, -L/2+L*(k+1)/n; b.box((math.hypot(x1-x0, z2-z1)*.86, .12, .10), ((x0+x1)/2, -.02, (z1+z2)/2+.05), (0, (-1 if k == 0 else 1)*math.degrees(math.atan2(z2-z1, x1-x0)), 0), color='#7a5232', bevel=.012, seg=1, xf=xf)
    door(b, F[0], 0, .94, 1.9, dc, .22); [window(b, F[0], s*(w/2-.9), 1.5, .74, .78, box='#ffd36a') for s in (-1, 1)]; [window(b, F[i], 0, 1.5, .74, .78) for i in (1, 2, 3)]
    return F, G, W, D
def h3():  # 石砌兩層屋
    reset(); b = B('House3'); w, d = 4.6, 3.6; F, G, W, D = two(b, w, d, '#f0e3c6', '#3f6f8a', '#2f6f7a'); gable(b, W, D, 5.0, 1.6, .34, '#3f6f8a', rows=8, cols=10, wall='#f0e3c6', wmat='cloth')
    [window(b, G[0], x, 3.95, .72, .92, shut='#2f6f7a') for x in (-1.35, 1.35)]; window(b, G[0], 0, 3.95, .7, .92); [window(b, G[i], 0, 3.95, .72, .92, shut='#2f6f7a') for i in (1, 2, 3)]
    b.box((1.7, .8, .08), (0, D/2+.36, 2.84), color='#8a5f3a', bevel=.014, seg=1); [b.box((.05, .05, .62), (-.8+.2*k, D/2+.72, 3.18), color='#f3ead6', bevel=.008, seg=1) for k in range(9)]; b.box((1.74, .07, .07), (0, D/2+.72, 3.5), color='#f3ead6', bevel=.01, seg=1); [b.box((.06, .75, .07), (s*.84, D/2+.36, 3.5), color='#f3ead6', bevel=.01, seg=1) for s in (-1, 1)]
    chimney(b, 1.5, -.7, 5.3, 1.7); [lamp(b, F[0], s*.82, 1.95) for s in (-1, 1)]; b.box((1.6, .5, .14), (0, d/2+.36, .06), color='#c3bbae', mat='rock', bevel=.03, seg=1); barrel(b, (-w/2-.35, .9, 0)); barrel(b, (-w/2-.4, .3, 0), .6, .22); finish('house3', b, floor=0, dist=1., ang=35)
def tower(b, x, y, r, z, c, roof, rh):
    b.lathe([(0, -.3), (r+.14, -.3), (r+.12, .2), (r, .3)]+[(r*(1-.02*k), .3+(z-.3)*k/6) for k in range(1, 7)]+[(r+.16, z+.05), (r+.18, z+.2), (0, z+.2)], (x, y, 0), color=c, mat='rock', seg=24)
    for i in range(3):
        for k in range(3): a = P*(.05+.45*k)+i*.35; b.box((.07, .36, .62), (x+math.cos(a)*(r-.01), y+math.sin(a)*(r-.01), 1.5+i*(z-2.2)/2), (0, 0, math.degrees(a)), color='#ffd88a', mat='glow', bevel=0); b.box((.10, .50, .09), (x+math.cos(a)*(r+.01), y+math.sin(a)*(r+.01), 1.14+i*(z-2.2)/2), (0, 0, math.degrees(a)), color='#f3ead6', bevel=.01, seg=1); b.box((.10, .50, .09), (x+math.cos(a)*(r+.01), y+math.sin(a)*(r+.01), 1.86+i*(z-2.2)/2), (0, 0, math.degrees(a)), color='#f3ead6', bevel=.01, seg=1)
    if roof: b.lathe([(r+.42, z+.12), (r+.40, z+.22), (r*.72, z+.2+rh*.45), (r*.30, z+.2+rh*.80), (.05, z+.2+rh), (0, z+.2+rh)], (x, y, 0), color=roof, mat='cloth', seg=24); b.tube([(x, y, z+rh), (x, y, z+rh+.9)], [.03, .008], '#e8b25a', 'metal', seg=6); b.ball(.09, (x, y, z+rh+.32), color='#e8b25a', mat='metal', sub=2)
def h4():  # 海景大宅
    reset(); b = B('House4'); w, d = 4.8, 3.8; F, G, W, D = two(b, w, d, '#f4ecd8', '#7a3b52', '#8a3a4c'); gable(b, W, D, 5.0, 1.75, .36, '#8a3f58', rows=8, cols=10, wall='#f4ecd8', wmat='cloth')
    [window(b, G[0], x, 3.95, .78, 1.0, box='#f08a9c') for x in (-1.5, 0, 1.5)]; [window(b, G[i], 0, 3.95, .78, 1.0) for i in (1, 3)]; tower(b, w/2+.55, -.35, 1.25, 6.6, '#d8cdbb', '#8a3f58', 2.5); chimney(b, -1.7, -.8, 5.3, 1.8)
    for x in (-2.0, -.85, .85, 2.0): b.cyl(.10, 2.3, (x, d/2+1.35, .15), color='#f3ead6', r2=.085, mat='vcol', seg=12)
    deck(b, 4.6, d/2+.05, d/2+1.6, .16, '#c39a68'); b.box((4.7, 1.7, .14), (0, d/2+.86, 2.52), color='#f3ead6', bevel=.03, seg=1); [b.box((.05, .05, .5), (-2.25+.25*k, d/2+1.62, 2.84), color='#f3ead6', bevel=.008, seg=1) for k in range(19)]; b.box((4.7, .08, .07), (0, d/2+1.62, 3.1), color='#f3ead6', bevel=.012, seg=1)
    [lamp(b, F[0], s*.82, 1.95) for s in (-1, 1)]; [b.box((1.6, .34, .12), (0, d/2+1.75+.3*k, .10-.09*k), color='#c3bbae', mat='rock', bevel=.03, seg=1) for k in range(2)]
    for s in (-1, 1): b.lathe([(0, 0), (.2, 0), (.28, .3), (.30, .34), (.24, .34), (0, .30)], (s*1.35, d/2+1.95, 0), color='#c9764a', mat='vcol', seg=14); [b.ball(.13, (s*1.35+math.cos(k*1.3)*.12, d/2+1.95+math.sin(k*1.3)*.12, .42+.07*(k % 3)), color=('#5fae52', '#f08a9c', '#4f9a46')[k % 3], sub=1) for k in range(8)]
    finish('house4', b, floor=0, dist=1., ang=35)
def h5():  # 深淵觀測所: everything above plus a dome with a 魚環
    reset(); b = B('House5'); w, d = 5.0, 3.9; F, G, W, D = two(b, w, d, '#e9f0ee', '#1f3f58', '#17384a'); gable(b, W, D, 5.0, 1.75, .36, '#274d69', rows=8, cols=10, wall='#e9f0ee', wmat='cloth', trim='#e8c887')
    [window(b, G[0], x, 3.95, .78, 1.0, c='#e8c887') for x in (-1.55, 1.55)]; ring_mark(b, G[0]@M((0, .16, 3.95)), .42); [window(b, G[i], 0, 3.95, .78, 1.0, c='#e8c887') for i in (1, 3)]
    x, y, r, z = w/2+.65, -.3, 1.45, 7.4; tower(b, x, y, r, z, '#cfd3d2', None, 0); b.lathe([(r+.34, z+.14), (r+.36, z+.26), (r+.10, z+.30), (r+.10, z+.45)], (x, y, 0), color='#e8b25a', mat='metal', seg=32)
    b.lathe([((r+.06)*math.cos(t), z+.45+(r+.06)*math.sin(t)) for t in np.linspace(0, P/2, 11)[:-1]]+[(0, z+.45+r+.06)], (x, y, 0), color='#3b6f86', mat='metal', seg=32)
    for t in np.linspace(.12, 1.35, 7): b.box((.5, .10, .24), (x, y+(r+.05)*math.cos(t), z+.45+(r+.05)*math.sin(t)), (math.degrees(t)-90, 0, 0), color='#9ff4ff', mat='glow', bevel=0)
    b.tube([(x, y+.7, z+1.1), (x, y+2.0, z+1.95)], .17, '#e8b25a', 'metal', seg=14); b.tube([(x, y+1.9, z+1.88), (x, y+2.3, z+2.14)], .22, '#c98f3a', 'metal', seg=14); ring_mark(b, M((x, y, z+3.2)), .62); b.tube([(x, y, z+1.8), (x, y, z+2.62)], .035, '#e8b25a', 'metal', seg=6)
    for q in (-2.05, -.9, .9, 2.05): b.cyl(.10, 2.3, (q, d/2+1.35, .15), color='#e9f0ee', r2=.085, mat='vcol', seg=12); b.lathe([(.12, 0), (.15, .04), (.12, .09)], (q, d/2+1.35, 2.34), color='#e8b25a', mat='metal', seg=12)
    deck(b, 4.7, d/2+.05, d/2+1.6, .16, '#8fa0a0'); b.box((4.8, 1.7, .14), (0, d/2+.86, 2.52), color='#e8c887', bevel=.03, seg=1); [b.box((.05, .05, .5), (-2.3+.255*k, d/2+1.62, 2.84), color='#e9f0ee', bevel=.008, seg=1) for k in range(19)]; b.box((4.8, .08, .07), (0, d/2+1.62, 3.1), color='#e8b25a', mat='metal', bevel=.012, seg=1)
    [lamp(b, F[0], s*.82, 1.95) for s in (-1, 1)]; [b.box((1.6, .34, .12), (0, d/2+1.75+.3*k, .10-.09*k), color='#c3bbae', mat='rock', bevel=.03, seg=1) for k in range(2)]; chimney(b, -1.8, -.8, 5.3, 1.8)
    for s in (-1, 1): b.cyl(.05, 1.1, (s*1.5, d/2+2.1, 0), color='#33383e', mat='metal', seg=8); b.ball(.15, (s*1.5, d/2+2.1, 1.2), color='#9ff4ff', mat='glow', sub=2)
    finish('house5', b, floor=0, dist=1., ang=35)

def tex_ring(b, R, r, z, c, mat, n=36, seg=12, k=1.): b.tube([(math.cos(a)*R, math.sin(a)*R, z) for a in np.linspace(0, 2*P, n+1)[:-1]], r, c, mat, seg=seg, closed=True)
def junk():
    reset(); b = B('Tire'); b.lathe([(.20, -.10), (.24, -.125), (.40, -.13), (.46, -.09), (.47, 0), (.46, .09), (.40, .13), (.24, .125), (.20, .10), (.23, 0), (.20, -.10)], color='#2b2f33', mat='cloth', seg=40)
    for i in range(30):
        a = i/30*2*P
        for s in (-1, 1): b.box((.03, .075, .11), (math.cos(a)*.47, math.sin(a)*.47, s*.055), (0, 0, math.degrees(a)+s*18), color='#1d2023', mat='cloth', bevel=.006, seg=1)
    for i in range(9): a = i*2.3; b.ball(.03+.012*(i % 3), (math.cos(a)*(.30+.13*(i % 2)), math.sin(a)*(.30+.13*(i % 2)), .125), (1, 1, .5), ('#8f9a86', '#c9c0a8')[i % 2], sub=2)
    b.tube([(.1, -.42, .14), (.0, -.3, .17), (.05, -.2, .1), (-.06, -.1, .02), (0, .05, -.05)], .016, '#5b7f3e', 'cloth', seg=6); finish('junk_tire', b, floor=None, dist=.2, ang=40)
    reset(); b = B('Boot'); c = '#6b4a35'; b.lathe([(.125, .14), (.13, .2), (.115, .34), (.13, .52), (.145, .60), (.135, .62), (.115, .60), (.10, .40), (0, .38)], (0, -.12, 0), color=c, mat='cloth', seg=20); b.ball(1, (0, .10, .11), (.115, .27, .105), c, 'cloth', sub=3); b.ball(1, (0, .27, .10), (.12, .12, .09), '#59402f', 'cloth', sub=3)
    b.box((.25, .60, .05), (0, .08, .015), color='#2b2624', mat='cloth', bevel=.02); b.box((.23, .17, .09), (0, -.14, .0), color='#2b2624', mat='cloth', bevel=.02)
    for i in range(5): z = .19+.075*i; y = .055-.045*i if i < 3 else -.0; b.tube([(-.07, y+.02, z+.02), (0, y+.05, z), (.07, y+.02, z+.02)], .010, '#d9c79a', 'cloth', seg=5)
    b.ball(.03, (.11, .1, .14), (.6, 1, 1), '#c9c0a8', sub=2); b.tube([(.05, .3, .19), (.12, .33, .12), (.16, .30, .02)], .012, '#5b7f3e', 'cloth', seg=5); finish('junk_boot', b, floor=None, dist=.2, ang=50)
    reset(); b = B('Can'); b.lathe([(0, 0), (.17, 0), (.18, .012), (.165, .03), (.165, .15), (.155, .20), (.165, .26), (.165, .42), (.18, .435), (.17, .45), (.155, .44), (.15, .30), (0, .28)], color='#9a9fa3', mat='metal', seg=28); b.lathe([(.168, .06), (.170, .062), (.169, .14)], color='#c8432f', mat='vcol', seg=28); b.lathe([(.168, .28), (.170, .285), (.170, .39), (.168, .40)], color='#c8432f', mat='vcol', seg=28)
    b.lathe([(0, 0), (.15, 0), (.155, .01), (0, .012)], (0, -.20, .50), (62, 0, 0), color='#a9aeb2', mat='metal', seg=24)
    for i in range(8): a = i*1.9; b.ball(.035, (math.cos(a)*.165, math.sin(a)*.165, .06+.05*i), (1, 1, 1.4), '#8a4a2a', 'cloth', sub=2)
    finish('junk_can', b, floor=None, dist=.15, ang=40)
    reset(); b = B('Drift'); pt = [(-.6, 0, 0), (-.4, .04, .05), (-.15, .0, .04), (.1, -.05, .07), (.35, -.02, .05), (.62, .05, .12)]; b.tube(pt, [.05, .10, .12, .115, .10, .055], '#b9a58c', 'wood', seg=10); b.tube([(.1, -.05, .1), (.2, -.12, .26), (.34, -.12, .40)], [.055, .04, .012], '#b9a58c', 'wood', seg=8); b.tube([(-.28, .03, .08), (-.36, .16, .17), (-.38, .30, .20)], [.045, .03, .010], '#b9a58c', 'wood', seg=8)
    for i in range(7): b.ball(.032, (-.35+i*.12, .06*(-1)**i, .14), (1, 1, .7), ('#e8e2d0', '#8f9a86')[i % 2], sub=2)
    b.tube([(-.1, .1, .1), (-.05, .13, -.04), (.02, .10, -.2), (0, .12, -.3)], .018, '#5b7f3e', 'cloth', seg=5); finish('junk_drift', b, floor=None, dist=.2, ang=45)
    reset(); b = B('Net'); f = lambda u, v: Vector(((u-.5)*1.1*(1-.25*abs(v-.5)), (v-.5)*.9, .22*math.sin(u*P*2.2+1)*math.cos(v*P*1.7)+.12*math.sin(v*9+u*5)-.18*((u-.5)**2+(v-.5)**2)))
    for i in range(12): b.tube([f(i/11, t) for t in np.linspace(0, 1, 15)], .010, '#5f9a8c', 'cloth', seg=4); b.tube([f(t, i/11) for t in np.linspace(0, 1, 15)], .010, '#5f9a8c', 'cloth', seg=4)
    for i in range(6): b.ball(.055, f(i/5, 0)+Vector((0, -.03, 0)), (1, .8, 1), '#e8703a', sub=2)
    b.tube([f(t, 0) for t in np.linspace(0, 1, 15)], .018, '#d9c79a', 'cloth', seg=5); finish('junk_net', b, floor=None, dist=.15, ang=60)
    reset(); b = B('Bottle'); b.lathe([(0, .02), (.06, 0), (.12, .01), (.13, .05), (.13, .34), (.115, .41), (.055, .49), (.045, .60), (.058, .61), (.058, .645), (.04, .65), (0, .65)], color='#4f9f7d', mat='metal', seg=26); b.lathe([(.132, .10), (.134, .11), (.134, .27), (.132, .28)], color='#f0e6cc', mat='cloth', seg=26); b.lathe([(0, .62), (.042, .62), (.045, .70), (0, .71)], color='#b98a58', mat='cloth', seg=12)
    b.tube([(.08, .11, .19), (.0, .136, .22), (-.07, .115, .17)], .008, '#c8432f', 'vcol', seg=4); b.ball(.03, (.12, .03, .40), color='#e8e2d0', sub=2); b.ball(.024, (.115, .06, .36), color='#e8e2d0', sub=2); finish('junk_bottle', b, floor=None, dist=.15, ang=50)
def mats():
    reset(); b = B('MatWood')
    for i in range(6): b.box((.95, .17, .06), (rnd.uniform(-.02, .02), -.18+.18*(i % 3), .03+.066*(i//3)), (0, 0, rnd.uniform(-2, 2)), color='#d0a06a', bevel=.010)
    for x in (-.28, .28): b.tube([(x, -.28, -.005), (x, .28, -.005), (x, .285, .14), (x, -.285, .14)], .016, '#d9c79a', 'cloth', seg=6, closed=True)
    finish('mat_wood', b, floor=0, dist=.2, ang=40); reset(); b = B('MatIron')
    for i in range(4): b.box((.62, .42, .045), (.02*(-1)**i, .015*i, .025+.05*i), (0, 0, (-6, 4, -2, 9)[i]), color=('#8b9299', '#7b8188', '#969da3', '#868c93')[i], mat='metal', bevel=.010)
    for x in (-.22, 0, .22):
        for y in (-.13, .19): b.ball(.026, (x*1.02, y, .205), (1, 1, .6), '#5c6167', 'metal', sub=2)
    finish('mat_iron', b, floor=0, dist=.2, ang=40); reset(); b = B('MatCloth')
    for i in range(4): b.box((.62-.03*i, .46-.02*i, .075), (0, 0, .04+.078*i), (0, 0, (-2, 2, -1, 3)[i]), color=('#e9dcc0', '#c8432f', '#e9dcc0', '#4f8f9b')[i], mat='cloth', bevel=.034, seg=3)
    for k in range(5): tex_ring(b, .15-.012*(k % 2), .024, .345+.036*k, '#d9b67a', 'cloth', 28, 7)
    b.tube([(.15, 0, .36), (.26, .06, .33), (.33, .02, .22), (.34, 0, .10)], .024, '#d9b67a', 'cloth', seg=7); finish('mat_cloth', b, floor=0, dist=.2, ang=50); reset(); b = B('MatGlass')
    for i, (x, y, s, r, c) in enumerate(((-.16, 0, .46, 12, '#8fe0ee'), (.10, .08, .60, -9, '#a8f0f0'), (.27, -.08, .38, 24, '#6fc8de'), (-.32, .10, .30, -28, '#b8f4f0'))): poly(b, [(-.13, 0), (.12, .02), (.15, s*.7), (.02, s), (-.12, s*.62)], .06, M((x, y, .0), (0, r, i*25)), c, 'metal')
    for i in range(8): a = i*2.1; poly(b, [(-.05, 0), (.05, 0), (.01, .10)], .03, M((math.cos(a)*.36, math.sin(a)*.26, .015), (80, 0, a*50)), '#8fe0ee', 'metal')
    finish('mat_glass', b, floor=0, dist=.2, ang=30)
def chests():
    for n, wood, met, tr in ((1, '#a8703f', '#8a7a4a', None), (2, '#4f7f8c', '#d8a63e', None), (3, '#2a2530', '#5a5262', '#ff4a35')):
        reset(); w, d, h = .92, .60, .40; b = B('Base'); F = frames(w, d)
        for i, xf in enumerate(F): logs(b, w if i < 2 else d, .04, h, xf, wood, .12, th=.05)
        b.box((w-.05, d-.05, .05), (0, 0, .04), color=wood, bevel=.01, seg=1)
        for sx in (-1, 1):
            for sy in (-1, 1): b.box((.09, .09, h+.02), (sx*w/2, sy*d/2, h/2+.02), color=met, mat='metal', bevel=.014, seg=1)
        for z in (.05, h-.02): b.box((w+.06, d+.06, .045), (0, 0, z), color=met, mat='metal', bevel=.012, seg=1) if z < .1 else [b.box((L+.06, .06, .05), (0, 0, z), color=met, mat='metal', bevel=.012, seg=1, xf=xf) for xf, L in zip(F, (w, w, d, d))]
        for i in range(46): a = i*2.4; r = .02+.017*i**.72; q = min(r, .36); b.lathe([(0, 0), (.042, 0), (.045, .006), (.042, .013), (0, .013)], (math.cos(a)*q*1.05, math.sin(a)*q*.62, h-.075+.05*(1-q/.36)+rnd.uniform(0, .02)), (rnd.uniform(-28, 28), rnd.uniform(-28, 28), 0), color='#ffcf3a', mat='gold', seg=10)
        for i, c in enumerate(('#ff5a6e', '#5ad0ff', '#8aff9a')): b.ball(.05, (-.22+.21*i, .10-.05*i, h+.0), (1, 1, .8), c, 'neon', sub=1)
        l = B('Lid'); R = d/2; A = np.linspace(0, P, 8)
        for i in range(7): a = (A[i]+A[i+1])/2; l.box((w-.01, R*P/7+.012, .05), (0, math.cos(a)*R, h+.01+math.sin(a)*R*.72), (math.degrees(math.atan2(-math.cos(a)*.72, math.sin(a)))*1., 0, 0), color=wood, bevel=.010, seg=1)
        for x in (-w/2+.02, w/2-.02): poly(l, [(math.cos(a)*R, math.sin(a)*R*.72) for a in np.linspace(0, P, 12)], .05, M((x, 0, h+.01), (0, 0, 90)), wood)
        for x in (-w/2, -.2, .2, w/2): l.tube([(x, math.cos(a)*(R+.03), h+.012+math.sin(a)*(R*.72+.03)) for a in np.linspace(0, P, 13)], .026, met, 'metal', seg=6)
        l.box((.17, .05, .2), (0, R+.045, h+.0), color='#e8b25a', mat='metal', bevel=.02); l.ball(.026, (0, R+.075, h-.01), color='#20242a', sub=2)
        if tr: [l.tube([(x, math.cos(a)*(R+.028), h+.012+math.sin(a)*(R*.72+.028)) for a in np.linspace(.3, P-.3, 11)], .011, tr, 'glow', seg=5) for x in (-.32, 0, .32)]; [b.box((w*.8, .02, .02), (0, s*(d/2+.03), .22), color=tr, mat='glow', bevel=0) for s in (-1, 1)]; [b.ball(.05, (sx*(w/2), sy*(d/2), h+.04), (1, 1, 1.5), '#8a8294', 'metal', sub=1) for sx in (-1, 1) for sy in (-1, 1)]
        o = b.done(); q = l.done(origin=(0, -R, h+.01)); smooth_angle([o, q], 38); bake([o], .2, 0); bake([q], .2, None); export(f'chest{n}', [o, q])
def lure():  # what the 複聲腔鰻 holds above the water: almost a person
    reset(); b = B('Body'); sk = '#c9cfc4'; b.ball(1, (0, 0, .80), (.105, .125, .15), sk, sub=4, fn=None); b.ball(1, (0, .055, .73), (.075, .085, .085), sk, sub=3); b.tube([(0, -.02, .70), (0, -.01, .60), (0, -.02, .50)], [.05, .055, .11], sk, seg=12)
    b.lathe([(.055, .56), (.17, .50), (.215, .42), (.20, .25), (.17, .05), (.12, -.25), (.07, -.6), (.05, -1.2)], (0, -.02, 0), color='#49554f', mat='cloth', seg=18, sc=(1, .62, 1))
    for s in (-1, 1): b.ball(1, (s*.042, .108, .815), (.027, .022, .032), '#0a0c0c', sub=2)
    b.ball(1, (0, .118, .715), (.034, .025, .055), '#0a0c0c', sub=2)
    for i in range(26): a = -P*.08+P*1.16*i/25+P; x, y = math.cos(a), math.sin(a); L = .5+.12*math.sin(i*2.7); b.tube([(x*.06, y*.07-.01, .945), (x*.115, y*.135, .86), (x*.135, y*.15-.01, .70), (x*(.15+.03*math.sin(i)), y*.15-.02, .90-L), (x*(.16+.05*math.sin(i*1.7)), y*.17, .80-L*1.15)], [.018, .026, .024, .018, .006], '#10181a', 'cloth', seg=5)
    for i in range(5): b.tube([(-.2+.1*i, .10, .50), (-.18+.1*i, .15, .34), (-.2+.11*i, .13, .12), (-.17+.1*i, .10, -.1)], [.012, .02, .016, .005], '#4c5a2a', 'cloth', seg=5)
    def arm(b, S, up):
        s = 1 if S.x > 0 else -1; E = S+Vector((s*.17, .03, .22 if up else -.12)); H = E+(Vector((-s*.05, .03, .30)) if up else Vector((s*.03, .20, -.10))); b.tube([S, S.lerp(E, .5)+Vector((s*.015, 0, 0)), E, E.lerp(H, .5), H], [.050, .042, .034, .030, .022], sk, seg=10); b.ball(1, H, (.036, .02, .045), sk, sub=2); f = (H-E).normalized()
        for k in range(5): o = Vector((s*(-.034+.017*k), 0, 0)); b.tube([H+o*.8, H+o*1.5+f*.075, H+o*2.0+f*.14+Vector((0, .03, 0))], [.011, .009, .004], sk, seg=5)
    arm(b, Vector((-.17, -.02, .46)), False); a = B('Arm'); arm(a, Vector((.17, -.02, .46)), True); o = b.done(); q = a.done(origin=(.17, -.02, .46)); smooth_angle([o, q], 60); bake([o, q], .25, None); export('lure', [o, q])
for n in sys.argv[sys.argv.index('--')+1:]: {'plot': plot, 'h1': h1, 'h2': h2, 'h3': h3, 'h4': h4, 'h5': h5, 'junk': junk, 'mats': mats, 'chests': chests, 'lure': lure}[n]()

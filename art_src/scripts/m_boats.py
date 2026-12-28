import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
W = '#e2b98a'
def hull_fn(L, Bm, D, rise, fine=2.2, tr=.72, flare=.18, vee=.25):
    """returns P(t 0=stern..1=bow, s -1..1 across girth) -> hull surface point (y forward)"""
    def P(t, s, inset=0.):
        bw = max(0., 1-max(0., (t-.35)/.65)**fine)*(tr+(1-tr)*min(1, t/.35)**.8) if t > .35 else tr+(1-tr)*(t/.35)**.8
        sheer = rise*(max(0, t-.3)/.7)**2+.06*(1-min(1, t/.3))**2; keel = -D*(1-.75*max(0, (t-.72)/.28)**2.2)
        a = abs(s); w = bw*Bm/2-inset*(1 if bw > .1 else bw*10); top = sheer; h = top-keel-inset
        x = w*(1-(1-a)**(2.1+vee))**.72*(1-flare+flare*a); z = keel+inset+h*(a**(1.55-vee))
        return Vector((math.copysign(max(x, 0), s), (t-.5)*L+(.10*L*(a-.5) if t > .97 else .10*L*(a-.5)*max(0, (t-.6)/.37)**2), z))
    return P
def hull(b, L, Bm, D, rise, strakes, colf, mat='wood', inner=None, th=.035, nt=30, **k):
    P = hull_fn(L, Bm, D, rise, **k); lap = .012 if mat == 'wood' else 0
    for sd in (-1, 1):
        for q in range(strakes):  # overlapping planks
            a0, a1 = q/strakes, (q+1)/strakes
            def f(u, v, sd=sd, a0=a0, a1=a1, o=0.):
                s = a0+(a1-a0)*v; p = P(u, sd*max(s, 1e-4)); n = Vector((sd, 0, -.5)).normalized(); return p+n*lap*(1-v)*1.0
            fl = (lambda u, v, f=f: f(1-u, v)) if sd < 0 else f
            kk = rnd.randrange(8); c = colf(q); g = b.grid(fl, nt, 3, c, mat, uvs=(L/1.7, 1/8*.8)); 
        inn = lambda u, v, sd=sd: P(u if sd < 0 else 1-u, sd*max(v, 1e-4), th)
        b.grid(inn, nt, strakes*2, inner or W, mat, uvs=(L/1.7, 1))
        b.tube([P(t, sd)+Vector((sd*.0, 0, .012)) for t in np.linspace(0, 1, 26)], .03, colf(-1), mat, seg=10)
    # transom
    tr = [P(0, s) for s in np.linspace(-1, 1, 21)]
    for y, fl in ((-.0, 1), (.05, 0)):
        bm = bmesh.new(); vs = [bm.verts.new(p+Vector((0, y, 0))) for p in tr]; f = bm.faces.new(vs if fl else vs[::-1]); b.put(bm, mat, colf(-2), uvf=lambda f, l: (l.vert.co.x/1.7, l.vert.co.z*.4+.1), smooth=False)
    b.tube([p+Vector((0, .025, 0)) for p in (tr[0], tr[-1])], .035, colf(-1), mat, seg=8)
    return P
def rope_coil(b, loc, r=.13, n=4):
    p = [Vector(loc)+Vector((math.cos(a)*r*(1-.05*a/6.28), math.sin(a)*r*(1-.05*a/6.28), a/6.28*.022)) for a in np.linspace(0, n*2*math.pi, n*18)]; b.tube(p, .013, '#d9c69a', seg=6)
def boat1():
    reset(); b = B('Boat'); cols = {-1: '#8a5a34', -2: '#b9824e', 0: '#3f86a0', 1: '#3f86a0', 2: '#f1e7d0', 3: '#f1e7d0', 4: '#d9603a'}
    P = hull(b, 3.5, 1.42, .34, .26, 5, lambda q: cols[q], inner='#c89662')
    for t in np.linspace(.1, .86, 8):  # ribs
        b.tube([P(t, s, .045) for s in np.linspace(-.97, .97, 19)], .016, '#a8703f', 'wood', seg=6)
    for t, w in ((.16, .30), (.5, .26), (.78, .2)):
        x = abs(P(t, .82).x)-.03; b.box((x*2, w, .035), (0, (t-.5)*3.5, -.06+.05*(t > .7)), color='#d6a26a', bevel=.01)
    for t in np.linspace(.12, .8, 11): b.box((.62 if t < .6 else .62-(t-.6)*1.6, .20, .02), (0, (t-.5)*3.5, -.262), color='#b98757', bevel=.006)
    for sd in (-1, 1):  # oars resting inside
        b.tube([(sd*.36, -1.3, .02), (sd*.34, .5, .03)], .019, '#dfb57d', 'wood', seg=8); b.ball(1, (sd*.34, .78, .03), (.075, .3, .012), '#d9603a', 'wood', sub=2); b.cyl(.03, .05, (sd*.70, -.1, .05), color='#5c6068', mat='metal', seg=10)
    rope_coil(b, (.0, 1.17, .045)); b.lathe([(0, 0), (.11, 0), (.13, .2), (.137, .2), (.137, .21), (.125, .21), (.105, .015), (0, .015)], (-.3, -.95, -.25), color='#5f8f9e', mat='metal', seg=18)
    finish('boat1', b, dist=.5, ang=50)
def boat2():
    reset(); b = B('Boat'); w = '#f4f3ee'; P = hull(b, 4.6, 1.75, .42, .34, 5, lambda q: {-1: '#e9e6dc', -2: w, 0: '#c8452f', 1: '#c8452f', 2: w, 3: w, 4: '#1f6f86'}[q], mat='vcol', inner='#dfe6e6', th=.06, vee=.12)
    for t in np.linspace(.08, .74, 15): b.box((1.02 if t < .6 else 1.02-(t-.6)*2.1, .2, .024), (0, (t-.5)*4.6, -.245), color='#c99a63', bevel=.006)
    b.box((1.36, .42, .12), (0, -1.75, -.05), color='#e9ece8', mat='vcol', bevel=.03, seg=3); b.box((1.2, .36, .05), (0, -1.75, .03), color='#1f6f86', mat='cloth', bevel=.02, seg=3)
    b.box((.62, .46, .62), (.0, .32, .06), color=w, mat='vcol', bevel=.06, seg=4); b.box((.56, .03, .3), (0, .47, .48), (-24, 0, 0), color='#9fd6df', mat='metal', bevel=.012); b.box((.5, .22, .03), (0, .2, .385), (18, 0, 0), color='#23303a', mat='vcol', bevel=.01)
    b.lathe([(.12, 0), (.135, .012), (.12, .024), (.108, .012), (.12, 0)], (0, .02, .36), (62, 0, 0), color='#23303a', seg=22)
    for a in (0, 120, 240): b.box((.012, .115, .012), Vector((0, .02, .36))+Matrix.Rotation(math.radians(62), 3, 'X')@Vector((math.cos(math.radians(a+90))*.06, math.sin(math.radians(a+90))*.06, .012)), (62, 0, 0), color='#8b949b', mat='metal', bevel=.003, xf=None)
    b.box((.52, .34, .3), (0, -.42, -.09), color=w, mat='vcol', bevel=.03, seg=3); b.box((.5, .32, .07), (0, -.42, .09), color='#1f6f86', mat='cloth', bevel=.03, seg=3)
    b.box((.30, .36, .4), (0, -2.42, .30), (6, 0, 0), color='#2b333c', mat='vcol', bevel=.08, seg=4); b.box((.31, .37, .04), (0, -2.42, .22), (6, 0, 0), color='#d9603a', mat='vcol', bevel=.015); b.box((.12, .16, .8), (0, -2.45, -.2), (6, 0, 0), color='#48525c', mat='metal', bevel=.03); b.ball(.09, (0, -2.40, -.6), (.7, 1.8, .7), '#48525c', 'metal')
    for sd in (-1, 1): b.tube([(sd*.62, 1.15, .24), (sd*.50, 1.35, .46), (sd*.26, 1.95, .56), (0, 2.12, .58)], .018, '#cfd6da', 'metal', seg=8)
    for sd in (-1, 1):
        for y in (-1.1, .7): b.ball(.09, (sd*.92, y, -.04), (.8, .8, 1.7), '#f1efe6', sub=2); b.tube([(sd*.92, y, .1), (sd*.87, y, .13)], .008, '#d9c69a', seg=5)
    rope_coil(b, (.0, 1.62, -.02)); finish('boat2', b, dist=.6, ang=45)
def boat3():
    reset(); b = B('Boat'); n = '#14323f'; P = hull(b, 6.6, 2.5, .62, .55, 6, lambda q: {-1: '#e6b23c', -2: n, 0: '#7d2f25', 1: '#7d2f25', 2: n, 3: n, 4: n, 5: '#e9e6dc'}[q], mat='vcol', inner='#8fa3a6', th=.07, vee=.10)
    for t in np.linspace(.05, .8, 20): b.box((1.75 if t < .6 else 1.75-(t-.6)*3., .25, .03), (0, (t-.5)*6.6, -.19), color='#b98a58', bevel=.007)
    b.box((1.35, 1.5, 1.28), (0, .75, .45), color='#ece8db', mat='vcol', bevel=.07, seg=4); b.box((1.62, 1.85, .09), (0, .72, 1.14), color='#d9603a', mat='vcol', bevel=.035, seg=3)
    for sd in (-1, 1):
        for y in (.45, 1.05): b.box((.03, .42, .4), (sd*.675, y, .72), color='#8fd0dc', mat='metal', bevel=.03); b.box((.02, .48, .46), (sd*.67, y, .72), color='#14323f', mat='vcol', bevel=.03)
    for x in (-.33, .33): b.box((.52, .03, .4), (x, 1.505, .74), color='#8fd0dc', mat='metal', bevel=.03); b.box((.58, .02, .46), (x, 1.5, .74), color='#14323f', mat='vcol', bevel=.03)
    b.box((.55, .03, 1.0), (0, -.005, .33), color='#a9713f', mat='wood', bevel=.02); b.ball(.03, (.19, -.03, .35), color='#d8b04a', mat='metal', sub=2)
    b.cyl(.045, 1.7, (0, .1, 1.15), color='#e6b23c', mat='metal', r2=.03); b.tube([(0, .1, 2.3), (0, -1.9, 1.75)], .03, '#e6b23c', 'metal'); b.tube([(0, .1, 2.8), (0, -1.9, 1.78)], .008, '#d9c69a', seg=5); b.tube([(0, .1, 2.8), (0, 3., .55)], .008, '#d9c69a', seg=5)
    b.lathe([(.05, 0), (.08, .03), (.08, .13), (.04, .17), (0, .17)], (0, 1.45, 1.18), color='#ffe9a8', mat='glow', seg=14); b.cyl(.06, .05, (0, .1, 2.84), color='#ff6a4a', mat='glow')
    b.cyl(.16, .5, (-.62, -1.55, .05), (0, 90, 0), color='#48525c', mat='metal'); b.cyl(.24, .05, (-.64, -1.55, .05), (0, 90, 0), color='#d9603a', mat='metal'); b.cyl(.24, .05, (-.14, -1.55, .05), (0, 90, 0), color='#d9603a', mat='metal')
    b.box((.8, .55, .4), (.45, -2.45, .03), color='#3f7f8f', mat='vcol', bevel=.04, seg=3); b.box((.84, .59, .06), (.45, -2.45, .25), color='#ece8db', mat='vcol', bevel=.02)
    for sd in (-1, 1):
        for t in np.linspace(.08, .95, 9): p = P(t, sd); b.cyl(.018, .42, p, color='#e6b23c', mat='metal', seg=8)
        b.tube([P(t, sd)+Vector((0, 0, .42)) for t in np.linspace(.08, .95, 20)], .02, '#e6b23c', 'metal')
        for y in (-1.6, .1, 1.6): b.lathe([(.10, 0), (.19, .05), (.10, .1), (.07, .05), (.10, 0)], (sd*1.27, y, -.12), (0, 90, 0), color='#23282c', seg=16)
    rope_coil(b, (-.4, 2.05, .02), .2, 5); finish('boat3', b, dist=.8, ang=45)
def rods():
    for i, (gr, bl, wr, me, ln) in enumerate((('#a9713f', '#c99a4e', '#7a3f2a', '#8a6a3a', 2.3), ('#2b333c', '#d9e6e4', '#1f8f86', '#c6ccd0', 2.5), ('#23282c', '#23282c', '#d93f3a', '#e2e6e8', 2.6), ('#3a2a5a', '#101a2c', '#f0c64a', '#f0c64a', 2.7),
     ('#cfc6ae', '#efe9d6', '#5f8f8a', '#8f9aa0', 2.75), ('#1d2430', '#2a3440', '#58e6ff', '#9fb4c0', 2.8), ('#3a1218', '#a8202c', '#ff8a5a', '#d9d2d0', 2.85), ('#5a3a10', '#e0a52a', '#7a1f24', '#ffe08a', 2.9), ('#10203a', '#1f5fd9', '#ffc845', '#ffc845', 2.95), ('#0c0b10', '#17151d', '#ffcf5a', '#e8b84a', 3.0))):
        reset(); b = B('Rod')
        b.lathe([(0, -.02), (.022, -.02), (.024, .0), (.017, .03), (.0155, .2), (.019, .25), (.0135, .28)], (0, 0, 0), (-90, 0, 0), color=gr, mat='wood' if i == 0 else 'cloth', seg=14)
        b.lathe([(.0135, .28), (.013, .36), (.0175, .40), (.0165, .52), (.010, .55)], (0, 0, 0), (-90, 0, 0), color=gr, mat='wood' if i == 0 else 'cloth', seg=14)
        b.lathe([(.0145, .285), (.016, .29), (.016, .355), (.0145, .36)], (0, 0, 0), (-90, 0, 0), color=me, mat='metal', seg=14)
        n = 26; ys = np.linspace(.54, ln, n); nodes = [(.0095*(1-.8*(y-.54)/(ln-.54))+.0014)*(1+(.18 if i == 0 and k % 5 == 0 else 0)) for k, y in enumerate(ys)]
        b.tube([(0, y, 0) for y in ys], nodes, bl, 'vcol', seg=9)
        for y in np.linspace(.62, ln, 7):
            r = .026*(1-.72*(y-.6)/(ln-.6)); rr = .0095*(1-.8*(y-.54)/(ln-.54)); b.tube([(math.cos(a)*r, y, -rr-r-.003+math.sin(a)*r) for a in np.linspace(0, 2*math.pi, 13)[:-1]], .0018+r*.05, me, 'metal', seg=5, closed=True); b.tube([(0, y-.02, 0), (0, y+.02, 0)], rr+.0022, wr, 'vcol', seg=9)
        # reel: spool, body, bail, crank
        b.tube([(0, .32, -.01), (0, .32, -.075)], .007, me, 'metal'); b.lathe([(0, -.05), (.03, -.05), (.034, -.04), (.034, -.012), (.02, .0), (0, .0)], (0, .30, -.092), (-90, 0, 0), color=wr, mat='vcol', seg=20)
        b.lathe([(.0, 0), (.036, 0), (.036, .006), (.025, .01), (.025, .042), (.036, .046), (.036, .052), (0, .056)], (0, .302, -.092), (-90, 0, 0), color=me, mat='metal', seg=22); b.lathe([(.026, .011), (.031, .013), (.031, .039), (.026, .041)], (0, .302, -.092), (-90, 0, 0), color='#e9f4f2', mat='vcol', seg=20)
        b.tube([(.036*math.cos(a), .33+.03*math.sin(a*1.0), -.092+.044*math.sin(a)) for a in np.linspace(0, math.pi, 12)], .0024, me, 'metal', seg=5)
        b.tube([(-.03, .275, -.092), (-.062, .275, -.092), (-.066, .31, -.092)], .0045, me, 'metal', seg=7); b.ball(.0125, (-.080, .312, -.092), (1.3, 1, 1), wr, sub=2)
        if i > 3:  # 1.4.0: collars, a counterweight and a small 魚環 around the grip, lit on the last ones
            gm = 'glow' if i in (5, 8, 9) else 'gold'
            for q in range(i-2): b.lathe([(.0145, .60+.05*q-.004), (.0175, .60+.05*q), (.0145, .60+.05*q+.004)], (0, 0, 0), (-90, 0, 0), color=wr, mat=gm, seg=12)
            b.lathe([(0, -.075), (.016, -.065), (.027, -.045), (.020, -.02), (0, -.018)], (0, 0, 0), (-90, 0, 0), color=me, mat='gold' if i > 6 else 'metal', seg=14); b.tube([(math.cos(a)*.034, .245, math.sin(a)*.034) for a in np.linspace(0, 2*math.pi, 25)[:-1]], .0045, wr, gm, seg=6, closed=True)
            if i > 7: [b.tube([(math.cos(a+u*5)*(.014*(1-u*.6)), .56+u*1.1, math.sin(a+u*5)*(.014*(1-u*.6))) for u in np.linspace(0, 1, 30)], .0016, wr, gm, seg=4) for a in (0, 2.09, 4.19)]
        finish(f'rod{i+1}', b, floor=None, dist=.1, ang=50)
# ---- boats 4-10 (設計稿/深淵作業設計稿 2.jpeg: 船新增 7 個等級) : same hull generator, taller and richer superstructures
def deck(b, P, L, z, c, n, t1=.9, mat='wood'):
    for t in np.linspace(.03, t1, n): w = abs(P(t, .80).x)*2-.10; b.box((w, L*(t1-.03)/(n-1)*.985, .035), (0, (t-.5)*L, z), color=c, bevel=.007, mat=mat)
def house(b, w, l, h, x, y, z, col, roof, nf=3, ns=2, wz=.58, wh=.40, over=.13, rake=0, glass='#7fc6d6', trim='#14323f'):
    b.box((w, l, h), (x, y, z+h/2), color=col, mat='vcol', bevel=.06, seg=3); b.box((w+over*2, l+over*2.4, .08), (x, y, z+h+.03), color=roof, mat='vcol', bevel=.034, seg=3)
    for i in range(nf):
        ww = (w-.16)/nf; xx = x-w/2+.08+ww*(i+.5); b.box((ww-.03, .022, h*wh+.05), (xx, y+l/2+.004, z+h*wz), color=trim, mat='vcol', bevel=.025); b.box((ww-.09, .03, h*wh), (xx, y+l/2+.008, z+h*wz), color=glass, mat='metal', bevel=.025)
    for sd in (-1, 1):
        for i in range(ns): ll = (l-.2)/ns; yy = y-l/2+.1+ll*(i+.5); b.box((.022, ll-.06, h*wh+.05), (x+sd*(w/2+.004), yy, z+h*wz), color=trim, mat='vcol', bevel=.025); b.box((.03, ll-.12, h*wh), (x+sd*(w/2+.008), yy, z+h*wz), color=glass, mat='metal', bevel=.025)
def door(b, x, y, z, c='#a9713f', h=1.02): b.box((.56, .03, h), (x, y, z+h/2+.02), color=c, mat='vcol', bevel=.02); b.box((.26, .035, .26), (x, y-.003, z+h*.74), color='#7fc6d6', mat='metal', bevel=.03); b.ball(.03, (x+.19, y-.03, z+h*.45), color='#d8b04a', mat='metal', sub=2)
def rail(b, P, c, h=.44, t0=.05, t1=.95, n=11, r=.018, mid=True):
    for sd in (-1, 1):
        for t in np.linspace(t0, t1, n): b.cyl(r*.9, h, P(t, sd), color=c, mat='metal', seg=7)
        b.tube([P(t, sd)+Vector((0, 0, h)) for t in np.linspace(t0, t1, 24)], r*1.1, c, 'metal', seg=7)
        if mid: b.tube([P(t, sd)+Vector((0, 0, h*.52)) for t in np.linspace(t0, t1, 24)], r*.6, c, 'metal', seg=6)
def fend(b, P, ts, r=.17):
    for sd in (-1, 1):
        for t in ts: q = P(t, sd*.86); b.lathe([(r*.55, 0), (r, .05), (r*.55, .1), (r*.4, .05), (r*.55, 0)], (q.x+sd*.0, q.y, q.z), (0, 90*sd, 0), color='#23282c', seg=16)
def lamp(b, p, r=.07, c='#fff0bf'): b.ball(r, p, color=c, mat='glow', sub=2); b.lathe([(r*1.05, 0), (r*1.2, r*.3), (r*.5, r*1.1), (0, r*1.15)], (p[0], p[1], p[2]+r*.25), color='#3a3f45', mat='metal', seg=12)
def radar(b, p, w=.7, c='#eef0ea'): b.cyl(.05, .16, p, color='#48525c', mat='metal'); b.box((w, .11, .08), (p[0], p[1], p[2]+.2), (0, 0, 18), color=c, mat='vcol', bevel=.03, seg=3)
def mast(b, x, y, z, h, c, yard=.9): b.cyl(.05, h, (x, y, z), color=c, mat='metal', r2=.025); b.tube([(x-yard/2, y, z+h*.72), (x+yard/2, y, z+h*.72)], .016, c, 'metal', seg=6); b.ball(.05, (x, y, z+h+.03), color='#ff6a4a', mat='glow', sub=2); b.tube([(x, y, z+h*.95), (x-.02, y-h*.8, z)], .006, '#cfc7ae', seg=5)
def aframe(b, y, w, h, z, c, tilt=.25, r=.065):
    for sd in (-1, 1): b.tube([(sd*w/2, y+.25, z), (sd*w/2*.92, y-tilt, z+h*.9), (sd*w/2*.7, y-tilt*1.15, z+h)], r, c, 'metal', seg=9); b.tube([(sd*w/2, y+.95, z), (sd*w/2*.95, y-tilt*.55, z+h*.62)], r*.55, '#cfd6da', 'metal', seg=7)
    b.tube([(-w/2*.7, y-tilt*1.15, z+h), (w/2*.7, y-tilt*1.15, z+h)], r*1.05, c, 'metal', seg=9); b.cyl(.09, .1, (-.05, y-tilt*1.15, z+h-.16), (0, 90, 0), color='#3a3f45', mat='metal'); b.tube([(0, y-tilt*1.15, z+h-.16), (0, y-tilt*1.15, z+h*.42)], .012, '#2b333c', 'metal', seg=6); b.lathe([(.0, 0), (.05, .02), (.06, .08), (.0, .16)], (0, y-tilt*1.15, z+h*.42-.12), color='#e6b23c', mat='metal', seg=10)
def drum(b, y, z, w=1.2, r=.3, c='#2f8f78', rim='#d9603a'):
    b.cyl(r, w, (-w/2, y, z), (0, 90, 0), color=c, mat='cloth', seg=20)
    for x in (-w/2-.05, w/2): b.cyl(r*1.45, .05, (x, y, z), (0, 90, 0), color=rim, mat='metal', seg=22); b.box((.08, .5, z+.2), (x+.02+(.05 if x > 0 else -.05), y, z/2-.1), color='#48525c', mat='metal', bevel=.02)
def crane(b, x, y, z, h, a, reach, c): b.cyl(.13, h, (x, y, z), color=c, mat='metal', r2=.10, seg=14); d = Vector((math.cos(a), math.sin(a), .32)); q = Vector((x, y, z+h)); b.tube([q, q+d*reach*.55, q+d*reach], [.09, .07, .045], c, 'metal', seg=9); e = q+d*reach; b.tube([e, e-Vector((0, 0, h*.7))], .010, '#2b333c', 'metal', seg=5); b.ball(.06, e-Vector((0, 0, h*.7)), color='#e6b23c', mat='metal', sub=2); b.tube([q+Vector((0, 0, .05)), q+d*reach*.5+Vector((0, 0, -.10))], .035, '#cfd6da', 'metal', seg=7)
def crates(b, pts, z, cs=('#3f7f8f', '#d9603a', '#e6b23c', '#ece8db')):
    for i, (x, y, r) in enumerate(pts): b.box((.62, .48, .34), (x, y, z+.17), (0, 0, r), color=cs[i % len(cs)], mat='vcol', bevel=.035, seg=3); b.box((.66, .52, .05), (x, y, z+.36), (0, 0, r), color='#f1ece0', mat='vcol', bevel=.018)
def strip(b, P, c, s=.80, t0=.04, t1=.93, r=.018):
    for sd in (-1, 1): b.tube([P(t, sd*s)+Vector((sd*.022, 0, 0)) for t in np.linspace(t0, t1, 30)], r, c, 'glow', seg=6)
def boat4():
    reset(); b = B('Boat'); w = '#f6f5f0'; L = 7.6; P = hull(b, L, 2.6, .62, .80, 6, lambda q: {-1: '#d8dde0', -2: w, 0: '#1c5f78', 1: '#1c5f78', 2: w, 3: w, 4: '#2f9ab0', 5: w}[q], mat='vcol', inner='#dfe6e6', th=.06, vee=.10)
    deck(b, P, L, -.16, '#c99a63', 24, .84); house(b, 1.55, 2.0, 1.18, 0, .72, -.14, w, '#2f9ab0', 3, 2, .62, .38); door(b, 0, -.30, -.14, '#2f7f96')
    b.box((1.3, .06, .42), (0, 1.55, 1.36), (-32, 0, 0), color='#7fc6d6', mat='metal', bevel=.02); b.box((.9, .40, .46), (0, 1.22, 1.32), color=w, mat='vcol', bevel=.06, seg=3); b.box((.7, .4, .3), (0, .30, 1.24), color='#2f9ab0', mat='cloth', bevel=.06, seg=3)
    for sx in (-.72, .72):
        for sy in (.05, 1.35): b.cyl(.022, 1.35, (sx, sy, 1.10), color='#cfd6da', mat='metal', seg=8)
    b.box((1.75, 1.75, .07), (0, .70, 2.47), color='#2f9ab0', mat='cloth', bevel=.034, seg=3); radar(b, (0, .7, 2.50), .6)
    for sd in (-1, 1): b.tube([(sd*.80, .2, 1.1), (sd*1.5, -.5, 2.9), (sd*2.1, -1.1, 4.2)], [.028, .02, .010], '#e9ecec', 'metal', seg=7); b.tube([(sd*2.1, -1.1, 4.2), (sd*1.0, -3.3, .3)], .005, '#cfc7ae', seg=4)
    for x in (-.55, 0, .55): b.cyl(.035, .26, (x, -3.35, .02), (18, 0, 0), color='#48525c', mat='metal', seg=9)
    b.box((.62, .6, .46), (0, -2.0, .06), color=w, mat='vcol', bevel=.05, seg=3); b.box((.5, .14, .5), (0, -2.2, .44), (8, 0, 0), color='#2f9ab0', mat='cloth', bevel=.05, seg=3); rail(b, P, '#cfd6da', .40, .46, .97, 7); crates(b, [(.85, -2.9, 0)], -.14); rope_coil(b, (-.8, -2.8, -.13), .17, 4); finish('boat4', b, dist=.8, ang=45)
def boat5():
    reset(); b = B('Boat'); o = '#e8793a'; w = '#f2f4f1'; L = 8.6
    for sx in (-1, 1): # two slim hulls
        n0 = len(b.bm.verts); P = hull(b, L, 1.05, .60, .40, 5, lambda q: {-1: '#2b333c', -2: '#2b333c', 0: '#2b333c', 1: o, 2: o, 3: w, 4: w}[q], mat='vcol', inner='#8fa3a6', th=.05, vee=.05)
        b.bm.verts.ensure_lookup_table()
        for v in b.bm.verts[n0:]: v.co.x += sx*1.38
        b.box((.86, L*.80, .05), (sx*1.38, -.40, .02), color='#59666e', mat='vcol', bevel=.01)
    for t in np.linspace(-3.5, 2.6, 24): b.box((2.35, .245, .06), (0, t, .06), color='#b98a58', bevel=.008)
    for y in (-3.3, -1., 1.2, 2.6): b.tube([(-1.5, y, -.02), (1.5, y, -.02)], .07, '#48525c', 'metal', seg=8)
    b.grid(lambda u, v: Vector(((u-.5)*2.2, 2.75+v*1.15, .06-.05*math.sin(v*math.pi)*math.sin(u*math.pi))), 14, 8, '#cfd6da', 'cloth'); b.grid(lambda u, v: Vector(((.5-u)*2.2, 2.75+v*1.15, .05-.05*math.sin(v*math.pi)*math.sin(u*math.pi))), 14, 8, '#8f9aa0', 'cloth')
    house(b, 2.3, 2.5, 1.22, 0, .75, .08, w, w, 4, 3, .60, .44, .16, glass='#22495a'); door(b, .55, -.52, .08, o); b.box((2.34, 2.54, .10), (0, .75, .24), color=o, mat='vcol', bevel=.03)
    for i in range(3): b.box((.72, 2.3, .03), (-.80+.80*i, .72, 1.42), (0, 0, 0), color='#17324f', mat='metal', bevel=.01); [b.box((.70, .012, .036), (-.80+.80*i, .72-1.0+.4*k, 1.422), color='#8fa9bd', mat='metal', bevel=.004) for k in range(6)]
    mast(b, 0, -.45, 1.36, 1.5, '#cfd6da', 1.0); radar(b, (.75, -.25, 1.42), .5)
    aframe(b, -3.35, 1.9, 1.7, .08, o, .22); drum(b, -2.35, .42, .8, .2, '#e6b23c', o)
    for sd in (-1, 1): lamp(b, (sd*1.05, 2.0, 1.52)); b.tube([(sd*1.80, y, .50) for y in (-3.4, -1, 1.5, 3.2)], .020, '#cfd6da', 'metal', seg=7); [b.cyl(.016, .46, (sd*1.80, y, .05), color='#cfd6da', mat='metal', seg=7) for y in np.linspace(-3.4, 3.2, 8)]
    crates(b, [(-.80, -1.2, 6)], .09); finish('boat5', b, dist=.8, ang=45)
def boat6():
    reset(); b = B('Boat'); g = '#2c6b55'; L = 9.4; P = hull(b, L, 3.2, .85, 1.0, 7, lambda q: {-1: '#ece8db', -2: g, 0: '#8a3226', 1: '#8a3226', 2: '#8a3226', 3: g, 4: g, 5: g, 6: '#ece8db'}[q], mat='vcol', inner='#a9b7b2', th=.08, vee=.10)
    deck(b, P, L, -.22, '#a97c4e', 28, .86); house(b, 1.9, 1.9, 1.34, 0, 1.75, -.20, '#ece8db', g, 4, 2); house(b, 1.5, 1.35, 1.0, 0, 1.80, 1.20, '#ece8db', '#d9603a', 4, 2, .58, .46, .12); door(b, .4, .78, -.2, g)
    mast(b, 0, 1.4, 2.25, 1.6, '#e6b23c', 1.2); aframe(b, -4.0, 2.4, 2.5, -.2, '#e6b23c', .35, .08); drum(b, -2.95, .32, 1.5, .34)
    for sd in (-1, 1): # booms with hanging nets
        b.tube([(sd*.55, 1.0, .2), (sd*1.9, -.2, 2.9)], [.05, .035], '#e6b23c', 'metal', seg=8); b.tube([(sd*1.9, -.2, 2.9), (0, 1.4, 3.6)], .010, '#cfc7ae', seg=5); b.grid((lambda u, v, sd=sd: Vector((sd*(1.0+.9*u)+.03*math.sin(v*9), .6-.8*u+.10*math.sin(u*7+v*4), 1.1+1.75*u-v*(1.0+.5*math.sin(u*3.14))))) if sd > 0 else (lambda u, v, sd=sd: Vector((sd*(1.9-.9*u)+.03*math.sin(v*9), -.2+.8*u, 2.85-1.75*u-v*(1.0+.5*math.sin(u*3.14))))), 14, 10, '#2f8f78', 'cloth')
    b.cyl(.13, 1.1, (-.72, .55, 1.15), color='#2b333c', mat='metal', r2=.11); b.cyl(.15, .10, (-.72, .55, 1.95), color='#d9603a', mat='metal')
    crates(b, [(-1.0, -.4, 4), (-1.0, -1.0, -6), (1.05, -1.1, 3)], -.2); rail(b, P, '#e6b23c', .36, .60, .97, 6); fend(b, P, (.15, .32, .5, .68)); lamp(b, (.6, 2.75, 1.3)); lamp(b, (-.6, 2.75, 1.3)); rope_coil(b, (0, 3.35, .04), .22, 5); finish('boat6', b, dist=.9, ang=45)
def boat7():
    reset(); b = B('Boat'); n = '#1d3f6e'; L = 10.8; P = hull(b, L, 3.4, .92, 1.25, 7, lambda q: {-1: '#f2f0e8', -2: n, 0: '#7d2f25', 1: '#7d2f25', 2: n, 3: n, 4: n, 5: n, 6: '#f2f0e8'}[q], mat='vcol', inner='#93a5ad', th=.08, vee=.10)
    deck(b, P, L, -.24, '#9f7a50', 32, .86); w = '#f2f0e8'; house(b, 2.1, 2.6, 1.34, 0, .55, -.22, w, n, 4, 3); house(b, 1.8, 1.7, 1.06, 0, .80, 1.18, w, '#d9603a', 5, 2, .58, .48, .14); door(b, -.5, -.77, -.22, '#d9603a')
    mast(b, 0, .3, 2.3, 1.9, '#f2f0e8', 1.4); radar(b, (.0, 1.1, 2.32), .8); b.ball(.20, (-.6, .3, 2.48), color='#f6f6f2', sub=3)
    for sd in (-1, 1): # rows of fishing lamps over the foredeck and stern
        b.tube([(sd*1.15, -4.8, 1.75), (sd*1.15, -.6, 1.75)], .022, '#cfd6da', 'metal', seg=6); b.tube([(sd*.95, 1.95, 1.9), (sd*.55, 4.4, 2.1)], .022, '#cfd6da', 'metal', seg=6)
        for y in np.linspace(-4.6, -.9, 7): b.ball(.075, (sd*1.15, y, 1.64), (1, 1, 1.3), '#fff3c9', 'glow', sub=2)
        for k in np.linspace(.1, .95, 5): b.ball(.075, (sd*(.95-.4*k), 1.95+2.45*k, 1.79+.2*k), (1, 1, 1.3), '#fff3c9', 'glow', sub=2)
        for y in (-4.8, -2.7): b.cyl(.028, 1.98, (sd*1.15, y, -.22), color='#cfd6da', mat='metal', seg=7)
    b.cyl(.05, 1.9, (0, 4.35, .3), color='#cfd6da', mat='metal'); crates(b, [(-1.0, -1.6, 3), (-1.0, -2.2, -4), (-1.0, -2.8, 2)], -.22); drum(b, -4.3, .22, 1.2, .24, '#d9c69a', '#1d3f6e')
    b.cyl(.14, 1.0, (.75, -.35, 1.15), color='#2b333c', mat='metal', r2=.12); rail(b, P, '#f2f0e8', .40, .55, .97, 8); fend(b, P, (.12, .28, .45, .62)); finish('boat7', b, dist=1., ang=45)
def boat8():
    reset(); b = B('Boat'); bl = '#1f6f9a'; w = '#f7f7f3'; L = 12.0; P = hull(b, L, 3.7, 1.0, 1.4, 7, lambda q: {-1: w, -2: bl, 0: '#8a3226', 1: '#8a3226', 2: bl, 3: bl, 4: bl, 5: w, 6: w}[q], mat='vcol', inner='#a7b6bb', th=.08, vee=.08)
    deck(b, P, L, -.24, '#5e7a74', 34, .86, 'vcol'); house(b, 2.4, 3.2, 1.34, 0, 1.2, -.22, w, w, 5, 4); house(b, 2.1, 2.3, 1.16, 0, 1.5, 1.18, w, w, 5, 3); house(b, 1.7, 1.3, .92, 0, 1.75, 2.42, w, bl, 5, 2, .58, .5); door(b, .6, -.42, -.22, bl)
    b.box((2.44, 3.24, .10), (0, 1.2, .98), color=bl, mat='vcol', bevel=.02); mast(b, 0, 1.4, 3.4, 1.5, w, 1.5); radar(b, (.0, 2.0, 3.42), .8); b.ball(.32, (-.65, .75, 2.72), color='#ffffff', sub=3); b.ball(.22, (.7, .7, 2.62), color='#ffffff', sub=3)
    aframe(b, -5.2, 2.7, 2.7, -.2, '#e8793a', .35, .09); crane(b, 1.2, -1.1, -.2, 1.7, math.radians(-115), 2.3, '#e8793a')
    # small remote vehicle on its cradle
    b.box((.75, 1.0, .30), (0, -4.15, .32), color='#e6b23c', mat='vcol', bevel=.07, seg=3); b.box((.66, .9, .28), (0, -4.15, .06), color='#2b333c', mat='metal', bevel=.03); lamp(b, (-.2, -3.62, .15), .05); lamp(b, (.2, -3.62, .15), .05)
    for sd in (-1, 1): b.box((.22, 1.2, .34), (sd*1.42, .6, 1.25), color='#e8793a', mat='vcol', bevel=.1, seg=3)
    rail(b, P, w, .42, .50, .97, 9); fend(b, P, (.12, .3, .48, .66)); lamp(b, (-.9, 2.72, 1.32)); lamp(b, (.9, 2.72, 1.32)); finish('boat8', b, dist=1.1, ang=45)
def boat9():
    reset(); b = B('Boat'); r = '#c2362b'; c = '#f3ecd9'; L = 13.4; P = hull(b, L, 4.2, 1.15, 1.35, 7, lambda q: {-1: '#2b333c', -2: r, 0: '#2b333c', 1: '#2b333c', 2: r, 3: r, 4: r, 5: r, 6: r}[q], mat='vcol', inner='#a09a90', th=.10, vee=.0, fine=3.0)
    deck(b, P, L, -.28, '#6b5a48', 36, .88); house(b, 2.9, 3.6, 1.36, 0, 1.0, -.26, c, c, 6, 5); house(b, 2.6, 2.8, 1.18, 0, 1.2, 1.18, c, c, 6, 4); house(b, 2.9, 1.5, 1.02, 0, 1.7, 2.44, c, r, 7, 2, .58, .5); door(b, -.7, -.82, -.26, r)
    for sd in (-1, 1): b.box((.75, .8, .06), (sd*1.75, 1.75, 2.44), color=c, mat='vcol', bevel=.02); b.tube([(sd*2.1, 1.37, 2.9), (sd*2.1, 2.13, 2.9)], .025, '#2b333c', 'metal', seg=6); b.box((.34, 1.9, .5), (sd*1.62, .4, 1.55), color='#e8793a', mat='vcol', bevel=.16, seg=4)
    b.cyl(.34, 1.3, (0, -.1, 2.38), color=r, mat='vcol', r2=.30, seg=22); b.cyl(.35, .22, (0, -.1, 3.25), color='#2b333c', mat='metal', r2=.34, seg=22); mast(b, 0, 1.9, 3.5, 1.7, c, 1.7); radar(b, (0, 1.4, 3.54), 1.0)
    crane(b, -1.3, -1.6, -.26, 2.0, math.radians(-75), 2.7, '#e6b23c'); aframe(b, -5.9, 3.0, 2.6, -.24, '#e6b23c', .3, .1); drum(b, -4.9, .30, 1.6, .32, '#59666e', r)
    for i in range(4): t = .86-.05*i; b.tube([P(t, -.98)+Vector((0, 0, .02)), P(t, .98)+Vector((0, 0, .02))], .035, '#8a5a34', 'wood', seg=6)
    rail(b, P, c, .44, .48, .97, 9); fend(b, P, (.1, .25, .4, .55), .22); crates(b, [(1.35, -2.0, 4), (1.35, -2.6, -3)], -.26); [lamp(b, (x, 3.05, 1.3)) for x in (-1.1, 0, 1.1)]; finish('boat9', b, dist=1.2, ang=45)
def boat10():
    reset(); b = B('Boat'); k = '#171a2b'; k2 = '#262a45'; g = '#d9a93a'; gl = '#8a6bff'; cy = '#58e6ff'; L = 15.0; P = hull(b, L, 4.7, 1.25, 1.7, 7, lambda q: {-1: g, -2: k, 0: '#0e1020', 1: k, 2: k, 3: k, 4: k2, 5: k2, 6: k2}[q], mat='vcol', inner='#3a3f5c', th=.10, vee=.05, fine=2.6)
    deck(b, P, L, -.30, '#4a4656', 38, .88, 'vcol'); G = '#58c9e6'; house(b, 3.1, 4.2, 1.36, 0, 1.2, -.28, k2, k, 6, 5, glass=G, trim=g); house(b, 2.7, 3.2, 1.16, 0, 1.55, 1.18, k2, k, 6, 4, glass=G, trim=g); house(b, 3.0, 1.7, 1.02, 0, 2.05, 2.42, k2, g, 7, 2, .58, .5, glass=G, trim=g); door(b, .8, -.92, -.28, g)
    b.lathe([(.62, 0), (.60, .3), (.42, .95), (.30, 1.7), (.16, 1.75), (0, 1.78)], (0, .35, 2.40), color=k, mat='metal', seg=8); [b.lathe([(.60-.07*i, 0), (.63-.07*i, .04), (.60-.07*i, .08)], (0, .35, 2.62+.42*i), color=(cy, gl, cy)[i], mat='glow', seg=8) for i in range(3)]; b.ball(.16, (0, .35, 4.28), color=gl, mat='glow', sub=3)
    strip(b, P, cy, .80); strip(b, P, gl, .62, .06, .88, .014); radar(b, (.9, 2.3, 3.5), .8, g); radar(b, (-.9, 2.3, 3.5), .6, g)
    # gantry holding a submersible over the stern
    for y in (-3.2, -5.6):
        for sd in (-1, 1): b.tube([(sd*1.65, y, -.28), (sd*1.55, y, 2.35)], .10, g, 'metal', seg=10)
        b.tube([(-1.55, y, 2.35), (1.55, y, 2.35)], .10, g, 'metal', seg=10)
    for sd in (-1, 1): b.tube([(sd*1.55, -6.3, 2.35), (sd*1.55, -2.7, 2.35)], .085, k2, 'metal', seg=10); b.tube([(sd*1.55, -6.2, 2.24), (sd*1.55, -2.8, 2.24)], .022, cy, 'glow', seg=6)
    b.ball(1, (0, -4.6, 1.15), (.52, .95, .52), '#e6b23c', 'vcol', sub=4); b.ball(.44, (0, -3.92, 1.15), (1, 1, 1), '#6fd0e6', 'metal', sub=3); b.box((.22, .4, .3), (0, -4.7, 1.72), color=k, mat='vcol', bevel=.07, seg=3); [b.tube([(x, -4.6, 1.6), (x, -4.6, 2.3)], .014, '#cfd6da', 'metal', seg=5) for x in (-.25, .25)]
    for sd in (-1, 1): b.lathe([(0, 0), (.30, 0), (.32, .1), (.24, .24), (0, .30)], (sd*1.0, 4.6, .55), color=k, mat='metal', seg=16); b.tube([(sd*1.0, 4.7, .78), (sd*1.0, 5.6, 1.0)], .055, g, 'metal', seg=8)
    rail(b, P, g, .44, .46, .97, 10); [lamp(b, (x, 3.45, 1.3), .08, '#bfeaff') for x in (-1.2, -.4, .4, 1.2)]; finish('boat10', b, dist=1.3, ang=45)
if __name__ == '__main__': globals()[sys.argv[-1]]()

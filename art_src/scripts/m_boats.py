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
    for i, (gr, bl, wr, me, ln) in enumerate((('#a9713f', '#c99a4e', '#7a3f2a', '#8a6a3a', 2.3), ('#2b333c', '#d9e6e4', '#1f8f86', '#c6ccd0', 2.5), ('#23282c', '#23282c', '#d93f3a', '#e2e6e8', 2.6), ('#3a2a5a', '#101a2c', '#f0c64a', '#f0c64a', 2.7))):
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
        finish(f'rod{i+1}', b, floor=None, dist=.1, ang=50)
{'boat1': boat1, 'boat2': boat2, 'boat3': boat3, 'rods': rods}[sys.argv[-1]]()

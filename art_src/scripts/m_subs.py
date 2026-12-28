"""Ten submarines, harpoons and sea-bed scenery for the diving update (設計稿/深淵作業設計稿 2.jpeg). y = forward."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
Y = (-90, 0, 0)  # lathe axis z -> +y
def ring(b, R, r, loc, rot, c, mat='metal', seg=30, ts=9):
    pr = [(R+r*math.cos(a), r*math.sin(a)) for a in np.linspace(0, 2*math.pi, ts)]; b.lathe(pr, loc, rot, color=c, mat=mat, seg=seg)
def thr(b, loc, R, c, c2='#2b333c', rot=Y):
    ring(b, R, R*.16, loc, rot, c); x = M(loc, rot); b.ball(1, (0, 0, 0), (R*.24, R*.24, R*.42), c2, 'metal', sub=2, xf=x)
    for k in range(4): b.box((R*.80, R*.30, R*.05), (math.cos(k*math.pi/2)*R*.5, math.sin(k*math.pi/2)*R*.5, 0), (28, 0, k*90), color=c2, mat='metal', bevel=.004, xf=x)
def tank(b, x, y, z, r, l, c, band=None):
    pr = [(0, 0)]+[(r*math.sin(a), r*(1-math.cos(a))) for a in np.linspace(.3, math.pi/2, 5)]+[(r, l-r)]+[(r*math.cos(a), l-r+r*math.sin(a)) for a in np.linspace(.3, 1.3, 4)]+[(0, l)]; b.lathe(pr, (x, y-l/2, z), Y, color=c, mat='vcol', seg=18)
    if band:
        for q in (.25, .75): ring(b, r*1.01, r*.07, (x, y-l/2+l*q, z), Y, band, seg=18, ts=7)
def light(b, x, y, z, r=.10, c='#fff6d8', yaw=0): b.lathe([(0, 0), (r*.7, 0), (r, r*.6), (r, r*1.3), (r*.86, r*1.3), (r*.84, r*1.05), (0, r*1.05)], (x, y, z), (-90, 0, yaw), color='#3a4148', mat='metal', seg=16); b.lathe([(r*.82, 0), (r*.6, r*.16), (0, r*.24)], (x, y+r*1.06, z), (-90, 0, yaw), color=c, mat='glow', seg=16)
def gun(b, x, y, z, s, c, c2): # mechanical harpoon: arm, drum, barrel, barbed bolt
    b.tube([(x*.55, y-.35*s, z+.10*s), (x, y-.30*s, z)], .06*s, '#59666e', 'metal', seg=9); b.cyl(.09*s, .16*s, (x-.08*s, y-.30*s, z), (0, 90, 0), color=c2, mat='metal', seg=16); b.box((.15*s, .62*s, .17*s), (x, y, z), color=c, mat='vcol', bevel=.03*s, seg=3)
    b.cyl(.048*s, .55*s, (x, y+.28*s, z+.01*s), Y, color='#cfd6da', mat='metal', seg=12); ring(b, .055*s, .014*s, (x, y+.80*s, z+.01*s), Y, c2, seg=14, ts=7); b.cyl(.016*s, .42*s, (x, y+.75*s, z+.01*s), Y, color='#e9eef0', mat='metal', seg=8)
    b.lathe([(0, 0), (.044*s, .02*s), (.0, .17*s)], (x, y+1.15*s, z+.01*s), Y, color='#ff7a3a', mat='metal', seg=4); b.cyl(.075*s, .10*s, (x, y-.30*s, z+.13*s), color='#2b333c', mat='metal', seg=14)
def sub(i, L, R, col, col2, trim, dome=.96, tail=.24, tanks=None, thrs=(), fins=None, tower=None, skids=True, rings=0, band=None, glowc=None, twin=0, lamps=2, gs=.8, port=0, nose=None):
    reset(); b = B('Sub'); yd = L*.20; Rd = R*dome
    def cf(c):
        t = (c.z)/L
        if band and any(abs(t-q) < .035 for q in band): return hexc(col2)
        return hexc(col)
    for ox in ((-twin, twin) if twin else (0,)):
        pr = [(0, 0), (R*tail*.6, .01*L), (R*(tail+.1), .05*L), (R*.62, .16*L), (R*.86, .27*L), (R*.97, .38*L), (R, .48*L), (R, .58*L), (R*.99, .66*L), (Rd*1.02, .70*L)]; pq = []
        for a, c in zip(pr, pr[1:]): pq += [(a[0]+(c[0]-a[0])*k/3, a[1]+(c[1]-a[1])*k/3) for k in range(3)]
        b.lathe(pq+[pr[-1]], (ox, -L/2, 0), Y, color=col, mat='vcol', seg=36, cf=cf); y0 = -L/2+.70*L
        ring(b, Rd*1.0, Rd*.075, (ox, y0, 0), Y, trim, seg=36); [b.cyl(Rd*.026, Rd*.05, (ox+math.cos(a)*Rd*1.0, y0+Rd*.05, math.sin(a)*Rd*1.0), Y, color='#48525c', mat='metal', seg=6) for a in np.linspace(0, 2*math.pi, 17)[:-1]]
        # cockpit: dark bulkhead, seat, console
        b.lathe([(Rd*.98, .02), (Rd*.95, 0), (Rd*.62, .0), (Rd*.60, .03), (0, .03)], (ox, y0-.02, 0), Y, color='#22363f', mat='vcol', seg=30)
        if not nose:
            b.box((Rd*.62, .12, Rd*.80), (ox, y0+.10, -Rd*.10), (8, 0, 0), color=col2, mat='cloth', bevel=.05, seg=3); b.box((Rd*.62, Rd*.46, .10), (ox, y0+Rd*.28, -Rd*.52), color=col2, mat='cloth', bevel=.04, seg=3); b.box((Rd*.9, .10, .20), (ox, y0+Rd*.60, -Rd*.52), (-25, 0, 0), color='#24343e', mat='vcol', bevel=.03, seg=2)
            for k in range(3): b.ball(.026, (ox-.16+.16*k, y0+Rd*.60, -Rd*.52+.12), color=('#58e6a0', '#ffb84a', '#ff6a4a')[k], mat='glow', sub=2)
            a = np.linspace(0, math.pi*.5, 12); b.lathe([(Rd*math.cos(q), Rd*math.sin(q)) for q in a[:-1]]+[(0, Rd)], (ox, y0, 0), Y, color='#cfeffa', mat='glass', seg=34)
            for q in (0, 90): pts = [Vector((ox, y0, 0))+Matrix.Rotation(math.radians(q), 3, 'Y')@Vector((math.cos(k)*Rd*1.012, math.sin(k)*Rd*1.012, 0)) for k in np.linspace(.04, math.pi-.04, 26)]; (dome >= 1 or q == 0) and b.tube(pts, Rd*.024, trim, 'metal', seg=6)
        else: # solid nose with round windows
            a = np.linspace(0, math.pi*.5, 14); b.lathe([(Rd*math.cos(q)**.8, Rd*nose*math.sin(q)) for q in a[:-1]]+[(0, Rd*nose)], (ox, y0, 0), Y, color=col, mat='vcol', seg=34)
            for an, el, rr in ((0, 0, .46), (-52, 0, .27), (52, 0, .27)): d = Vector((math.sin(math.radians(an)), math.cos(math.radians(an)), 0)); q = Vector((ox, y0, 0))+Vector((d.x*Rd*.93, d.y*Rd*nose*.93, 0)); ring(b, Rd*rr, Rd*.06, q, (-90, 0, -an), trim, seg=24); b.lathe([(Rd*rr*.96, 0), (Rd*rr*.6, Rd*.10), (0, Rd*.15)], q, (-90, 0, -an), color='#ffe9a8', mat='glow', seg=20)
        for k in range(rings): ring(b, R*1.02, R*.045, (ox, -L*.10+k*L*.10-.05*L, 0), Y, trim, seg=34, ts=7)
        thr(b, (ox, -L/2-.10, 0), R*.46, trim)
        for a in (45, 135, 225, 315): b.box((R*.46, L*.12, .05), (ox+math.cos(math.radians(a))*R*.50, -L/2+L*.045, math.sin(math.radians(a))*R*.50), (0, -a, 0), color=col2, mat='vcol', bevel=.02)
        if port:
            for sd in (-1, 1):
                for k in range(port): y = -L*.12+k*L*.13; ring(b, .13, .035, (ox+sd*R*.985, y, R*.12), (0, 90*sd, 0), trim, seg=20, ts=7); b.lathe([(.125, 0), (0, .035)], (ox+sd*R*.985, y, R*.12), (0, 90*sd, 0), color='#ffe2a0', mat='glow', seg=18)
    if twin:
        for y in (-L*.18, L*.06): b.tube([(-twin, y, .15), (twin, y, .15)], .11, trim, 'metal', seg=10)
        b.box((twin*1.3, L*.42, .16), (0, -L*.08, R*.42), color=col2, mat='vcol', bevel=.05, seg=3)
    W = R+(twin or 0)
    if tanks: r, l, c = tanks; [tank(b, sd*(W+r*.72), -L*.06, -R*.34, r, l, c, trim) for sd in (-1, 1)]; [b.tube([(sd*W*.9, y, -R*.2), (sd*(W+r*.5), y, -R*.3)], .035, '#59666e', 'metal', seg=7) for sd in (-1, 1) for y in (-L*.18, L*.06)]
    for (x, y, z, r, up) in thrs: thr(b, (x, y, z), r, trim, rot=(0, 0, 0) if up else Y); b.tube([(x*.62, y, z), (x*.9, y, z)], .05, '#59666e', 'metal', seg=8); thr(b, (-x, y, z), r, trim, rot=(0, 0, 0) if up else Y); b.tube([(-x*.62, y, z), (-x*.9, y, z)], .05, '#59666e', 'metal', seg=8)
    if tower:
        tw, tl, th = tower; b.box((tw, tl, th), (0, -L*.06, R+th*.36), color=col2, mat='vcol', bevel=min(tw, tl)*.3, seg=4); ring(b, tw*.34, .04, (0, -L*.06, R+th*.86), (0, 0, 0), trim, seg=22, ts=7); b.lathe([(0, .10), (tw*.2, .07), (tw*.32, 0)][::-1], (0, -L*.06, R+th*.86), color=trim, mat='metal', seg=20); b.cyl(.018, .55, (tw*.2, -L*.06-tl*.3, R+th*.7), color='#cfd6da', mat='metal', seg=7); b.ball(.035, (tw*.2, -L*.06-tl*.3, R+th*.7+.57), color='#ff6a4a', mat='glow', sub=2)
    if fins:
        for (kind, x0, y, z, w, l, a) in fins:
            for sd in ((-1, 1) if kind == 'side' else (1,)):
                P = [(0, 0), (l, 0), (l*.55, w), (l*.12, w*.92)]; bm = bmesh.new(); vs = []
                for t in (-.035, .035): vs.append([bm.verts.new(((q[1]*sd, y+l*.5-q[0], t) if kind == 'side' else (t, y+l*.5-q[0], q[1]))) for q in P])
                bm.faces.new(vs[0][::-1]); bm.faces.new(vs[1]); [bm.faces.new([vs[0][k], vs[0][(k+1) % 4], vs[1][(k+1) % 4], vs[1][k]]) for k in range(4)]; bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bmesh.ops.bevel(bm, geom=bm.edges[:], offset=.02, segments=2, affect='EDGES'); b.put(bm, 'vcol', col2, M((x0*sd, 0, z), (0, a*sd, 0)), lambda f, l: (0, 0))
    if skids:
        for sd in (-1, 1): z = -R-.28; b.tube([(sd*R*.72, L*.26, z+.10), (sd*R*.72, L*.20, z), (sd*R*.72, -L*.30, z), (sd*R*.72, -L*.34, z+.08)], .05, trim, 'metal', seg=9); [b.tube([(sd*R*.72, y, z), (sd*R*.50, y, -R*.80)], .035, '#59666e', 'metal', seg=7) for y in (L*.12, -L*.22)]
    ly = -L/2+.70*L+Rd*.10; lz = Rd*1.02+.10; b.tube([(-Rd*.62, ly-.06, lz), (Rd*.62, ly-.06, lz)], .03, trim, 'metal', seg=7)
    for x in np.linspace(-.52, .52, lamps): light(b, x*Rd+(0 if not twin else 0), ly, lz, .105); b.tube([(x*Rd, ly-.06, lz), (x*Rd*.9, ly-.10, lz-.18)], .02, '#59666e', 'metal', seg=6)
    gun(b, (W+.18), -L/2+.70*L+.12, -R*.62, gs, col2, trim)
    if glowc:
        for ox in ((-twin, twin) if twin else (0,)):
            for a in (28, 152, 205, 335):
                pts = [(ox+math.cos(math.radians(a))*rr*1.012, -L/2+t*L, math.sin(math.radians(a))*rr*1.012) for rr, t in ((R*.80, .25), (R*.97, .38), (R, .48), (R, .58), (R*.99, .66))]; b.tube(pts, .022, glowc, 'glow', seg=6)
    finish(f'sub{i}', b, floor=None, dist=.6, ang=45)
def subs(ids):
    T = {1: dict(L=2.7, R=.82, col='#f2c230', col2='#e8792f', trim='#e9eef0', dome=1.04, tanks=(.19, 1.3, '#e9eef0'), thrs=[(1.18, -.75, .15, .17, 0)], lamps=2, gs=.7),
     2: dict(L=3.1, R=.86, col='#f0b51f', col2='#23282c', trim='#c6ccd0', dome=1.0, band=(.34, .44, .54), tanks=(.20, 1.6, '#23282c'), thrs=[(1.25, -.9, .2, .19, 0)], tower=(.55, .8, .34), lamps=2, gs=.75),
     3: dict(L=3.4, R=.92, col='#e2662b', col2='#f3ecd9', trim='#b9a26a', dome=.98, rings=3, tanks=(.24, 1.8, '#f3ecd9'), thrs=[(1.36, -1.0, .1, .2, 0), (1.36, .2, .45, .17, 1)], tower=(.6, .9, .36), lamps=3, gs=.8),
     4: dict(L=4.0, R=.96, col='#5f7f94', col2='#dfe7ea', trim='#cfd6da', dome=.98, tail=.16, fins=[('side', .9, -1.35, 0, .8, .9, 0), ('top', 0, -1.4, .55, .8, .9, 0)], thrs=[(1.42, -.6, -.2, .2, 0)], tower=(.6, 1.1, .42), port=2, skids=False, lamps=3, gs=.85),
     5: dict(L=4.2, R=1.0, col='#b8302c', col2='#2b2f36', trim='#e0b25a', dome=.98, band=(.30, .60), rings=2, tanks=(.27, 2.2, '#2b2f36'), thrs=[(1.5, -1.2, .2, .23, 0), (1.48, .1, .5, .19, 1)], tower=(.7, 1.1, .45), port=2, lamps=4, gs=.9),
     6: dict(L=4.5, R=1.0, col='#173b4a', col2='#0f2430', trim='#7fdfe6', dome=1.0, tail=.18, glowc='#58f0ff', fins=[('side', .92, -1.5, 0, .9, 1.0, 0), ('top', 0, -1.6, .6, .8, .9, 0)], thrs=[(1.5, -.7, -.25, .22, 0)], tower=(.6, 1.2, .4), port=2, skids=False, lamps=4, gs=.95),
     7: dict(L=4.9, R=1.12, col='#f4f3ec', col2='#d9482f', trim='#8f9aa0', dome=.98, nose=None, rings=2, tanks=(.30, 2.6, '#d9482f'), thrs=[(1.68, -1.4, .1, .26, 0), (1.62, .3, .6, .2, 1)], tower=(.9, 1.5, .6), port=3, lamps=5, gs=1.0),
     8: dict(L=4.6, R=.86, col='#2f6d63', col2='#e6b23c', trim='#e0b25a', dome=1.02, twin=.98, rings=1, thrs=[(2.15, -.8, .1, .24, 0), (2.1, .3, .5, .2, 1)], port=2, lamps=5, gs=1.05, glowc='#ffe08a'),
     9: dict(L=5.9, R=1.10, col='#6a7680', col2='#3a444d', trim='#cfd6da', dome=.98, tail=.12, fins=[('side', 1.0, .1, -.25, 1.35, 1.4, 14), ('top', 0, -.2, .95, 1.3, 1.5, 0), ('side', .5, -2.35, 0, .8, .8, 0), ('top', 0, -2.4, .3, 1.1, .9, 0)], thrs=[(1.55, -1.5, -.45, .26, 0)], port=3, skids=False, lamps=4, gs=1.15),
     10: dict(L=6.4, R=1.24, col='#171a2b', col2='#2b2450', trim='#d9a93a', dome=1.0, tail=.16, rings=3, glowc='#a86bff', tanks=(.34, 3.2, '#2b2450'), fins=[('side', 1.1, -2.1, .1, 1.2, 1.3, -10), ('top', 0, -2.2, .7, 1.2, 1.3, 0)], thrs=[(1.95, -1.6, -.2, .32, 0), (1.9, .5, .7, .25, 1)], tower=(.9, 1.7, .6), port=3, lamps=6, gs=1.25),
     # 1.4.0
     11: dict(L=6.6, R=1.22, col='#5a646c', col2='#33393f', trim='#cfd8dc', dome=1.0, tail=.12, glowc='#dff6ff', band=(.30, .60), fins=[('side', 1.1, .3, -.1, 1.5, 1.6, 8), ('side', .6, -2.6, 0, 1.0, 1.0, 0), ('top', 0, -2.6, .4, 1.3, 1.1, 0)], thrs=[(1.75, -1.7, -.4, .32, 0)], tower=(.8, 2.0, .42), port=4, skids=False, lamps=6, gs=1.35),
     12: dict(L=6.8, R=1.28, col='#6e1420', col2='#241a20', trim='#e0ab3a', dome=1.0, tail=.16, rings=3, glowc='#ffcf6a', tanks=(.36, 3.4, '#8f1f2a'), fins=[('side', 1.15, -2.3, .1, 1.4, 1.5, -12), ('top', 0, -2.4, .7, 1.4, 1.5, 0)], thrs=[(2.05, -1.8, -.2, .36, 0), (2.0, .6, .75, .27, 1)], tower=(1.0, 1.8, .66), port=4, lamps=6, gs=1.45),
     13: dict(L=7.2, R=1.32, col='#0e0d12', col2='#1c1a24', trim='#e8b84a', dome=1.02, tail=.14, rings=3, glowc='#ffcf5a', fins=[('side', 1.2, .2, -.2, 1.9, 1.9, 12), ('side', 1.0, -2.6, .1, 1.4, 1.4, -14), ('top', 0, -.4, 1.15, 1.2, 1.9, 0), ('top', 0, -2.7, .6, 1.6, 1.5, 0)], thrs=[(1.95, -1.9, -.5, .38, 0)], port=4, skids=False, lamps=7, gs=1.55)}
    for i in ids: sub(i, **T[i])
def spears():
    for i, (g, m, t, L) in enumerate((('#a9713f', '#9aa4aa', '#d9603a', 1.05), ('#2b333c', '#d9e6e4', '#2f8fa0', 1.2), ('#3a2a5a', '#f0c64a', '#8a6bff', 1.35),
     ('#d9d2bd', '#efe9d6', '#5f8f8a', 1.40), ('#2b333c', '#b9c6cf', '#58e6ff', 1.44), ('#3a1218', '#c8323a', '#ff8a5a', 1.48), ('#5a3a10', '#ffd05a', '#fff0b0', 1.52), ('#14202f', '#2f7dff', '#ffc845', 1.58))):
        reset(); b = B('Spear'); wd = 'wood' if i == 0 else 'cloth'
        b.tube([(0, -.10, -.02), (0, -.26, -.04), (0, -.36, -.06)], [.022, .030, .040], g, wd, seg=10); b.box((.04, .16, .055), (0, 0, 0), color=g, mat='vcol', bevel=.012, seg=3); b.tube([(0, .02, -.03), (0, .0, -.13)], [.020, .018], g, wd, seg=9); b.tube([(0, .075, -.03), (0, .075, -.075), (0, .02, -.08)], .006, m, 'metal', seg=6)
        b.cyl(.021, L*.62, (0, .06, .01), Y, color=m, mat='metal', seg=14); b.cyl(.026, .07, (0, .06+L*.60, .01), Y, color=t, mat='vcol', seg=14); b.cyl(.026, .05, (0, .16, .01), Y, color=t, mat='vcol', seg=14)
        for x in (-.034, .034): b.tube([(x*.5, .06+L*.62, .012), (x, .06+L*.45, .02), (x*.6, .16, .042)], .006, t, 'cloth', seg=6)
        b.tube([(0, .1, .045), (0, .06+L*.95, .045)], .0055, '#e9eef0', 'metal', seg=7); b.lathe([(.0055, 0), (.017, .012), (0, .10)], (0, .06+L*.95, .045), Y, color='#ffb27a', mat='metal', seg=4)
        b.cyl(.036, .03, (.035, .12, -.02), (0, 90, 0), color=m, mat='metal', seg=16)
        if i > 2:  # 1.4.0: heavier heads, side blades and lit bands
            for q in range(i-2): ring(b, .030, .0065, (0, .22+.09*q, .01), Y, t, 'glow' if i in (4, 7) else 'gold', seg=16, ts=7)
            for x in (-1, 1): b.tube([(x*.012, .06+L*.86, .045), (x*.055, .06+L*.80, .045), (x*.075, .06+L*.93, .045)], [.008, .008, .002], m, 'metal', seg=6)
            b.lathe([(.0055, 0), (.026+.003*(i-3), .018), (0, .17)], (0, .06+L*.95, .045), Y, color=t, mat='gold' if i == 6 else 'metal', seg=4); b.box((.05, .20, .03), (0, .24, -.028), color=g, mat='vcol', bevel=.01, seg=2)
        finish(f'spear{i+1}', b, floor=None, dist=.1, ang=45)
    reset(); b = B('Bolt'); b.tube([(0, -.6, 0), (0, .42, 0)], .0085, '#e9eef0', 'metal', seg=8); b.lathe([(.009, 0), (.034, .03), (0, .19)], (0, .40, 0), Y, color='#ffb27a', mat='metal', seg=4)
    for a in range(3): d = Vector((math.cos(a*2.094), 0, math.sin(a*2.094))); b.tube([(0, .44, 0), Vector((0, .30, 0))+d*.05], .005, '#e9eef0', 'metal', seg=5); b.box((.05, .12, .006), Vector((0, -.52, 0))+d*.03, (0, -a*120, 0), color='#d9603a', mat='vcol', bevel=.002)
    finish('bolt', b, floor=None, dist=.1, ang=45)
def reef():
    reset(); obs = []
    def one(n, f, dist=.4): b = B(n); f(b); o = b.done(); smooth_angle([o], 45); bake([o], dist, 0); obs.append(o)
    def fan(b):
        def br(p, d, l, r, k):
            q = p+d*l; b.tube([p, (p+q)/2+Vector((rnd.uniform(-.02, .02), 0, rnd.uniform(-.01, .02))), q], [r, r*.85, r*.7], ('#c8407a', '#d85a8a', '#e8789a', '#f0a0b8', '#f8c0cc')[min(k, 4)], 'vcol', seg=5, cap=k > 3)
            if k < 5: [br(q, (Matrix.Rotation(math.radians(a+rnd.uniform(-8, 8)), 3, 'Y')@d).normalized(), l*rnd.uniform(.74, .88), r*.70, k+1) for a in ((-26, 22) if k else (-34, 0, 34))]
        br(Vector((0, 0, -.03)), Vector((0, 0, 1)), .20, .030, 0)
    def brain(b):
        def fn(p): u = p.normalized(); w = math.sin(9*noise.noise(u*2.3)+u.x*7)*.5+.5; return Vector((u.x, u.y, max(u.z, -.2)))*(1+.05*w+.05*noise.noise(u*1.5))
        b.ball(1, (0, 0, .05), (.42, .38, .34), '#d9a64a', sub=5, fn=fn, cf=lambda c: mul(hexc('#d9a64a'), .55+.9*min(1, max(0, (c.length-.98)*8))))
    def tubes(b):
        for i in range(7): a = i*2.4; r = .05+.035*i; h = rnd.uniform(.28, .62); w = rnd.uniform(.05, .08); q = (math.cos(a)*r*1.5, math.sin(a)*r*1.5, -.04); t = (rnd.uniform(-12, 12), rnd.uniform(-12, 12), 0); b.lathe([(w*.6, 0), (w*.8, h*.3), (w*.95, h*.7), (w*1.12, h*.96), (w*1.1, h), (w*.8, h*.98), (w*.6, h*.6), (0, h*.5)], q, t, color=('#7a5ad0', '#9a6ae0', '#5a7ad8')[i % 3], mat='vcol', seg=14)
    def plate(b):
        for i in range(4): z = .10+.13*i; r = .46-.07*i; b.lathe([(0, z-.05), (.05, z-.05), (r*.6, z), (r, z+.05), (r*.98, z+.065), (r*.6, z+.03), (0, z)], (.05*math.sin(i*2), .05*math.cos(i*2), 0), (rnd.uniform(-7, 7), rnd.uniform(-7, 7), 0), color=('#4f9f8a', '#6ab59a', '#8acaa8', '#b0dcb8')[i], mat='vcol', seg=22)
        b.cyl(.07, .5, (0, 0, -.05), color='#3f7f70', mat='vcol')
    def grass(b):
        for i in range(16): a = rnd.uniform(0, 6.28); r = rnd.uniform(0, .18); h = rnd.uniform(.35, .8); d = Vector((math.cos(a), math.sin(a), 0)); p = d*r; s = Vector((-d.y, d.x, 0))*.014; f = lambda u, v, p=p, h=h, d=d, s=s: p+Vector((0, 0, h*v-.03))+d*(.16*h*v*v)+s*(u-.5)*2*(1-v*.8); b.grid(f, 1, 5, ('#3f8f5a', '#4fa060', '#2f7a50')[i % 3], 'leaf')
    def star(b): 
        for i in range(5): a = i*2*math.pi/5; b.tube([(0, 0, .03), (math.cos(a)*.11, math.sin(a)*.11, .028), (math.cos(a)*.21, math.sin(a)*.21, .01)], [.05, .034, .010], '#e8602f', 'vcol', seg=8)
        b.ball(.055, (0, 0, .025), (1, 1, .6), '#f08a4a', sub=2)
    def chim(b): # hydrothermal chimney
        for i, (x, y, h, r) in enumerate(((0, 0, 2.6, .34), (.42, .15, 1.7, .24), (-.32, .30, 1.2, .22), (.1, -.42, .8, .2))):
            pr = [(r*1.7, -.1)]+[(r*(1.5-.95*t+.14*math.sin(t*23+i)+.10*math.sin(t*41)), h*t) for t in np.linspace(.02, 1, 15)]+[(r*.28, h*.98), (0, h*.86)]; b.lathe(pr, (x, y, 0), (rnd.uniform(-4, 4), rnd.uniform(-4, 4), 0), color='#6a5a50', mat='rock', seg=14); b.lathe([(r*.30, 0), (0, .02)], (x, y, h*.93), color='#ff8a3a', mat='glow', seg=10)
    def ribs(b): # whale fall
        c = '#d8d2c0'; b.tube([(0, y, .24+.10*math.sin(y*.9)) for y in np.linspace(-2.6, 2.4, 18)], [.10+.05*math.sin((k+1)/19*3.1) for k in range(18)], c, 'vcol', seg=9)
        for k, y in enumerate(np.linspace(-1.9, 1.7, 9)):
            for sd in (-1, 1): h = 1.25*math.sin((k+1.6)/11*math.pi)+.15; b.tube([(sd*.10, y, .30), (sd*.62*h, y-.05, .55*h+.2), (sd*.78*h, y-.12, 1.05*h), (sd*.46*h, y-.22, 1.55*h)], [.055, .05, .042, .018], c, 'vcol', seg=7)
        b.ball(1, (0, 3.1, .34), (.46, .95, .36), c, 'vcol', sub=4, fn=lambda p: Vector((p.x*(1-.45*max(0, p.y)), p.y, p.z*(1-.35*max(0, p.y))))); [b.ball(.13, (sd*.36, 2.75, .46), (.6, 1, .8), '#1a1c20', sub=2) for sd in (-1, 1)]
    def worms(b):
        for i in range(12): a = rnd.uniform(0, 6.28); r = rnd.uniform(.02, .26); h = rnd.uniform(.5, 1.2); d = Vector((math.cos(a), math.sin(a), 0)); p = d*r; q = p+d*.12*h+Vector((0, 0, h)); b.tube([p-Vector((0, 0, .05)), p+Vector((0, 0, h*.5)), q], [.032, .028, .026], '#e9e2d0', 'vcol', seg=7); b.ball(1, q+Vector((0, 0, .05)), (.036, .036, .09), '#ff4a4a', 'glow' if i % 3 == 0 else 'vcol', sub=2)
    def wreck(b): # broken bow of an old boat
        for t in np.linspace(0, 1, 9): 
            for sd in (-1, 1): w = 1.15*(1-t**2.2)+.04; b.tube([(0, t*3.4, -.05), (sd*w*.7, t*3.4, .25), (sd*w, t*3.4, .95+.5*t)], [.06, .055, .04], '#5a4a3a', 'wood', seg=7)
        for sd in (-1, 1):
            for z in (.25, .55, .85):
                if (sd, z) != (1, .55): b.tube([(sd*(1.15*(1-t**2.2)+.06)*(.62+.42*z), t*3.4, z+.5*t*z) for t in np.linspace(.05 if z < .8 else .3, .98, 14)], .055, '#6a5844', 'wood', seg=6)
        b.tube([(0, 3.35, -.1), (0, 3.7, 1.6)], .08, '#4a3c30', 'wood', seg=8); b.tube([(-.3, .6, .1), (.6, .9, 2.4)], [.09, .05], '#5a4a3a', 'wood', seg=9); b.tube([(-.25, .7, 1.75), (1.1, 1.1, 2.1)], .035, '#5a4a3a', 'wood', seg=7)
    for n, f, d in (('Fan', fan, .3), ('Brain', brain, .4), ('Tubes', tubes, .3), ('Plate', plate, .4), ('Sgrass', grass, .3), ('Star', star, .2), ('Chimney', chim, .8), ('Ribs', ribs, .8), ('Worms', worms, .4), ('Wreck', wreck, .8)): one(n, f, d)
    export('reef', obs)
a = sys.argv[-1]
if a.startswith('subs'): subs([int(x) for x in a[4:].split('-')])
else: globals()[a]()

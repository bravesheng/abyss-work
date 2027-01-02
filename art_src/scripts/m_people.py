import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
def face_pt(R, sc, yaw, pitch, out=1.0):
    y, p = math.radians(yaw), math.radians(pitch); return Vector((math.sin(y)*math.cos(p)*R*sc[0], math.cos(y)*math.cos(p)*R*sc[1], math.sin(p)*R*sc[2]))*out
def person(name, C, merchant=False):
    apron = merchant or 'apron' in C; hood = C.get('hood'); vest = 'vest' in C
    reset(); obs = []; hs = (1.0, .96, .95); HR = .29
    # proportions
    hip = .46; sh = .86; neck = .93; hc = 1.2
    b = B('Torso'); fat = 1.18 if merchant else 1.
    pr = [(0, .40), (.12, .405), (.165, .44), (.178, .52), (.172, .62), (.16, .72), (.145, .81), (.10, .88), (.06, .92), (0, .925)]
    def tc(c): return hexc(C['shirt2']) if (not apron and int((c.z-.4)/.052) % 2 == 0 and c.z > .52) else hexc(C['pants'] if c.z < .5 else C['shirt'])
    b.lathe([(r*fat, z) for r, z in pr], color=C['shirt'], seg=28, cf=tc, sc=(1.08, .9, 1))
    if vest:  # life vest: two puffy front panels, back panel, straps and buckles
        for sx in (-1, 1):
            for z, h in ((.60, .075), (.72, .07)): b.ball(1, (sx*.088, .128, z), (.082, .052, h), C['vest'], sub=3, rot=(0, 0, -sx*16))
            b.tube([(sx*.11, .13, .77), (sx*.125, .09, .87), (sx*.12, .0, .895), (sx*.115, -.09, .85), (sx*.1, -.14, .76)], .026, C['vest'], seg=10)
            b.tube([(sx*.165, .06, .66), (sx*.195, .0, .655), (sx*.165, -.07, .66)], .018, '#2b2f38', seg=8)
        for z, h in ((.60, .075), (.72, .075)): b.ball(1, (0, -.135, z), (.155, .05, h), C['vest'], sub=3)
        b.box((.05, .022, .04), (0, .172, .66), color='#2b2f38', mat='vcol', bevel=.006); b.box((.33, .014, .022), (0, .163, .66), color='#2b2f38', mat='vcol', bevel=.005)
    elif apron:  # apron with pocket, neck strap
        def ap(u, v):
            a = (.5-u)*2.1*(1-.25*v); z = .30+.5*v; r = .222*fat*(.93 if z > .6 else 1.02); return Vector((math.sin(a)*r*1.06, math.cos(a)*r*.93+.01*math.sin(u*9)*(1-v), z))
        b.grid(ap, 18, 12, C['apron'], 'cloth'); b.box((.17, .02, .10), (0, .232, .50), color='#8c5a35', mat='vcol', bevel=.008, rot=(4, 0, 0))
        for sx in (-1, 1): b.tube([(sx*.12, .19, .79), (sx*.09, .12, .90), (sx*.06, -.04, .93)], .012, C['apron'], seg=6)
        b.tube([(math.sin(a)*.235, math.cos(a)*.20, .52) for a in np.linspace(1., 2*math.pi-1., 16)], .014, C['apron'], seg=6)
    torso = b.done((0, 0, hip)); obs.append(torso)
    # head: the round smiling face from the design sheet (two upright eye lines + smile)
    b = B('Head'); sk = C['skin']
    def hc_f(c):
        k = max(0, min(1, (c.z-.1)*1.5)); return tuple(a*(1-.0*k) for a in hexc(sk))
    if hood: # 海上商人: a pale mask without a mouth inside a deep hood
        b.ball(HR*.93, (0, .02, hc-.01), (.92, .90, 1.0), '#e9e4d6', sub=4); b.tube([Vector((0, 0, hc))+face_pt(HR, hs, 0, p, 1.0) for p in (30, 14, -4, -22, -40)], [.004, .007, .004, .008, .003], '#7a5a4a', seg=6)
        HP_ = [(.27, -.33), (.34, -.20), (.375, .0), (.36, .17), (.27, .30), (.12, .38), (.0, .40)]; op = lambda v: .88*max(0, 1-max(0, v-.55)/.38)**.5 # the opening closes above the brow
        def hoodf(u, v, k=1.):
            q = v*(len(HP_)-1); n = min(int(q), len(HP_)-2); r = HP_[n][0]+(HP_[n+1][0]-HP_[n][0])*(q-n); z = HP_[n][1]+(HP_[n+1][1]-HP_[n][1])*(q-n); a = op(v)+(2*math.pi-2*op(v))*u; return Vector((math.sin(a)*r*k, math.cos(a)*r*k-.055+.05*max(0, math.cos(a))*(1-v), hc+z*k))
        b.grid(lambda u, v: hoodf(1-u, v), 34, 16, C['hat'], 'cloth'); b.grid(lambda u, v: hoodf(u, v, .95), 34, 16, mul(hexc(C['hat']), .35), 'cloth'); [b.tube([hoodf(u, v) for v in np.linspace(0, .93, 15)], .032, mul(hexc(C['hat']), 1.25), 'cloth', seg=8) for u in (0, 1)]
        b.ball(.11, (0, -.20, hc+.34), (1, 1.5, .8), C['hat'], 'cloth', sub=3, rot=(-35, 0, 0)); b.lathe([(.15, 0), (.33, -.06), (.36, -.20), (.30, -.24), (.15, -.16)], (0, 0, .97), color=mul(hexc(C['hat']), .9), mat='cloth', seg=26)
    else: b.ball(HR, (0, 0, hc), hs, sk, sub=4)
    for sx in (() if hood else (-1, 1)):
        b.ball(.045, (sx*.285, -.01, hc-.02), (.55, 1, 1.1), mul(hexc(sk), .93), sub=2)
        b.ball(.042, Vector((0, 0, hc))+face_pt(HR, hs, sx*36, -14, .985), (1, .3, .62), '#ef9a86', sub=2, rot=(0, 0, -sx*36))
    sm = [Vector((0, 0, hc))+face_pt(HR, hs, a, -13-13*math.cos(math.radians(a*3.4)), 1.0) for a in np.linspace(-24, 24, 15)]
    if hood: pass
    elif merchant:
        for sx in (-1, 1): b.tube([Vector((0, 0, hc))+face_pt(HR, hs, sx*a, p, 1.03) for a, p in ((1, -9), (9, -10), (18, -14), (26, -12))], [.03, .036, .026, .008], '#eceae2', seg=10)
        def bf(v): 
            return v*(1+.10*noise.noise(v*7))
        b.ball(.2, (0, .115, hc-.2), (1.02, .72, .74), '#eceae2', sub=3, fn=bf); b.ball(.11, (0, .16, hc-.33), (.9, .8, .9), '#e4e1d6', sub=3, fn=bf)
        for sx in (-1, 1): b.ball(.12, (sx*.19, .05, hc-.12), (.55, .8, 1.1), '#e8e5dc', sub=3, fn=bf)
        b.ball(.045, Vector((0, 0, hc))+face_pt(HR, hs, 0, -3, 1.05), (1, .9, .85), mul(hexc(sk), .9), sub=3)
    else:
        b.tube(sm, [.006]+[.0115]*13+[.006], '#3a2a2a', seg=8)
    # hat
    if hood: pass
    elif 'hair' in C: # guests and cooks: hair, and a knotted band for the cook
        b.ball(HR*1.06, (0, -.035, hc+.045), (1.0, .98, .93), C['hair'], 'cloth', sub=4, fn=lambda v: v*(1+.03*noise.noise(v*14)) if (v.z > -.02*1 and not (v.y > .12 and v.z < .135)) or v.y < -.02 and v.z > -.17 else v*.80)
        if C.get('bun'): b.ball(.12, (0, -.17, hc+.30), (1, 1, .9), C['hair'], 'cloth', sub=3)
        if 'band' in C: b.lathe([(.300, -.03), (.318, -.02), (.318, .03), (.300, .04)], (0, -.01, hc+.10), (-7, 0, 0), C['band'], 'cloth', 32); b.ball(.03, (0, .302, hc+.125), (1, .4, 1), '#c8322a', sub=2); [b.box((.05, .02, .15), (sx*.05, -.33, hc+.02), (0, sx*16, 0), color=C['band'], mat='cloth', bevel=.008) for sx in (-1, 1)]
    elif merchant:
        pr = [(.52, .02), (.50, .035), (.38, .075), (.30, .10), (.285, .14), (.27, .23), (.21, .29), (.10, .31), (0, .312)]
        b.lathe(pr+[], (0, -.05, hc+.10), (-15, 0, 0), C['hat'], 'cloth', 32, cf=lambda c: mul(hexc(C['hat']), .82+.25*((int(math.hypot(c.x, c.y)*55)+int(math.atan2(c.y, c.x)*12)) % 2)))
        b.lathe([(.50, .03), (.38, .06), (.28, .085), (0, .09)][::-1], (0, -.05, hc+.10), (-15, 0, 0), mul(hexc(C['hat']), .6), 'cloth', 32)
        b.lathe([(.292, .10), (.297, .115), (.287, .16), (.279, .165)], (0, -.05, hc+.10), (-15, 0, 0), '#8a2f2a', 'cloth', 32)
    else:
        pr = [(.405, -.035), (.415, -.02), (.40, -.005), (.335, .045), (.302, .08), (.292, .12), (.265, .205), (.20, .262), (.10, .285), (0, .29)]
        b.lathe(pr, (0, -.03, hc+.075), (-13, 0, 0), C['hat'], 'cloth', 36, cf=lambda c: mul(hexc(C['hat']), 1.0 if (c.z > .088 or c.z < .06) else .72))
        b.lathe([(0, .10), (.28, .08), (.33, .035), (.405, -.033)], (0, -.03, hc+.075), (-13, 0, 0), mul(hexc(C['hat']), .62), 'cloth', 36)
    head = b.done((0, 0, neck), torso); obs.append(head)
    b = B('Eyes')
    for sx in (-1, 1):
        if hood: b.ball(.034, Vector((0, 0, hc))+face_pt(HR, hs, sx*19, 8, .965), (1.15, .5, 1.5), '#0a0c0c', sub=2); b.ball(.011, Vector((0, 0, hc))+face_pt(HR, hs, sx*19, 7, 1.02), color='#8affb0', mat='glow', sub=2); continue
        p = [Vector((0, 0, hc))+face_pt(HR, hs, sx*13, a, 1.004) for a in np.linspace(-1, 19, 8)]; b.tube(p, [.010]+[.0165]*6+[.010], '#241c22', seg=10)
        b.ball(.0062, Vector((0, 0, hc))+face_pt(HR, hs, sx*13-1.4, 15, 1.045), color='#ffffff', sub=1)
    ez = hc+HR*.15; obs.append(b.done((0, .27, ez), head))
    # arms / legs: overlapping balls at the joints keep bends seamless
    for sx, sd in ((-1, 'L'), (1, 'R')):
        S = Vector((sx*.205*fat, 0, sh-.03)); E = S+Vector((sx*.045, 0, -.185)); Hn = E+Vector((sx*.012, 0, -.165))
        b = B('ArmU'+sd); b.ball(.066, S, color=C['shirt'], sub=3); b.tube([S, S.lerp(E, .5), E], [.063, .058, .053], C['shirt'], seg=16); b.ball(.053, E, color=C['shirt'], sub=3); au = b.done(S, torso); obs.append(au)
        b = B('ArmL'+sd); b.ball(.0535, E, color=C['shirt'], sub=3); mid = E.lerp(Hn, .42); b.tube([E, mid], [.0535, .055], C['shirt'], seg=16); b.lathe([(.052, 0), (.062, .004), (.063, .022), (.05, .026)], mid-Vector((0, 0, .008)), color=C['cuff'], seg=16)
        b.tube([mid, Hn], [.041, .037], sk, seg=14); b.ball(.056, Hn-Vector((0, 0, .032)), (.86, 1., 1.08), sk, sub=3); b.ball(.024, Hn+Vector((-sx*.03, .042, -.018)), (1, 1, 1.5), sk, sub=2, rot=(-25, 0, 0)); obs.append(b.done(E, au))
        Hp = Vector((sx*.088*fat, 0, hip)); K = Hp+Vector((sx*.004, .004, -.20)); F = K+Vector((0, 0, -.215))
        b = B('LegU'+sd); b.ball(.088, Hp, color=C['pants'], sub=3); b.tube([Hp, Hp.lerp(K, .55), K], [.087, .081, .074], C['pants'], seg=18); b.ball(.074, K, color=C['pants'], sub=3); lu = b.done(Hp, torso); obs.append(lu)
        b = B('LegL'+sd); b.ball(.0735, K, color=C['pants'], sub=3); b.tube([K, K+Vector((0, 0, -.05))], [.0735, .076], C['pants'], seg=18)
        b.lathe([(.05, -.03), (.078, -.034), (.082, -.045), (.08, -.06), (.066, -.075), (.064, -.15), (.07, -.19)], K, color=C['boot'], seg=20)
        b.ball(1, F+Vector((0, .028, .035)), (.075, .125, .062), C['boot'], sub=3, fn=lambda v: Vector((v.x, v.y, max(v.z, -.55)))); b.box((.15, .25, .024), F+Vector((0, .028, .0)), color=C['sole'], mat='vcol', bevel=.012, seg=3); obs.append(b.done(K, lu))
    smooth_angle(obs, 50); bake(obs, .28, 0., .8, .6); export(name, obs)
if 'player' in sys.argv: person('player', dict(skin='#ffe7c9', hat='#f6bf2e', shirt='#f4f1e6', shirt2='#2f5d8c', vest='#ef6a2c', pants='#46607a', boot='#f2b92b', sole='#6b4a2a', cuff='#e8e4d6'))
if 'merchant' in sys.argv: person('merchant', dict(skin='#f3cda4', hat='#d8b871', shirt='#3f7d78', shirt2='#3f7d78', apron='#b8502f', pants='#5c4a3a', boot='#4a3528', sole='#2c211b', cuff='#2f625e'), True)
if 'keeper' in sys.argv: person('keeper', dict(skin='#eec49a', hat='#2f4a63', shirt='#8f2f33', shirt2='#8f2f33', apron='#d9b25a', pants='#2f3a4a', boot='#3a2a22', sole='#211915', cuff='#d9b25a'), True)  # 會長 of 獵魚公會
# 1.6.0: 海上商人, cooks and guests of 壽司店
if 'seller' in sys.argv: person('seller', dict(hood=True, skin='#d9d2c0', hat='#4a4566', shirt='#3d3956', shirt2='#3d3956', apron='#5a1f24', pants='#22202e', boot='#1a1820', sole='#0f0e13', cuff='#8a7a4a'), True)
if 'chef' in sys.argv: person('chef', dict(skin='#f6d2ab', hair='#2a211d', band='#f6f3ea', shirt='#f4f1e8', shirt2='#f4f1e8', apron='#2f4f78', pants='#3a4652', boot='#2b2f36', sole='#16181c', cuff='#dcd8cb'))
if 'guest1' in sys.argv: person('guest1', dict(skin='#ffe0c0', hair='#6b3f26', bun=True, shirt='#e58a9a', shirt2='#f7d9dc', pants='#7a5a8a', boot='#a8485a', sole='#4a2a30', cuff='#f7e9e2'))
if 'guest2' in sys.argv: person('guest2', dict(skin='#eec49a', hair='#c9ccd0', shirt='#3f6f9a', shirt2='#345d84', pants='#4a4f55', boot='#3a2a22', sole='#211915', cuff='#d9dde0'))
if 'guest3' in sys.argv: person('guest3', dict(skin='#d9a67a', hair='#1d1a1e', shirt='#4f9a6a', shirt2='#f0c94a', pants='#35505a', boot='#e0a52a', sole='#5a4420', cuff='#e8e4d6'))

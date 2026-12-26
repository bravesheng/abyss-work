"""渡劫果: 15 grades (設計稿 202612261055). Same crown and lightning-bolt leaf on all of them, colour and shape change with the grade."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
PI = math.pi
def pol(v): return math.atan2(v.y, v.x), max(-1., min(1., v.normalized().z))
def crown(b, z, c='#5a4630', leaf='#7fd04a', s=1., mat='vcol'):
    b.tube([(0, 0, z-.05), (.012*s, 0, z+.06*s), (.045*s, .01, z+.17*s)], [.034*s, .024*s, .030*s], c, mat, seg=10)
    # the bolt-shaped leaf
    P = [(0, 0), (.20, .13), (.15, .02), (.36, .12), (.27, -.03), (.52, .02), (.26, -.14), (.30, -.05), (.10, -.12), (.14, -.02)]
    bm = b.bm; mi = b._mi('vcol'); xf = M((.03*s, 0, z+.12*s), (12, -24, 24), (s, s, s)); c0 = hexc(leaf)
    for sg, dz in ((1, .012), (-1, -.012)):
        vs = [bm.verts.new(xf@Vector((x, y, dz+.10*x-.16*x*x))) for x, y in P]; f = bm.faces.new(vs if sg > 0 else vs[::-1]); f.material_index = mi
        for l in f.loops: l[b.co] = (*mul(c0, 1. if sg > 0 else .7), 1)
    n = len(P); A = [xf@Vector((x, y, .012+.10*x-.16*x*x)) for x, y in P]; Z = [xf@Vector((x, y, -.012+.10*x-.16*x*x)) for x, y in P]
    for i in range(n):
        j = (i+1) % n; f = bm.faces.new([bm.verts.new(q) for q in (Z[i], Z[j], A[j], A[i])]); f.material_index = mi
        for l in f.loops: l[b.co] = (*mul(c0, .85), 1)
def body(b, fn, cf, mat='skin', sub=5, loc=(0, 0, 0)): b.ball(1., loc, mat=mat, sub=sub, fn=fn, cf=cf)
def mix(a, c, t): t = max(0., min(1., t)); return tuple(x+(y-x)*t for x, y in zip(a, c))
def dim(v, z0=.46, k=.10, w=.30): # dimple under the stem
    r = math.hypot(v.x, v.y); return Vector((v.x, v.y, v.z-(k*math.exp(-(r/w)**2) if v.z > 0 else -k*.6*math.exp(-(r/(w*.8))**2))))
def f1(b): # 灰: a river pebble that happens to have a stem
    o = Vector((3.1, 1.2, 0)); g0, g1 = hexc('#7c8288'), hexc('#b4b9bd')
    body(b, lambda p: dim(Vector((p.x*.47, p.y*.45, p.z*.40))*(1+.10*noise.noise(p*1.5+o)+.02*noise.noise(p*6+o)), k=.05), lambda c: mix(g0, g1, .5+.9*noise.noise(c*5+o)+.5*noise.noise(c*17))); crown(b, .36, leaf='#a7adb2')
def f2(b): # 白: pear
    w, bl = hexc('#f6f3ea'), hexc('#f4d9c8')
    def fn(p): z = p.z; r = (.47 if z < 0 else .47*(1-.52*z**1.25))*(1+.02*math.cos(3*math.atan2(p.y, p.x))); return Vector((p.x*r, p.y*r, z*(.44 if z < 0 else .60)))
    body(b, fn, lambda c: mix(w, bl, .5+.9*noise.noise(c*2.2)-.4)); crown(b, .57, leaf='#cfe8b8')
def f3(b): # 綠: five-lobed apple
    a, c1 = hexc('#1f7a1c'), hexc('#7fc81e')
    def fn(p): a = math.atan2(p.y, p.x); k = 1+.055*math.cos(5*a)*(1-abs(p.z)*.2); return dim(Vector((p.x*.50*k, p.y*.50*k, p.z*.46-.05*math.cos(5*a)*max(-p.z, 0)**3)), k=.15, w=.26)
    body(b, fn, lambda c: mix(a, c1, .45+1.1*c.z+.6*noise.noise(Vector((c.x*9, c.y*9, c.z*1.5))))); crown(b, .36)
def f4(b): # 藍: droplet with a flowing groove
    a, c1 = hexc('#0c3fc4'), hexc('#58c4ff')
    def fn(p):
        z = p.z; r = .47*math.sqrt(max(1-z*z, 0))/max(math.hypot(p.x, p.y), 1e-5) if abs(z) < .9999 else 0; k = (1-.62*max(z, 0)**1.1); an = math.atan2(p.y, p.x)+z*1.5; k *= 1-.05*max(0, math.cos(an*3))**6
        return Vector((p.x*r*k, p.y*r*k, z*.42+(.26*max(z, 0)**2.2)))
    body(b, fn, lambda c: mix(a, c1, .25+.9*c.z+.35*math.cos((math.atan2(c.y, c.x)+c.z*3.2)*3))); crown(b, .64, leaf='#4fd0c0')
def f5(b): # 紫: cluster of berries
    r = random.Random(5); P = [(0, 0, .30)]+[(math.cos(i/5*2*PI)*.24, math.sin(i/5*2*PI)*.24, .20) for i in range(5)]+[(math.cos(i/6*2*PI+.4)*.29, math.sin(i/6*2*PI+.4)*.29, -.04) for i in range(6)]+[(math.cos(i/4*2*PI)*.20, math.sin(i/4*2*PI)*.20, -.25) for i in range(4)]+[(0, 0, -.42), (0, 0, 0)]
    for i, q in enumerate(P):
        h = mix(hexc('#4a10ae'), hexc('#8638ee'), r.random()); R = .175*r.uniform(.92, 1.1)*(1.35 if i == len(P)-1 else 1); b.ball(1., q, mat='skin', sub=3, fn=lambda p, R=R: p*R, cf=lambda c, h=h: mix(mul(h, .75), mix(h, (1, 1, 1), .12), .5+2.2*c.z)); 
    crown(b, .44, leaf='#6fbf4a')
def f6(b): # 橘: ribbed like a pumpkin
    a, c1 = hexc('#c03c00'), hexc('#ff9414')
    def fn(p): an = math.atan2(p.y, p.x); k = .86+.14*abs(math.cos(an*4.5))**.55; q = 1-.22*(1-math.hypot(p.x, p.y))**2; return dim(Vector((p.x*.54*k, p.y*.54*k, p.z*.40*q)), k=.13, w=.2)
    body(b, fn, lambda c: mix(a, c1, abs(math.cos(math.atan2(c.y, c.x)*4.5))**.8*.95)); crown(b, .33, c='#5f7a34', s=1.1)
def f7(b): # 黃: star fruit, the ridges point up like a crown
    a, c1 = hexc('#d98200'), hexc('#ffd90f')
    def fn(p): an = math.atan2(p.y, p.x); s = abs(((an/(2*PI)*5+.5) % 1)-.5)*2; k = .40+.60*(1-s)**1.25; prof = (1-abs(p.z)**2.6)**.5/max(math.hypot(p.x, p.y), 1e-4) if abs(p.z) < .9995 else 0; return Vector((p.x*prof*.52*k, p.y*prof*.52*k, p.z*.52))
    body(b, fn, lambda c: mix(a, c1, math.hypot(c.x, c.y)*2.0)); crown(b, .50, leaf='#8fd04a')
def f8(b): # 紅: dragon fruit, scales curling away
    a, c1 = hexc('#b8102c'), hexc('#ff4a50'); body(b, lambda p: Vector((p.x*.41, p.y*.41, p.z*.50)), lambda c: mix(a, c1, .5+.8*c.z)); gr = hexc('#9adf4a')
    for j in range(6):
        z = -.36+.145*j; R = .41*math.sqrt(max(1-(z/.50)**2, .02)); n = (5, 7, 8, 8, 7, 5)[j]
        for i in range(n):
            an = (i+.5*(j % 2))/n*2*PI; d = Vector((math.cos(an), math.sin(an), 0)); sd = Vector((-d.y, d.x, 0)); up = Vector((0, 0, 1)); L = .24+.012*j
            def sc(u, v, d=d, sd=sd, R=R, z=z, L=L): w = .105*math.sin(PI*min(1, v*.62+.38))*(1-v**3); return d*(R-.02+.17*v*v)+sd*((u-.5)*2*w)+up*(z+L*v-.05*v*v)-d*(.05*(2*u-1)**2)
            cf = lambda u, v: mix(mix(a, c1, .4+v*.6), gr, (v-.55)*2.6); b.grid(sc, 6, 7, mat='skin', cfuv=cf); b.grid(lambda u, v, s=sc: s(1-u, v)-d*.012, 6, 7, mat='skin', cfuv=lambda u, v: mul(cf(u, v), .7))
    crown(b, .48)
def f9(b): # 黑: spikes, embers between them
    body(b, lambda p: p*.37, lambda c: hexc('#ff3b1a') if noise.noise(c*9)+.12 > .30 else hexc('#17151d'), mat='ember'); n = 92; g = PI*(3-math.sqrt(5))
    for i in range(n):
        z = 1-2*(i+.5)/n; r = math.sqrt(1-z*z); d = Vector((math.cos(g*i)*r, math.sin(g*i)*r, z)); 
        if z > .93: continue
        q = d.to_track_quat('Z', 'Y').to_euler(); b.lathe([(.082, 0), (.05, .055), (.018, .15), (0, .20)], d*.35, [math.degrees(x) for x in q], color='#26232f', mat='skin', seg=6, cf=lambda c: mix(hexc('#1a1822'), hexc('#8a86a8'), c.z*4.2-.1))
    crown(b, .40, c='#2b2830', leaf='#6d6a86')
def f10(b): # 金: cut like a gem
    bm = bmesh.new(); rows = [(0, -.50), (.27, -.36), (.45, -.10), (.45, .10), (.28, .34), (.0, .42)]; n = 10; V = []; 
    for j, (r, z) in enumerate(rows): V.append([bm.verts.new((0, 0, z))]*n if r == 0 else [bm.verts.new((r*math.cos((i+.5*(j % 2))/n*2*PI), r*math.sin((i+.5*(j % 2))/n*2*PI), z)) for i in range(n)])
    for j in range(len(rows)-1):
        for i in range(n):
            A, C = V[j], V[j+1]; i1 = (i+1) % n; tr = ((A[i], A[i1], C[i]), (A[i1], C[i1], C[i])) if j % 2 == 0 else ((A[i], A[i1], C[i1]), (A[i], C[i1], C[i]))
            for t in tr:
                if len(set(t)) == 3: bm.faces.new(t)
    bm.normal_update(); bmesh.ops.bevel(bm, geom=list(bm.edges), offset=.012, segments=1, affect='EDGES'); r = random.Random(3); b.put(bm, 'gold', '#ffc02a', smooth=False, cf=lambda c: mix(hexc('#e08a00'), hexc('#ffe27a'), .5+.9*c.z+.15*r.random())); crown(b, .40, c='#b87a1a', leaf='#ffe27a')
def f11(b): # 藍金: blue bound by gold spirals
    a, c1 = hexc('#0a1f8c'), hexc('#2f7dff'); R = lambda z: .47*math.sqrt(max(1-(z/.47)**2, 0))
    body(b, lambda p: p*.47, lambda c: mix(a, c1, .5+1.0*c.z+.3*noise.noise(c*7)))
    for k in range(3): b.tube([(math.cos(t*4.6+k*2*PI/3)*(R(z)+.008), math.sin(t*4.6+k*2*PI/3)*(R(z)+.008), z) for t in np.linspace(0, 1, 60) for z in (-.455+.91*t,)], [.012+.022*math.sin(PI*i/59) for i in range(60)], '#ffc84a', 'gold', seg=9)
    for i in range(9): z = -.33+.082*i; an = i*2.4; b.ball(.026, (math.cos(an)*R(z), math.sin(an)*R(z), z), color='#ffe9a6', mat='gold', sub=2)
    crown(b, .46, c='#c8922a', leaf='#ffd25a')
def f12(b): # 粉藍: soft puffs with a blush
    a, c1, pk = hexc('#4595e6'), hexc('#a6d4ff'), hexc('#ff9fca'); r = random.Random(12); n = 26; g = PI*(3-math.sqrt(5)); body(b, lambda p: p*.34, lambda c: a)
    for i in range(n):
        z = 1-2*(i+.5)/n; q = math.sqrt(1-z*z); d = Vector((math.cos(g*i)*q, math.sin(g*i)*q, z*.92)); R = r.uniform(.15, .20); h = pk if i % 6 == 1 else c1
        b.ball(1., d*.33, mat='skin', sub=3, fn=lambda p, R=R: p*R, cf=lambda c, h=h, d=d, R=R: mix(a, h, .55+c.dot(d)/R*.55))
    crown(b, .46, leaf='#bfe9d8')
def f13(b): # 全知之眼
    a, c1 = hexc('#0c3a44'), hexc('#1f8a86'); body(b, lambda p: Vector((p.x*.48, p.y*.42, p.z*.46)), lambda c: mix(a, c1, .5+.8*c.z)); fr = lambda x, z, k=0.: Vector((x, .47+k, z))
    tri = [Vector((math.cos(PI/2+i*2*PI/3)*.40, 0, math.sin(PI/2+i*2*PI/3)*.40-.04)) for i in range(3)]
    for i in range(3): p, q = tri[i], tri[(i+1) % 3]; b.tube([fr(*(p.lerp(q, t).xz)) for t in np.linspace(0, 1, 8)], .026, '#ffcf5a', 'gold', seg=10); b.ball(.040, fr(*p.xz), color='#ffe9a6', mat='gold', sub=3)
    # almond eye inside the triangle
    lid = lambda s: [(x, .072*(1-(x/.185)**2)*s-.075) for x in np.linspace(-.185, .185, 17)]
    for s in (1, -1): b.tube([fr(x, z, .020) for x, z in lid(s)], .013, '#ffe9a6', 'gold', seg=8)
    b.grid(lambda u, v: fr((u-.5)*.36, (.070*(1-((u-.5)*2)**2))*(1-2*v)-.075, .012), 24, 8, '#fbf7ea', 'vcol'); b.grid(lambda u, v: fr((.5-u)*.36, (.070*(1-((u-.5)*2)**2))*(1-2*v)-.075, .012), 24, 8, '#fbf7ea', 'vcol')
    b.ball(1, fr(0, -.075, .018), (.064, .018, .064), '#29f0d0', 'glow', sub=3); b.ball(1, fr(0, -.075, .030), (.030, .016, .034), '#04110f', 'vcol', sub=3); b.ball(.010, fr(.016, -.058, .046), color='#ffffff', mat='glow', sub=2)
    for i in range(9): an = PI*(i+.5)/9; d = Vector((math.cos(an), 0, math.sin(an))); p = d*(.50 if i % 2 else .47)+Vector((0, .05, .0)); q = d*(.66 if i % 2 else .76)+Vector((0, .05, 0)); b.tube([p, q], [.018, .004], '#ffcf5a', 'gold', seg=8)
    crown(b, .44, c='#b87a1a', leaf='#5fe0c8')
def f14(b): # DNA 螺旋線條
    n = 90; Rz = lambda t: .10+.36*math.sin(PI*t)**.75; at = lambda t, ph: Vector((math.cos(t*4*PI+ph)*Rz(t), math.sin(t*4*PI+ph)*Rz(t), -.52+1.04*t))
    for ph, c in ((0, '#00c8f5'), (PI, '#ff1fae')): b.tube([at(t, ph) for t in np.linspace(0, 1, n)], [.036+.018*math.sin(PI*i/(n-1)) for i in range(n)], c, 'neon', seg=12)
    cs = ('#ffe45a', '#7dff8a', '#ff8a4a', '#a98aff')
    for i in range(17): t = .05+.90*i/16; p, q = at(t, 0), at(t, PI); m = (p+q)*.5; b.tube([p, m], .017, cs[i % 4], 'skin', seg=8); b.tube([m, q], .017, cs[(i+2) % 4], 'skin', seg=8); b.ball(.028, m, color='#f4fbff', mat='vcol', sub=2)
    b.ball(.13, (0, 0, .50), color='#28e0ff', mat='skin', sub=3); b.ball(.11, (0, 0, -.52), color='#ff4fc3', mat='skin', sub=3); crown(b, .60, leaf='#9af0ff')
def f15(b): # 故障色: sliced and shifted, the shader keeps tearing it
    r = random.Random(15); pal = ('#ff2a6d', '#05d9e8', '#f5f5ff', '#1a1030', '#01ff89', '#d300c5', '#faff00'); H = 15
    for j in range(H):
        z0 = -.48+.96*j/H; z1 = z0+.96/H; zm = (z0+z1)/2; R = .49*math.sqrt(max(1-(zm/.50)**2, .03)); ox, oy = (r.uniform(-.13, .13), r.uniform(-.06, .06)) if r.random() < .55 else (0, 0); c = pal[r.randrange(7)] if r.random() < .75 else '#1a1030'; k = 22
        c0 = hexc(c); b.lathe([(0, z0), (R, z0), (R*1.0, z1-.004), (0, z1-.004)], (ox, oy, 0), mat='glitch', seg=k, cf=lambda q, c0=c0, j=j: c0 if (int((math.atan2(q.y, q.x)+PI)/(2*PI)*k+.5)*7+j*3) % 11 > 1 else hexc('#f5f5ff'))
    for i in range(16): d = Vector([r.gauss(0, 1) for _ in range(3)]).normalized()*r.uniform(.50, .66); s = r.uniform(.03, .085); b.box((s*r.uniform(1, 2.4), s, s*.7), d, color=pal[i % 7], mat='glitch', bevel=0)
    crown(b, .46, c='#1a1030', leaf='#01ff89')
if __name__ == '__main__':
    for k in ([int(x) for x in sys.argv[sys.argv.index('--')+1:]] or range(1, 16)):
        reset(); b = B('Fruit'); globals()['f%d' % k](b); finish('fruit%d' % k, b, floor=None, dist=.25, ang=60 if k not in (10, 15) else 25)

import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import *
W = '#d9ab78'
def barrel(b, loc, h=.72, r=.25, c='#c08a55'):
    pr = [(0, 0), (r*.84, 0), (r*.86, .02)]+[(r*(.86+.16*math.sin(math.pi*t)), h*t) for t in np.linspace(.05, .95, 9)]+[(r*.86, h-.02), (r*.8, h), (r*.78, h-.035), (0, h-.035)]
    b.lathe(pr, loc, color=c, mat='wood', seg=22)
    for t in (.1, .3, .7, .9): R = r*(.86+.16*math.sin(math.pi*t)); b.lathe([(R+.002, h*t-.018), (R+.009, h*t-.014), (R+.009, h*t+.014), (R+.002, h*t+.018)], loc, color='#4a4f55', mat='metal', seg=22)
def crate(b, loc, s=(.55, .42, .3), rz=0, c='#cfa06a'):
    xf = M(loc, (0, 0, rz)); x, y, h = s
    for i in range(3):
        z = h*(i+.5)/3
        for sd in (-1, 1): b.box((x, .018, h/3-.014), (0, sd*y/2, z), color=c, xf=xf, bevel=.005); b.box((.018, y-.02, h/3-.014), (sd*x/2, 0, z), color=c, xf=xf, bevel=.005)
    for sx in (-1, 1):
        for sy in (-1, 1): b.box((.035, .035, h+.01), (sx*(x/2-.02), sy*(y/2-.02), h/2), color='#a97a48', xf=xf, bevel=.004)
    b.box((x-.02, y-.02, .015), (0, 0, .02), color=c, xf=xf, bevel=.003)
def stall():
    reset(); b = B('Stall')
    for x in np.arange(-1.8, 1.81, .2): b.box((.185, 2.6, .05), (x, 0, .1), color='#b98a58', bevel=.008, jitter=.003)
    for y in (-1.1, 0, 1.1): b.box((3.7, .1, .08), (0, y, .04), color='#8f6a42')
    for x in (-1.72, 1.72):
        b.cyl(.055, 2.75, (x, 1.2, .1), color='#a87a4a', r2=.05); b.cyl(.055, 2.35, (x, -1.2, .1), color='#a87a4a', r2=.05)
    b.tube([(-1.95, 1.2, 2.78), (1.95, 1.2, 2.78)], .042, '#a87a4a', 'wood'); b.tube([(-1.95, -1.2, 2.38), (1.95, -1.2, 2.38)], .042, '#a87a4a', 'wood')
    # striped canvas awning, sagging, scalloped front
    red, cr = hexc('#c5452f'), hexc('#f5ead2')
    def aw(u, v):
        x = (u-.5)*4.1; y = 1.75-3.4*v; z = 2.86-.42*(v)-.02; sag = .10*math.sin(math.pi*min(1, max(0, (y+1.2)/2.4)))*(1+.25*math.cos(u*math.pi*5)); drop = max(0, (y-1.2)/.55)*.13+max(0, (-1.2-y)/.45)*.12
        return Vector((x, y, z-sag-drop))
    st = lambda u, v: red if int(u*10) % 2 == 0 else cr
    b.grid(lambda u, v: aw(1-u, v), 40, 22, cfuv=lambda u, v: st(1-u, v), uvs=(3, 3)); b.grid(lambda u, v: aw(u, v)-Vector((0, 0, .015)), 40, 22, cfuv=lambda u, v: mul(st(u, v), .75), uvs=(3, 3))
    for vv, sg in ((0, 1), (1, -1)):
        def val(u, w, vv=vv): p = aw(u, vv); d = .2*(.62+.38*abs(math.sin(u*math.pi*10))); return p+Vector((0, .02*sg, -d*w))
        b.grid(val if sg > 0 else (lambda u, w, val=val: val(1-u, w)), 80, 3, cfuv=st if sg > 0 else (lambda u, v: st(1-u, v))); b.grid((lambda u, w, val=val, sg=sg: val(1-u if sg > 0 else u, w)-Vector((0, .012*sg, 0))), 80, 3, cfuv=lambda u, v, sg=sg: mul(st(1-u if sg > 0 else u, v), .8))
    # counter
    for x in np.arange(-1.45, 1.46, .29): b.box((.27, .04, .82), (x, .92, .54), color='#4f8f9b', bevel=.008, jitter=.002)
    for z in (.3, .82): b.box((3.1, .03, .07), (0, .95, z), color='#a87a4a')
    for y in (.60, .76, .92): b.box((3.3, .155, .05), (0, y+.02, .985), color='#d9ab78', bevel=.012)
    for x in (-1.5, 1.5): b.box((.06, .5, .85), (x, .72, .54), color='#a87a4a')
    # goods on counter: brass diving helmet, fish crate, scale, lures
    hx, hy, hz = 1.05, .76, 1.01; br = '#c9913d'
    b.lathe([(0, 0), (.21, 0), (.215, .02), (.17, .05), (.15, .07)], (hx, hy, hz), color=br, mat='metal', seg=24); b.ball(.185, (hx, hy, hz+.22), (1, 1, 1.02), br, 'metal', sub=3); b.lathe([(.155, 0), (.17, .012), (.155, .024)], (hx, hy, hz+.065), color='#e0b25a', mat='metal', seg=24)
    for a, e in ((0, 0), (90, 0), (-90, 0)):
        d = Matrix.Rotation(math.radians(a), 3, 'Z')@Vector((0, 1, .08)).normalized(); q = Vector((hx, hy, hz+.23))+d*.155
        b.lathe([(.095, 0), (.10, .02), (.085, .045), (.07, .045), (.07, .02), (0, .02)], q, (-85, 0, a), color='#e0b25a', mat='metal', seg=20); b.lathe([(.069, .022), (0, .034)], q, (-85, 0, a), color='#2f5f6d', mat='metal', seg=16)
    b.lathe([(.0, 0), (.03, 0), (.035, .03), (.02, .05), (0, .055)], (hx, hy, hz+.40), color='#e0b25a', mat='metal', seg=12)
    crate(b, (-.95, .74, 1.01), (.62, .42, .16), 4); 
    for i in range(16): b.ball(.05, (-1.18+.15*(i % 4)+rnd.uniform(-.02, .02), .62+.075*(i//4), 1.09), (1.25, .62, .4), ('#7fa6b0', '#c96f5a', '#b9c7c4')[i % 3], 'metal', sub=2, rot=(0, 10, rnd.uniform(-20, 20)))
    b.box((.26, .2, .1), (-.46, .78, 1.06), color='#2f6d63', mat='vcol', bevel=.02, seg=3); b.cyl(.012, .26, (-.46, .78, 1.1), color='#c9ced0', mat='metal'); b.lathe([(0, 0), (.12, .012), (.15, .035), (.145, .037), (.11, .018), (0, .008)], (-.46, .78, 1.2), color='#d8b04a', mat='metal', seg=22); b.cyl(.075, .02, (-.18, .885, 1.27), (-90, 0, 0), color='#f5ead2', mat='vcol', seg=20); b.cyl(.085, .016, (-.18, .88, 1.27), (-90, 0, 0), color='#d8b04a', mat='metal', seg=20)
    for i, c in enumerate(('#d93f3a', '#f0c64a', '#2f8fa0', '#e8733a')): x = .28+.13*i; b.ball(.032, (x, .74, 1.045), color=c, sub=2); b.ball(.0325, (x, .74, 1.04), (1, 1, .75), '#f5f1e6', sub=2); b.cyl(.004, .05, (x, .74, 1.07), color='#2b333c', mat='vcol')
    # back wall shelves, nets, lifebuoy, sign
    for z in (.95, 1.55): b.box((3.3, .3, .04), (0, -1.05, z), color='#c99a63', bevel=.008)
    for x in (-1.6, 0, 1.6): b.box((.05, .3, 1.5), (x, -1.05, .85), color='#a87a4a')
    for i, x in enumerate((-1.3, -.95, -.6)): b.lathe([(0, 0), (.09, 0), (.1, .02), (.1, .17), (.07, .21), (.07, .24), (0, .24)], (x, -1.05, .97), color=('#5f9e92', '#c9863d', '#b7c6c4')[i], mat='metal', seg=16)
    crate(b, (.7, -1.05, .97), (.5, .26, .24)); crate(b, (-1.0, -1.05, 1.57), (.6, .26, .22))
    for i in range(3): b.cyl(.085, .52, (.45+.24*i, -1.08, 1.57), color=('#e6b23c', '#2f8fa0', '#e6b23c')[i], mat='vcol', r2=.085, bevel=.05, seg=16); b.cyl(.025, .06, (.45+.24*i, -1.08, 2.08), color='#c9ced0', mat='metal')
    lb = [(math.cos(a)*.24, 0, math.sin(a)*.24) for a in np.linspace(0, 2*math.pi, 33)[:-1]]; b.tube([Vector(p)+Vector((1.74, 1.27, 1.75)) for p in lb], .062, mat='vcol', seg=12, closed=True, cf=lambda c: hexc('#f5f1e6') if int((math.atan2(c.z-1.75, c.x-1.74)/math.pi*180+382.5)//45) % 2 else hexc('#d9603a'))
    b.box((1.7, .05, .46), (0, 1.86, 2.62), color='#8f5f36', bevel=.02); b.box((1.6, .02, .36), (0, 1.885, 2.62), color='#a9713f', bevel=.01); b.text('漁具・潛水', .31, (0, 1.9, 2.615), (90, 0, 180), '#fff1cf', .008)
    for x in (-.7, .7): b.tube([(x, 1.86, 2.84), (x, 1.72, 2.74)], .01, '#d9c69a', seg=6)
    for x in (-1.72, .0): b.lathe([(0, 0), (.06, 0), (.065, .02), (.05, .03), (.055, .15), (.03, .19), (0, .2)], (x+.0, 1.42, 2.12), color='#ffd98a', mat='glow', seg=14); b.lathe([(.07, .0), (.075, .015), (.07, .03)], (x, 1.42, 2.1), color='#3a3f45', mat='metal', seg=14); b.lathe([(.075, .16), (.05, .2), (.0, .225)], (x, 1.42, 2.12), color='#3a3f45', mat='metal', seg=14); b.tube([(x, 1.42, 2.33), (x, 1.42, 2.6)], .006, '#3a3f45', seg=5)
    barrel(b, (-2.15, .8, .0)); barrel(b, (-2.35, .25, 0), .6, .21); crate(b, (2.25, .7, 0), (.62, .5, .36), 12); crate(b, (2.28, .72, .37), (.5, .4, .28), -8); crate(b, (2.3, .0, 0), (.55, .45, .34), 30)
    finish('stall', b, dist=.8, ang=42)
def dock():
    reset(); b = B('Dock'); L = 16
    for y in np.arange(.12, L, .235):
        b.box((1.95+rnd.uniform(-.06, .06), .215, .05), (rnd.uniform(-.03, .03), y, 1.0), (0, 0, rnd.uniform(-1, 1)), color='#c99c6c', bevel=.012, jitter=.004)
    for x in (-.72, .72): b.box((.14, L, .16), (x, L/2, .895), color='#8f6a42')
    for i, y in enumerate(np.arange(.6, L+.1, 3.05)):
        for x in (-1.02, 1.02):
            h = 1.55 if i % 2 == 0 or y > L-2 else 1.1; b.cyl(.105, h+4.2, (x, y, -4.2), color='#9a7046', r2=.095, seg=14, rings=8)
            b.lathe([(.108, 0), (.118, .01), (.118, .07), (.108, .08)], (x, y, h-.22), color='#4a4f55', mat='metal', seg=14)
            if h > 1.3: b.lathe([(.112, 0), (.10, .03), (.03, .05), (0, .05)], (x, y, h-.01), color='#f1e7d0', mat='vcol', seg=14)
        b.box((2.3, .13, .15), (0, y, .78), color='#8f6a42')
    ys = [y for i, y in enumerate(np.arange(.6, L+.1, 3.05)) if i % 2 == 0 or y > L-2]
    for x in (-1.02, 1.02):
        for a, c in zip(ys, ys[1:]): b.tube([(x, a+(c-a)*t, 1.42-.30*math.sin(math.pi*t)) for t in np.linspace(0, 1, 12)], .022, '#d9c69a', 'cloth', seg=7)
    b.cyl(.08, .2, (.75, L-1.2, 1.02), color='#4a4f55', mat='metal', r2=.06); b.cyl(.11, .05, (.75, L-1.2, 1.2), color='#4a4f55', mat='metal')
    crate(b, (-.55, L-.8, 1.03), (.5, .4, .3), 14); barrel(b, (-.6, 2.4, 1.03), .6, .2)
    b.cyl(.05, 2.4, (1.02, L-.3, 1.), color='#9a7046', r2=.04); b.lathe([(0, 0), (.075, 0), (.08, .025), (.06, .04), (.065, .2), (.035, .25), (0, .26)], (1.02, L-.3+.28, 2.86), color='#ffd98a', mat='glow', seg=14); b.tube([(1.02, L-.3, 3.3), (1.02, L-.1, 3.36), (1.02, L-.02, 3.12)], .014, '#3a3f45', 'metal', seg=7); b.lathe([(.095, .2), (.06, .26), (0, .29)], (1.02, L-.02, 2.86), color='#3a3f45', mat='metal', seg=14)
    finish('dock', b, floor=None, dist=.7)
def campfire():
    reset(); b = B('Camp')
    for i in range(11): a = i/11*2*math.pi; b.rock(.14, (math.cos(a)*.52, math.sin(a)*.52, .05), (1, 1.1, .8), (0, 0, i*40), '#a69c90', 2, i+2)
    for i in range(6): a = i/6*2*math.pi; b.tube([(math.cos(a)*.36, math.sin(a)*.36, .05), (math.cos(a+2.8)*.10, math.sin(a+2.8)*.10, .24)], .045, '#6b4a30', 'wood', seg=9)
    for i in range(3): a = i/3*2*math.pi+.3; b.tube([(math.cos(a)*.82, math.sin(a)*.82, 0), (-math.cos(a)*.06, -math.sin(a)*.06, 1.52)], .026, '#8f6a42', 'wood', seg=8)
    b.tube([(math.cos(a)*.05, math.sin(a)*.05, 1.38+a*.006) for a in np.linspace(0, 18, 50)], .012, '#d9c69a', seg=6); b.tube([(0, 0, 1.38), (0, 0, .92)], .008, '#4a4f55', 'metal', seg=6)
    b.lathe([(0, .0), (.15, .01), (.22, .07), (.235, .16), (.21, .24), (.225, .255), (.225, .27), (.20, .27), (.19, .24), (.21, .15), (.19, .20), (0, .205)], (0, 0, .52), color='#3c4248', mat='metal', seg=26); b.lathe([(.198, .215), (0, .22)], (0, 0, .52), color='#d98a4a', mat='vcol', seg=20); b.tube([(math.cos(a)*.21, 0, .78+math.sin(a)*.16) for a in np.linspace(0, math.pi, 14)], .008, '#3c4248', 'metal', seg=6)
    for a in (35, 165, 280): x, y = math.cos(math.radians(a))*1.55, math.sin(math.radians(a))*1.55; b.tube([(x-math.sin(math.radians(a))*.5, y+math.cos(math.radians(a))*.5, .17), (x+math.sin(math.radians(a))*.5, y-math.cos(math.radians(a))*.5, .17)], .17, '#9a7046', 'wood', seg=14)
    finish('campfire', b, floor=0, dist=.5)
def lighthouse():
    reset(); b = B('Lighthouse'); H = 8.; w, r = hexc('#f4efe2'), hexc('#c9452f')
    pr = [(1.75, 0), (1.72, .28), (1.5, .32)]+[(1.42-.055*z, .32+z) for z in np.linspace(0, H-.6, 40)]
    b.lathe(pr, color='#ffffff', mat='vcol', seg=40, cf=lambda c: hexc('#a79a88') if c.z < .34 else (r if int((c.z-.3)/1.6) % 2 else w))
    t = H-.25; b.lathe([(.95, 0), (1.3, .12), (1.36, .16), (1.36, .24), (0, .24)], (0, 0, t), color='#3a4650', mat='vcol', seg=40)
    for i in range(16): a = i/16*2*math.pi; b.cyl(.018, .6, (math.cos(a)*1.28, math.sin(a)*1.28, t+.22), color='#3a4650', mat='metal', seg=6)
    for z in (.45, .82): b.tube([(math.cos(a)*1.28, math.sin(a)*1.28, t+z) for a in np.linspace(0, 2*math.pi, 41)[:-1]], .02, '#3a4650', 'metal', seg=6, closed=True)
    b.lathe([(.72, 0), (.72, .32), (.66, .34)], (0, 0, t+.24), color='#f4efe2', seg=24); b.lathe([(.62, .0), (.62, 1.05)], (0, 0, t+.56), color='#bfe6ea', mat='metal', seg=16); b.lathe([(0, .1), (.22, .14), (.3, .45), (.22, .78), (0, .82)], (0, 0, t+.62), color='#ffe2a0', mat='glow', seg=20)
    for i in range(8): a = i/8*2*math.pi; b.cyl(.03, 1.1, (math.cos(a)*.64, math.sin(a)*.64, t+.54), color='#3a4650', mat='metal', seg=6)
    b.lathe([(.9, 0), (.92, .06), (.72, .28), (.3, .62), (.08, .74), (.09, .84), (.05, .9), (.03, 1.3), (0, 1.32)], (0, 0, t+1.6), color='#c9452f', seg=32)
    b.box((.86, .16, 1.75), (0, 1.40, 1.1), color='#e9e2cf', mat='vcol', bevel=.03); b.box((.68, .1, 1.55), (0, 1.47, 1.02), color='#2f6d7a', bevel=.02); b.ball(.04, (.24, 1.54, 1.0), color='#d8b04a', mat='metal', sub=2)
    for z in (3.3, 5.2): R = 1.42-.055*z; b.box((.5, .14, .7), (0, R, z), color='#e9e2cf', mat='vcol', bevel=.03); b.box((.36, .1, .56), (0, R+.045, z), color='#4a7f8c', mat='metal', bevel=.02)
    for i in range(3): b.box((1.3-.0*i, .34, .14), (0, 1.75+.3*(2-i), .07+.13*i-.0), color='#b9ad9a', mat='rock', bevel=.02)
    finish('lighthouse', b, dist=1.6, ang=35)
def misc():
    reset(); b = B('Buoy'); b.lathe([(0, -.7), (.18, -.65), (.55, -.25), (.62, 0), (.6, .16), (.5, .24), (.2, .28), (.12, 1.3), (0, 1.32)], color='#d9402f', seg=28, cf=lambda c: hexc('#f4efe2') if .02 < c.z < .2 or .75 < c.z < 1.05 else hexc('#d9402f'))
    for i in range(4): a = i/4*2*math.pi; b.tube([(math.cos(a)*.5, math.sin(a)*.5, .22), (math.cos(a)*.12, math.sin(a)*.12, 1.3)], .022, '#3a4650', 'metal', seg=6)
    b.lathe([(.07, 0), (.09, .02), (.09, .14), (.04, .2), (0, .2)], (0, 0, 1.32), color='#ff5a4a', mat='glow', seg=14); finish('buoy', b, floor=None, dist=.6)
    reset(); b = B('Bobber'); b.ball(.05, color='#ffffff', sub=3, cf=lambda c: hexc('#e8402f') if c.z > .003 else hexc('#fbf7ec')); b.cyl(.006, .075, (0, 0, .045), color='#23282c', mat='vcol'); b.ball(.011, (0, 0, .125), color='#ffcf3a', mat='vcol', sub=2); b.cyl(.005, .03, (0, 0, -.075), color='#23282c', mat='vcol'); finish('bobber', b, floor=None, dist=.05)
    reset(); b = B('Gull'); b.ball(1, (0, 0, 0), (.085, .27, .08), '#f7f6f1', sub=3, fn=lambda v: Vector((v.x*(1-.55*max(0, -v.y)**1.5), v.y, v.z*(1-.4*max(0, -v.y))+.12*max(0, v.y)))); b.ball(.062, (0, .27, .05), (1, 1.15, 1), '#f7f6f1', sub=3); b.lathe([(.02, 0), (.017, .05), (.0, .085)], (0, .325, .045), (-98, 0, 0), color='#f0a63a', seg=8); [b.ball(.010, (sx*.047, .3, .065), color='#1c1c20', sub=1) for sx in (-1, 1)]
    b.grid(lambda u, v: Vector(((u-.5)*.17*(1+v*.5), -.22-.17*v, .005)), 4, 3, '#eceae2', 'vcol'); b.grid(lambda u, v: Vector(((.5-u)*.17*(1+v*.5), -.22-.17*v, .0)), 4, 3, '#dfe0dc', 'vcol')
    for sx in (-1, 1):
        def wing(u, v, sx=sx, o=0.): s = u; ch = .17*(1-s**2.2*.86); y = .10+.05*math.sin(s*2.6)-.13*s*s-ch*v; return Vector((sx*(.05+.62*s), y, .03+.03*math.sin(v*math.pi)*(1-s)+o))
        cf = lambda u, v: hexc('#23262c') if u > .84 else (hexc('#a9b4bd') if v < .8 else hexc('#f4f3ee'))
        b.grid((lambda u, v, w=wing: w(1-u, v)) if sx > 0 else wing, 14, 4, mat='vcol', cfuv=(lambda u, v: cf(1-u, v)) if sx > 0 else cf); b.grid(wing if sx > 0 else (lambda u, v, w=wing: w(1-u, v)), 14, 4, mat='vcol', cfuv=(lambda u, v: mul(hexc('#eef0f0'), .95) if u < .84 else hexc('#23262c')) if sx > 0 else (lambda u, v: hexc('#eef0f0') if 1-u < .84 else hexc('#23262c')))
    finish('gull', b, floor=None, dist=.2, ang=60)
    reset(); b = B('Shells')
    for i in range(9):
        a = i*2.4; R = .15+.09*i; x, y = math.cos(a)*R, math.sin(a)*R; c = ('#f3d9c4', '#e8a78f', '#f7efe2', '#d99a7a')[i % 4]
        if i % 3 == 0:  # starfish
            for k in range(5): q = k/5*2*math.pi+i; b.tube([(x, y, .018), (x+math.cos(q)*.05, y+math.sin(q)*.05, .015), (x+math.cos(q)*.095, y+math.sin(q)*.095, .006)], [.024, .017, .005], '#e07a4a', seg=8)
        else: b.grid(lambda u, v, x=x, y=y, i=i: Vector((x+math.cos((u-.5)*2.4+i)*v*.06*(1+.05*math.cos(u*40)), y+math.sin((u-.5)*2.4+i)*v*.06, .006+.026*math.sin(v*math.pi*.8))), 20, 5, c, 'vcol'); b.grid(lambda u, v, x=x, y=y, i=i: Vector((x+math.cos((.5-u)*2.4+i)*v*.06*(1+.05*math.cos(u*40)), y+math.sin((.5-u)*2.4+i)*v*.06, .004+.024*math.sin(v*math.pi*.8))), 20, 5, c, 'vcol')
    finish('shells', b, floor=0, dist=.05, ang=60)
def mask():
    reset(); b = B('Mask'); rr = lambda a, k=1.: Vector((math.copysign(abs(math.cos(a))**.62, math.cos(a))*.115*k, 0, math.copysign(abs(math.sin(a))**.7, math.sin(a))*.068*k))
    A = np.linspace(0, 2*math.pi, 49)[:-1]; b.tube([rr(a)+Vector((0, .02, 0)) for a in A], .013, '#1f7f8f', 'vcol', seg=10, closed=True); b.tube([rr(a, .95)+Vector((0, .034, 0)) for a in A], .006, '#f0c64a', 'metal', seg=8, closed=True)
    b.grid(lambda u, v: rr(2*math.pi*u, 1.0+.12*v)+Vector((0, .015-.055*v, 0)), 48, 4, '#15323c', 'cloth'); b.grid(lambda u, v: rr(2*math.pi*(1-u), 1.0+.12*v)+Vector((0, .013-.055*v, 0)), 48, 4, '#15323c', 'cloth')
    b.grid(lambda u, v: rr(2*math.pi*u, max(v, .001)*.95)+Vector((0, .03+.006*(1-v*v), 0)), 48, 6, '#7fd0dc', 'metal'); b.ball(.03, (0, .03, -.045), (.8, .7, 1), '#1f7f8f')
    b.tube([Vector((math.cos(a)*.125, -.02+math.sin(a)*-.12, 0)) for a in np.linspace(.0, math.pi, 20)], .010, '#15323c', 'cloth', seg=8); b.tube([(.15, -.01, -.06), (.155, -.01, .0), (.155, -.015, .12), (.15, -.02, .26)], .012, '#f0c64a', 'vcol', seg=10); b.tube([(.15, -.01, -.06), (.12, .0, -.09), (.08, .02, -.088)], .012, '#15323c', 'vcol', seg=10); b.cyl(.0135, .05, (.151, -.019, .22), color='#e8402f', mat='vcol')
    finish('mask', b, floor=None, dist=.08, ang=50)
def altar():  # 渡劫臺: the 魚環 of the design sheet carved into a round terrace, four bent stone fins with lightning rods
    reset(); b = B('Altar'); c = '#c3bbae'; d = '#9d9488'; P = math.pi
    b.lathe([(0, -1.6), (3.3, -1.6), (3.25, -.25), (3.12, .02), (3.04, .10), (2.96, .13), (2.62, .14), (2.58, .24), (2.50, .29), (0, .30)], color=c, mat='rock', seg=56)
    for i in range(28): a = i/28*2*P; b.box((.03, .34, .02), (math.cos(a)*2.79, math.sin(a)*2.79, .135), (0, 0, math.degrees(a)-90), color=d, mat='rock', bevel=.004)
    circ = lambda R, z=.302, n=72: [(math.cos(i/n*2*P)*R, math.sin(i/n*2*P)*R, z) for i in range(n)]
    for R, w in ((1.42, .022), (1.78, .018), (.50, .014)): b.tube(circ(R), w, '#7feaff', 'glow', seg=6, closed=True)
    n = 88; b.tube([(math.cos(i/n*2*P)*(1.46 if i % 2 else 1.72), math.sin(i/n*2*P)*(1.46 if i % 2 else 1.72), .302) for i in range(n)], .011, '#7feaff', 'glow', seg=5, closed=True)
    for q in range(4):
        a = q*P/2; e, s = Vector((math.cos(a), math.sin(a), 0)), Vector((-math.sin(a), math.cos(a), 0))
        for k, L, W in ((0, .60, .15), (.10, .34, .07)): b.tube([e*(1.82+k+L*t)+s*(W*sg*math.sin(P*t)**.8*(1-t*.35))+Vector((0, 0, .302)) for sg, T in ((1, np.linspace(0, 1, 12)), (-1, np.linspace(1, 0, 12)[1:-1])) for t in T], .013, '#7feaff', 'glow', seg=5, closed=True)
        for i in range(6): t = P/2*(i+.5)/6+a; b.tube([(math.cos(t)*.62, math.sin(t)*.62, .302), (math.cos(t+.10)*1.28, math.sin(t+.10)*1.28, .302)], [.012, .005], '#7feaff', 'glow', seg=5)
        # fin pillar on the diagonal
        a += P/4; e, s = Vector((math.cos(a), math.sin(a), 0)), Vector((-math.sin(a), math.cos(a), 0)); at = lambda t: e*(2.98+.30*math.sin(t*P*.8)-.52*t*t)+Vector((0, 0, 3.7*t-.4))
        def fin(u, v, at=at, e=e, s=s):
            w = u*2*P; A = .34*(1-v)**.62+.05; C = .20*(1-v)**.55+.045; x, y = math.cos(w), math.sin(w); x = math.copysign(abs(x)**.7, x); y = math.copysign(abs(y)**.8, y); return at(v)+e*(x*A)+s*(y*C)
        b.grid(fin, 18, 22, c, 'rock', uvs=(2, 4)); 
        for v in (.20, .52, .80): b.tube([fin(i/18, v)+(fin(i/18, v)-at(v)).normalized()*.014 for i in range(18)], .024, '#b9823a', 'metal', seg=7, closed=True)
        tip = at(1.); b.tube([tip-Vector((0, 0, .12)), tip+Vector((0, 0, .30)), tip+Vector((0, 0, .95))], [.045, .024, .006], '#d99a4a', 'metal', seg=8); b.ball(.062, tip+Vector((0, 0, .30)), color='#e8b25a', mat='metal', sub=3)
        for v in (.30, .40, .62, .70): p = fin(.5, v); q = (p-at(v)).normalized(); b.ball(1, p+q*.004, (.034, .034, .075), '#7feaff', 'glow', sub=2)
        for k in (-1, 1): f = e*(3.0)+s*(.52*k)+Vector((0, 0, -.05)); b.rock(.24, f, (1, .9, .7), (0, 0, q.x*90+k*40), d, 3, int(a*10)+k)
    finish('altar', b, floor=None, dist=.8, ang=40)
    reset(); b = B('Step'); b.box((1.25, .44, .26), (0, 0, -.06), color='#c3bbae', mat='rock', bevel=.035, seg=2, cuts=5, jitter=.012); finish('step', b, floor=-.06, dist=.3, ang=40)
    reset(); b = B('Lamp'); b.box((.42, .42, .12), (0, 0, .04), color=c, mat='rock', bevel=.03); b.lathe([(.14, .08), (.10, .16), (.085, .62), (.12, .70), (.17, .74), (.17, .78), (0, .78)], color=c, mat='rock', seg=10); b.lathe([(0, .78), (.105, .78), (.12, .84), (.12, 1.0), (.10, 1.06), (0, 1.06)], color='#8ff0ff', mat='glow', seg=8)
    for i in range(4): a = i/4*2*P+P/4; b.box((.04, .04, .30), (math.cos(a)*.145, math.sin(a)*.145, .92), (0, 0, 45+90*i), color=d, mat='rock', bevel=.006)
    b.lathe([(0, 1.05), (.27, 1.05), (.29, 1.09), (.17, 1.20), (.05, 1.28), (.045, 1.34), (0, 1.38)], color=c, mat='rock', seg=8); finish('stone_lamp', b, floor=0, dist=.4, ang=35)
{'mask': mask, 'altar': altar, 'stall': stall, 'dock': dock, 'campfire': campfire, 'lighthouse': lighthouse, 'misc': misc}[sys.argv[-1]]()

"""Update 1.6.0 (設計稿/IMG_7820.jpeg and IMG_7821.jpeg): organs and jars, goods of 海上商人, the boat of the merchant, coffin and fifth chest, bells and graves of 沉鐘海溝, and 壽司店 in six steps. Front = +Y. Borrows the helpers of m_140.py."""
import sys, os; H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, H)
exec(compile(open(f'{H}/m_140.py').read().rsplit("\nif __name__ ==", 1)[0], 'm_140.py', 'exec'))
def star(b, x, y, z, r, c='#ffcf3a', mat='gold', xf=None): poly(b, [(math.cos(P/2+P*k/5)*r*(1 if k % 2 == 0 else .45), math.sin(P/2+P*k/5)*r*(1 if k % 2 == 0 else .45)) for k in range(10)], .05, (xf or Matrix())@M((x, y, z)), c, mat)
def spiral(n, r0, r1, h, turns, k=1.): return [Vector((math.cos(2*P*turns*i/(n-1))*(r0+(r1-r0)*(i/(n-1))**k), math.sin(2*P*turns*i/(n-1))*(r0+(r1-r0)*(i/(n-1))**k), h*(i/(n-1))**1.2)) for i in range(n)]
# ---- organs
def cochlea():
    reset(); b = B('Cochlea'); n = 64; c = '#d9a99a'; f = lambda co: tuple(Vector(hexc('#e8c4b4')).lerp(Vector(hexc('#9c4038')), max(0, min(1, .5+.5*noise.noise(co*9)-.1))))
    pts = spiral(n, .40, .03, .40, 2.7, .85); b.tube(pts, [.150-.115*(i/(n-1)) for i in range(n)], c, 'wet', seg=14, cf=f)
    for i in range(0, n-3, 3): p = pts[i]; r = .150-.115*(i/(n-1)); b.ball(r*.30, p+Vector((math.cos(2*P*2.7*i/(n-1)), math.sin(2*P*2.7*i/(n-1)), .25)).normalized()*r*.86, (1, 1, .7), '#b8584c', 'wet', sub=1)
    b.ball(.17, (.46, -.10, -.02), (1.1, 1, .9), '#dcae9e', 'wet', sub=3, cf=f)
    for rot in ((0, 0, 0), (90, 0, 20), (0, 90, 40)): # the three little arches
        xf = M((.62, -.16, .08), rot); b.tube([xf@Vector((math.cos(a)*.20, math.sin(a)*.20, 0)) for a in np.linspace(-.5, P+.5, 15)], .036, '#e0b6a6', 'wet', seg=8)
    b.tube([(.40, -.14, -.05), (.34, -.36, -.12), (.44, -.56, -.14), (.36, -.74, -.22)], [.055, .045, .035, .012], '#e6dca8', 'wet', seg=8); [b.tube([(.37, -.30, -.10), (.28-.05*k, -.48, -.10+.05*k), (.22-.09*k, -.62, -.16+.08*k)], [.02, .014, .005], '#8c1a1c', 'wet', seg=6) for k in range(3)]
    finish('junk_cochlea', b, floor=None, dist=.25, ang=60)
def ossicle():
    reset(); b = B('Ossicle'); c = '#ece0c8'; f = lambda co: tuple(Vector(hexc('#f2e8d2')).lerp(Vector(hexc('#b87a5e')), max(0, min(.8, .35+.9*noise.noise(co*6)))))
    b.ball(.135, (-.34, 0, .34), (1, .85, 1.1), c, 'wet', sub=3, cf=f); b.tube([(-.36, 0, .28), (-.42, .01, .08), (-.46, .03, -.14), (-.44, .05, -.38), (-.40, .07, -.56)], [.075, .060, .050, .038, .018], c, 'wet', seg=12, cf=f); b.tube([(-.40, 0, .12), (-.52, -.08, .16), (-.60, -.14, .14)], [.035, .024, .008], c, 'wet', seg=8, cf=f) # hammer
    b.ball(.125, (-.10, .02, .30), (1.15, .9, .95), c, 'wet', sub=3, cf=f); b.tube([(-.06, .02, .28), (.10, .03, .30), (.26, .03, .30)], [.08, .05, .016], c, 'wet', seg=10, cf=f); b.tube([(-.06, .02, .24), (.02, .04, .04), (.10, .05, -.16), (.20, .05, -.22)], [.075, .050, .034, .030], c, 'wet', seg=10, cf=f) # anvil
    b.ball(.045, (.24, .05, -.22), color=c, mat='wet', sub=2, cf=f); [b.tube([(.26, .05, -.22), (.38, .05+s*.10, -.20), (.50, .05+s*.10, -.21), (.58, .05+s*.05, -.22)], [.030, .024, .022, .026], c, 'wet', seg=8, cf=f) for s in (-1, 1)]; b.ball(.16, (.60, .05, -.22), (.18, 1, .55), c, 'wet', sub=3, cf=f) # stirrup
    for k in range(7): a = k*.9; b.tube([(-.34+.08*math.cos(a), .10*math.sin(a), .42), (-.20+.1*k/7, .14*math.sin(a+1), .46-.05*k), (-.04+.1*k, .11*math.sin(a+2), .24-.07*k)], [.010, .008, .003], '#9c2420', 'wet', seg=5)
    finish('junk_ossicle', b, floor=None, dist=.25, ang=60)
# ---- goods
def jar():
    reset(); b = B('Jar'); b.lathe([(0, .03), (.27, .03), (.285, .06), (.285, .60), (0, .60)], color='#c9d84a', mat='neon', seg=32, cf=lambda c: tuple(Vector(hexc('#5f7a1e')).lerp(Vector(hexc('#d9e66a')), c.z/.6))); b.lathe([(0, 0), (.30, 0), (.335, .03), (.335, .62), (.30, .70), (.25, .74), (.25, .80)], color='#e8f4e0', mat='glass', seg=36)
    b.lathe([(0, .78), (.29, .78), (.30, .80), (.30, .88), (.28, .90), (.06, .905), (.05, .96), (0, .97)], color='#8a7a4a', mat='metal', seg=36); [b.box((.012, .03, .09), (math.cos(a)*.302, math.sin(a)*.302, .84), (0, 0, math.degrees(a)+90), color='#6f6238', mat='metal', bevel=0) for a in np.linspace(0, 2*P, 25)[:-1]]
    b.lathe([(.338, .16), (.342, .17), (.342, .45), (.338, .46)], color='#f2ead2', mat='cloth', seg=36, cf=lambda c: hexc('#f2ead2') if c.y > -.05 else hexc('#efe4c4')); front(b, '福馬林', .22, 0, .345, .34, '#8c2a22', .008, 'vcol'); front(b, '封存罐', .15, 0, .345, .215, '#33383e', .008, 'vcol'); b.ball(.05, (.17, .30, .45), color='#8c2a22', mat='vcol', sub=1)
    finish('g_jar', b, floor=0, dist=.3, ang=40)
def charm():
    reset(); b = B('Charm'); w, h = .46, 1.06; b.grid(lambda u, v: Vector(((.5-u)*w, .05*math.sin(v*5+.4), (v-.5)*h)), 10, 22, '#f0cf5a', 'cloth', cfuv=lambda u, v: hexc('#b8862a') if min(u, 1-u) < .05 or min(v, 1-v) < .02 else hexc('#f0cf5a')); b.grid(lambda u, v: Vector(((u-.5)*w, .05*math.sin(v*5+.4)-.006, (v-.5)*h)), 10, 22, '#d9b548', 'cloth')
    y = lambda z: .05*math.sin((z/h+.5)*5+.4)+.012; ink = lambda pts, r=.016: b.tube([(x, y(z), z) for x, z in pts], r, '#c8201c', 'glow', seg=6)
    ink([(-.15, .44), (.15, .44)]); ink([(-.12, .39), (0, .47), (.12, .39)], .012); ink([(math.cos(a)*.11, .24+math.sin(a)*.11) for a in np.linspace(0, 2*P, 21)]); ink([(-.05, .24), (.05, .24)], .012); ink([(0, .13), (0, -.02)])
    ink([(.15*math.sin(t*11)*(1-.25*t), -.04-.34*t) for t in np.linspace(0, 1, 34)], .013); ink([(-.13, -.44), (.13, -.44)], .014); ink([(0, -.38), (0, -.50)], .012); [ink([(s*.17, .10), (s*.17, -.34)], .008) for s in (-1, 1)]
    finish('g_charm', b, floor=None, dist=.2, ang=60)
def tonic():
    reset(); b = B('Tonic'); b.lathe([(0, .02), (.24, .02), (.30, .10), (.31, .22), (.26, .34), (.13, .42), (.10, .46), (0, .46)], color='#3fd0ff', mat='glow', seg=30, cf=lambda c: tuple(Vector(hexc('#1f5fd9')).lerp(Vector(hexc('#6ff0ff')), min(1, c.z/.42)))); b.lathe([(0, 0), (.26, 0), (.335, .09), (.345, .22), (.29, .36), (.14, .46), (.115, .52), (.115, .68)], color='#dff6ff', mat='glass', seg=34); b.lathe([(.11, .64), (.15, .645), (.155, .68), (.15, .71), (.11, .715)], color='#e8b25a', mat='gold', seg=24); b.lathe([(0, .66), (.10, .66), (.12, .80), (.10, .84), (0, .85)], color='#9c6a3f', mat='cloth', seg=18)
    [b.tube([(math.cos(a)*r, math.sin(a)*r, z) for a in np.linspace(0, 2*P, 31)[:-1]], .014, '#e8b25a', 'gold', seg=6, closed=True) for r, z in ((.346, .20), (.145, .47))]; b.lathe([(0, 0), (.17, 0), (.18, .01), (.17, .025), (0, .03)], (0, .335, .21), (-82, 0, 0), color='#e8b25a', mat='gold', seg=28); front(b, '×2', .30, 0, .372, .21, '#7a1f1a', .012, 'vcol')
    finish('g_tonic', b, floor=0, dist=.25, ang=45)
def belt():
    reset(); b = B('Belt'); R = .46; n = 44
    b.grid(lambda u, v: Vector((math.cos(2*P*u)*R, math.sin(2*P*u)*R*.82, (v-.5)*.17)), n, 2, '#6f4426', 'cloth'); b.grid(lambda u, v: Vector((math.cos(-2*P*u)*(R-.03), math.sin(-2*P*u)*(R-.03)*.82, (v-.5)*.17)), n, 2, '#4f2f1a', 'cloth'); [b.tube([(math.cos(a)*(R-.015), math.sin(a)*(R-.015)*.82, z) for a in np.linspace(0, 2*P, n+1)[:-1]], .020, '#8f5c34', 'cloth', seg=6, closed=True) for z in (-.085, .085)]
    for a in np.linspace(0, 2*P, 11)[:-1]: b.ball(.016, (math.cos(a)*(R+.006), math.sin(a)*(R+.006)*.82, 0), color='#e8b25a', mat='gold', sub=1)
    b.lathe([(0, 0), (.15, 0), (.16, .02), (.14, .045), (0, .05)], (0, R*.82-.005, 0), (-90, 0, 0), color='#e8b25a', mat='gold', seg=30); ring_mark(b, M((0, R*.82+.075, 0)), .20, 'neon', '#ffd04a'); front(b, '+1', .22, 0, R*.82+.055, 0, '#7a1f1a', .012, 'vcol'); [b.tube([(s*.25, R*.72, -.06), (s*.25, R*.74, -.20)], .012, '#33383e', 'metal', seg=6) for s in (-1, 1)]; [b.tube([(s*.25+math.cos(a)*.07, R*.74, -.27+math.sin(a)*.07) for a in np.linspace(0, 2*P, 19)[:-1]], .014, c, 'neon', seg=6, closed=True) for s, c in ((-1, '#8a62ff'), (1, '#ff4a3a'))]
    finish('g_belt', b, floor=None, dist=.25, ang=40)
def safe():
    reset(); b = B('Safe'); k = '#3f5560'; k2 = '#2a3a44'; g = '#d9a93a'; b.box((.96, .82, .96), (0, 0, .58), color=k, mat='metal', bevel=.05, seg=3); b.box((.80, .05, .80), (0, .415, .58), color=k2, mat='metal', bevel=.03, seg=2); b.box((.70, .05, .70), (0, .435, .58), color=k, mat='metal', bevel=.03, seg=2)
    for x in (-.38, .38):
        for y in (-.30, .30): b.cyl(.06, .12, (x, y, 0), color=k2, mat='metal', seg=12)
    b.lathe([(0, 0), (.15, 0), (.155, .02), (.12, .05), (.05, .06), (.05, .10), (0, .105)], (.0, .46, .66), (-90, 0, 0), color='#e6ecee', mat='metal', seg=36); [b.box((.010, .012, .030), (math.sin(a)*.132, .492, .66+math.cos(a)*.132), (0, math.degrees(a), 0), color='#1d2023', mat='vcol', bevel=0) for a in np.linspace(0, 2*P, 21)[:-1]]
    b.lathe([(0, 0), (.05, 0), (.05, .07), (0, .08)], (.0, .46, .40), (-90, 0, 0), color=g, mat='gold', seg=18); [b.tube([(0, .53, .40), (math.sin(a)*.15, .54, .40+math.cos(a)*.15)], [.020, .016], g, 'gold', seg=8) for a in (0, 2.094, 4.189)]; [b.ball(.028, (math.sin(a)*.15, .54, .40+math.cos(a)*.15), color=g, mat='gold', sub=2) for a in (0, 2.094, 4.189)]
    [b.cyl(.035, .16, (-.44, .40, z), color=g, mat='gold', seg=12) for z in (.28, .74)]; [b.ball(.018, (sx*.31, .465, .58+sz*.31), color=g, mat='gold', sub=1) for sx in (-1, 1) for sz in (-1, 1)]; ring_mark(b, M((.24, .47, .84)), .07)
    finish('g_safe', b, floor=0, dist=.35, ang=38)
# ---- the boat of 海上商人 (waterline at z = 0) and the plate of 壽司
def seashop():
    reset(); b = B('Boat'); k = '#4b3a30'; k2 = '#6a4d38'; L = 7.4; P_ = mb.hull(b, L, 2.9, .70, .85, 7, lambda q: {-1: '#8f2f2a', -2: k, 0: '#2b2320', 1: '#2b2320', 2: k, 3: k2, 4: k, 5: k2, 6: '#5a2420'}[q], inner='#6a5240', th=.07, vee=.12); mb.deck(b, P_, L, -.18, '#7a5c42', 30, .90)
    for x in (-1.1, 1.1): # canopy on crooked poles
        for y, h in ((-2.4, 2.3), (-.2, 2.55), (1.7, 2.25)): b.tube([(x, y, -.15), (x*1.02, y+.03, h*.5), (x*.98, y, h)], .05, '#8a6a4a', 'wood', seg=8)
    def cv(u, v): x = (u-.5)*2.9; y = -2.75+4.9*v; z = 2.66-.45*abs(u-.5)*2-.10*math.sin(v*P*2)*math.cos(u*6)-.10*math.cos(v*P)**2; return Vector((x, y, z))
    st = lambda u, v: hexc(('#5a1f24', '#3a3040')[int(v*9) % 2]); b.grid(lambda u, v: cv(1-u, v), 16, 26, '#5a1f24', 'cloth', cfuv=st); b.grid(lambda u, v: cv(u, v)-Vector((0, 0, .02)), 16, 26, '#2a1a22', 'cloth'); [b.tube([cv(u, v) for v in np.linspace(0, 1, 15)], .03, '#8a6a4a', 'wood', seg=6) for u in (0, .5, 1)]
    for s in (-1, 1): # counters along both rails, full of jars
        b.box((.55, 3.3, .07), (s*1.02, -.35, .66), color='#8f6a42', bevel=.015, seg=1); b.box((.45, 3.2, .74), (s*1.04, -.35, .27), color=k2, bevel=.015, seg=1); b.grid(lambda u, v, s=s: Vector((s*1.31, -2.0+3.3*(u if s > 0 else 1-u), .68-.42*v*(1+.12*math.sin(u*40)))), 24, 3, '#7a2a2a', 'cloth', two=True)
        for i in range(6):
            y = -1.75+.55*i; r = (.13, .10, .15, .11, .14, .10)[i]; h = (.34, .24, .40, .28, .30, .36)[i]; c = ('#b8c83a', '#7fd0a0', '#d98a3a')[i % 3]; b.lathe([(0, .01), (r*.86, .01), (r*.88, h*.8), (0, h*.8)], (s*1.0, y, .70), color=c, mat='neon', seg=16); b.lathe([(0, 0), (r, 0), (r, h*.9), (r*.7, h), (r*.7, h+.02)], (s*1.0, y, .70), color='#e8f4e0', mat='glass', seg=18); b.lathe([(0, h), (r*.8, h), (r*.8, h+.05), (0, h+.06)], (s*1.0, y, .70), color='#6f6238', mat='metal', seg=16)
            if i % 2 == 0: b.ball(r*.48, (s*1.0, y+.01, .70+h*.42), color='#efe2d2', mat='wet', sub=2); b.ball(r*.24, (s*(1.0+r*.36), y+.01, .70+h*.42), (.5, 1, 1), '#2c5560', 'wet', sub=2); b.ball(r*.12, (s*(1.0+r*.46), y+.01, .70+h*.42), (.5, 1, 1), '#050608', 'wet', sub=1)
    for x, y, z in ((-1.25, 1.75, 2.1), (1.25, 1.75, 2.1), (-1.25, -2.45, 2.15), (1.25, -2.45, 2.15), (0, 1.95, 2.35)): hang(b, x, y, z+.1, .22)
    b.tube([(0, 2.5, -.1), (0, 2.45, 3.6)], [.07, .04], '#8a6a4a', 'wood', seg=8); b.box((.86, .03, 1.25), (.50, 2.45, 2.85), color='#8f2f2a', mat='cloth', bevel=.005, seg=1); front(b, '商', 1.0, .50, 2.475, 2.88, '#ffd98a', .015, 'gold'); b.text('商', 1.0, (.50, 2.425, 2.88), (90, 0, 0), '#ffd98a', .015, 'gold')
    b.lathe([(0, 0), (.10, .03), (.16, .16), (.10, .30), (0, .33)], (0, 3.25, .75), color='#8affb0', mat='glow', seg=14); b.tube([(0, 2.9, .5), (0, 3.25, 1.35), (0, 3.25, 1.08)], .022, '#33383e', 'metal', seg=6); mb.crates(b, [(.45, -2.9, 8), (-.5, -2.85, -6)], -.16, ('#6a4d38', '#4f6a5a')); mb.rope_coil(b, (.0, 2.95, -.02))
    [b.tube([P_(t, s)+Vector((s*.03, 0, -.10)), P_(t, s)+Vector((s*.10, 0, -.55)), P_(t, s)+Vector((s*.02, .05, -.95))], [.03, .04, .01], '#3f5a34', 'cloth', seg=5) for t in (.2, .45, .62, .8) for s in (-1, 1)]; finish('seashop', b, dist=.9, ang=42)
def sushi_plate():
    reset(); b = B('Plate'); b.lathe([(0, 0), (.34, 0), (.36, .02), (.56, .05), (.575, .07), (.55, .08), (.34, .045), (0, .04)], color='#1d3f58', mat='metal', seg=44, cf=lambda c: hexc('#1d3f58') if math.hypot(c.x, c.y) < .47 else hexc('#d9a93a')); t = B('Top')
    for i, (x, y, r) in enumerate(((-.26, .02, 12), (.02, -.02, 8), (.28, .02, 4))):
        xf = M((x, y, .045), (0, 0, r)); b.ball(1, (0, 0, .07), (.095, .19, .075), '#fbf7ec', 'cloth', sub=3, xf=xf, fn=lambda v: v*(1+.05*noise.noise(v*9))); [b.ball(.018, (rnd.uniform(-.07, .07), rnd.uniform(-.17, .17), .05+rnd.uniform(0, .05)), (1, 1.6, 1), '#ffffff', 'cloth', sub=1, xf=xf) for _ in range(14)]
        t.grid(lambda u, v: xf@Vector(((.5-u)*.235*(1-.25*(2*v-1)**4), (v-.5)*.50, .150-.055*abs(2*u-1)**2.2-.045*abs(2*v-1)**3+.008*math.sin(v*26+u*6))), 9, 20, '#ffffff', 'wet', cfuv=lambda u, v: mul((1, 1, 1), .72+.28*(.5+.5*math.sin(v*30+u*9)))); t.grid(lambda u, v: xf@Vector(((u-.5)*.235*(1-.25*(2*v-1)**4), (v-.5)*.50, .118-.055*abs(2*u-1)**2.2-.045*abs(2*v-1)**3)), 9, 20, '#ffffff', 'wet'); b.box((.25, .055, .012), (0, 0, .152), color='#14201a', mat='cloth', bevel=.004, seg=1, xf=xf); [b.box((.012, .055, .11), (s*.122, 0, .10), color='#14201a', mat='cloth', bevel=.003, seg=1, xf=xf) for s in (-1, 1)]
    b.ball(.05, (-.10, .30, .07), (1, 1, .7), '#8fc24a', 'cloth', sub=2); [b.ball(.055, (.12+.05*k, .31, .065+.012*k), (1, .7, .22), '#ffb0a0', 'wet', sub=2, rot=(8*k, 10, 0)) for k in range(3)]
    o = b.done(); q = t.done(); smooth_angle([o, q], 50); bake([o], .2, 0); bake([q], .2, None); export('sushi_plate', [o, q])
# ---- 棺材 and the fifth chest
def coffin():
    reset(); wood = '#4a3228'; met = '#b08a3a'; out = [(-.78, .17), (-.42, .30), (.78, .20), (.78, -.20), (-.42, -.30), (-.78, -.17)]; h = .40; b = B('Base'); fl = lambda z, k, th, c, q: poly(q, [(x*k, y*k) for x, y in out], th, M((0, 0, z), (90, 0, 0)), c); fl(.04, 1., .06, wood, b)
    for (x0, y0), (x1, y1) in zip(out, out[1:]+out[:1]):
        m = ((x0+x1)/2, (y0+y1)/2); l = math.hypot(x1-x0, y1-y0); a = math.degrees(math.atan2(y1-y0, x1-x0)); [b.box((l+.02, .05, h/3-.008), (m[0], m[1], .06+h/3*(i+.5)), (0, 0, a), color=wood, bevel=.010, seg=1) for i in range(3)]; b.box((l+.05, .066, .035), (m[0], m[1], h+.045), (0, 0, a), color=met, mat='metal', bevel=.010, seg=1); b.box((l+.05, .066, .035), (m[0], m[1], .06), (0, 0, a), color=met, mat='metal', bevel=.010, seg=1)
    fl(.20, .93, .05, '#6e1420', b)
    for s in (-1, 1):
        for x in (-.15, .40): b.tube([(x-.10, s*(.285-.05*(x+.15)), .30), (x-.08, s*(.34-.05*(x+.15)), .22), (x+.08, s*(.34-.05*(x+.15)), .22), (x+.10, s*(.285-.05*(x+.15)), .30)], .016, met, 'gold', seg=7)
    for i in range(46): a = i*2.4; r = .02+.022*i**.72; q = min(r, .48); b.lathe([(0, 0), (.042, 0), (.045, .006), (.042, .013), (0, .013)], (math.cos(a)*q*1.25, math.sin(a)*q*.42, .30+.06*(1-q/.48)), (rnd.uniform(-28, 28), rnd.uniform(-28, 28), 0), color='#ffcf3a', mat='gold', seg=10)
    [b.ball(.05, (-.30+.26*i, .06-.05*i, .40), (1, 1, .8), c, 'neon', sub=1) for i, c in enumerate(('#8affb8', '#ffd04a', '#8affb8'))]
    l = B('Lid'); fl(h+.085, 1.05, .05, '#543a2d', l); fl(h+.125, .84, .04, wood, l); l.box((.50, .05, .035), (-.20, 0, h+.155), color=met, mat='gold', bevel=.010, seg=1); l.box((.05, .30, .035), (-.34, 0, h+.155), color=met, mat='gold', bevel=.010, seg=1); [l.lathe([(0, 0), (.022, 0), (.018, .016), (0, .02)], (x*.97, y*.97, h+.11), color=met, mat='metal', seg=8) for x, y in out+[(.2, .25), (.2, -.25)]]
    l.ball(.13, (.34, 0, h+.15), (1, 1, .40), '#8fb8a0', 'metal', sub=3); [l.box((.006, .05, .012), (.34+x, .0, h+.205), color='#4b6f5c', mat='cloth', bevel=0) for x in (-.05, 0, .05)]; [l.tube([(-.72, s*.14, h+.13), (-.40, s*.24, h+.13), (.0, s*.22, h+.13)], .010, '#8affb8', 'glow', seg=5) for s in (-1, 1)]
    o = b.done(); q = l.done(origin=(0, -.30, h+.06)); smooth_angle([o, q], 38); bake([o], .2, 0); bake([q], .2, None); export('coffin', [o, q])
def chest5():
    s = open(f'{H}/m_house.py').read(); i = s.index('def chests():'); j = s.index('def lure():'); c = s[i:j]; k = c.index('for n, wood'); e = c.index(':\n', k); ns = dict(globals()); exec(compile(c[:k]+"for n, wood, met, tr in ((5, '#3f6f60', '#b8923a', '#8affb8'),)"+c[e:], 'chest', 'exec'), ns); ns['chests']()
# ---- 沉鐘海溝: bells and graves for the sea bed (one mesh each), and the drowned bell tower that still stands above the water
BP = [(0, 1.62), (.20, 1.60), (.40, 1.50), (.50, 1.32), (.56, .95), (.66, .55), (.84, .22), (1.0, .04), (1.0, 0), (.90, .02), (.74, .24), (.56, .58), (.46, .95), (.38, 1.34), (0, 1.44)]
def patina(c): k = max(0, min(1, .5+.9*noise.noise(c*2.3)+.3*noise.noise(c*7))); return tuple(Vector(hexc('#3f8a72')).lerp(Vector(hexc('#6e5426')), k*.85))
def a_bell(b, xf, s=1., crack=True):
    b.lathe([(r*s, z*s) for r, z in BP], mat='metal', seg=40, xf=xf, cf=patina); [b.lathe([((r+.0)*s, (z-.025)*s), ((r+.03)*s, z*s), ((r+.0)*s, (z+.025)*s)], mat='gold', color='#b8923a', seg=40, xf=xf) for r, z in ((.855, .21), (.60, .76), (.53, 1.16))]
    [b.tube([xf@Vector((math.cos(a)*.17*s*k, math.sin(a)*.17*s*k, z*s)) for k, z in ((1, 1.55), (1.25, 1.78), (.5, 1.92), (0, 1.94))], .05*s, '#6e5426', 'metal', seg=7) for a in (0, 2.094, 4.189)]; [b.box((.20*s, .03*s, .30*s), (math.sin(a)*.60*s, math.cos(a)*.60*s, .96*s), (0, 0, -math.degrees(a)), color='#5a7f5e', mat='metal', bevel=.01, seg=1, xf=xf) for a in np.linspace(0, 2*P, 9)[:-1]]
def tolls():
    obs = []; reset(); b = B('Bell'); a_bell(b, M((0, 0, .30), (38, 14, 0)), 1.55); [b.rock(rnd.uniform(.25, .55), (math.cos(a)*1.7, math.sin(a)*1.6, .05), seed=int(a*9), sub=2, color='#6a7470') for a in np.linspace(0, 5.6, 7)]; [b.tube([(math.cos(a)*1.2, math.sin(a)*1.2, 1.2), (math.cos(a+.3)*1.9, math.sin(a+.3)*1.8, .3), (math.cos(a+.5)*2.6, math.sin(a+.5)*2.4, .05)], .07, '#4a3a2c', 'metal', seg=6) for a in (.4, 2.9)]; obs.append(b.done())
    b = B('Grave')
    for i, (x, y, r, t, hh) in enumerate(((-.9, .2, 8, -9, 1.15), (.1, -.3, -6, 7, 1.45), (1.0, .3, 14, 12, 1.0))): xf = M((x, y, -.1), (t, r*.6, r)); b.box((.66, .17, hh), (0, 0, hh/2), color='#8d9690', mat='rock', bevel=.04, seg=2, xf=xf); b.lathe([(0, -.085), (.33, -.085), (.33, .085), (0, .085)], (0, 0, hh), (90, 0, 0), color='#8d9690', mat='rock', seg=24, xf=xf); b.box((.06, .03, .34), (0, .09, hh*.78), color='#4b544f', mat='rock', bevel=0, xf=xf); b.box((.22, .03, .06), (0, .09, hh*.84), color='#4b544f', mat='rock', bevel=0, xf=xf); [b.box((.34-.05*q, .02, .03), (0, .09, hh*.50-.09*q), color='#4b544f', mat='rock', bevel=0, xf=xf) for q in range(3)]
    b.ball(.55, (.05, .55, -.05), (1.6, 1, .35), '#5f6a62', 'rock', sub=3); [b.tube([(-1.6+.4*i, .95, -.1), (-1.6+.4*i, .95+.02*i, .75+.1*(i % 2))], [.03, .018], '#5a3a26', 'metal', seg=6) for i in range(9)]; b.tube([(-1.65, .95, .50), (1.65, 1.1, .52)], .022, '#5a3a26', 'metal', seg=6); obs.append(b.done())
    for i, o in enumerate(obs): o.location = (i*6, 0, 0)
    smooth_angle(obs, 38); [bake([o], .8, 0) for o in obs]; [setattr(o, 'location', (0, 0, 0)) for o in obs]; export('tolls', obs)
def belfry():
    reset(); b = B('Tower'); st = '#8b948e'; z0, z1 = -7., 9.4; w = 3.3
    for s in range(4): # courses of stone on four sides, the lower ones green with weed
        xf = M((0, 0, 0), (0, 0, 90*s))
        for r in range(int((z1-z0)/.62)):
            z = z0+.62*(r+.5); o = .5*(r % 2); n = 4
            for k in range(n+1):
                x0 = max(-w/2, -w/2+(k-o)*w/n); x1 = min(w/2, -w/2+(k+1-o)*w/n)
                if x1-x0 < .12 or (z > 7.0 and abs((x0+x1)/2) < .95) or rnd.random() < .035 and z > 1: continue
                c = Vector(hexc(st)).lerp(Vector(hexc('#3a4f3a')), max(0, min(.85, (1.6-z)*.35))); b.box((x1-x0-.03, .34, .59), ((x0+x1)/2, w/2-.12+rnd.uniform(-.03, .03), z), color=mul(tuple(c), rnd.uniform(.78, 1.1)), mat='rock', bevel=.05, seg=1, xf=xf)
        b.box((w-.1, .06, z1-z0-2.6), (0, w/2-.34, (z0+z1-2.6)/2), color='#141a18', mat='cloth', bevel=0, xf=xf); b.box((.5, .1, 1.5), (0, w/2+.03, 4.2), color='#0d1210', mat='cloth', bevel=.02, xf=xf); b.lathe([(0, -.05), (.25, -.05), (.25, .05), (0, .05)], (0, w/2+.03, 4.95), (90, 0, 0), color='#0d1210', mat='cloth', seg=18, xf=xf); [b.tube([(x, w/2+.10, 3.5), (x, w/2+.10, 5.1)], .025, '#4a3a2c', 'metal', seg=5, xf=xf) for x in (-.13, .05, .2)]
        b.box((w+.5, .5, .32), (0, w/2-.05, z1+.1), color=st, mat='rock', bevel=.05, seg=1, xf=xf); b.box((w+.34, .4, .26), (0, w/2-.05, 6.62), color=st, mat='rock', bevel=.05, seg=1, xf=xf)
        for k in range(5): x = -1.3+.65*k; b.tube([(x, w/2+.06, .7), (x+.05, w/2+.13, -.1), (x-.04, w/2+.10, -1.2)], [.05, .07, .02], '#2f4a2c', 'cloth', seg=5, xf=xf)
    b.box((w-.2, w-.2, .2), (0, 0, 6.55), color='#4a3a2c', bevel=.02, seg=1); b.tube([(-w/2, 0, 9.0), (w/2, 0, 9.0)], .13, '#4a3a2c', 'wood', seg=10)
    for s in range(4): poly(b, [(-w/2-.3, 0), (w/2+.3, 0), (0, 3.4)], .12, M((0, 0, z1+.25), (0, 0, 90*s))@M((0, w/2+.25, 0), (28.5, 0, 0)), '#2f4a48', 'cloth')
    b.tube([(0, 0, z1+3.0), (.12, 0, z1+4.5)], [.06, .02], '#b8923a', 'metal', seg=7); b.box((.7, .05, .07), (.09, 0, z1+4.0), (0, 5, 0), color='#b8923a', mat='metal', bevel=.01, seg=1); [b.ball(.17, (sx*1.45, sy*1.45, 6.95), color='#8affb0', mat='glow', sub=2) for sx, sy in ((-1, 1), (1, 1))]
    q = B('Bell'); a_bell(q, M((0, 0, 7.15)), .92); q.tube([(0, 0, 8.4), (0, 0, 7.35)], .03, '#4a3a2c', 'metal', seg=6); q.ball(.15, (0, 0, 7.22), color='#4a3a2c', mat='metal', sub=2); o = b.done(); r = q.done(origin=(0, 0, 9.0)); smooth_angle([o, r], 35); bake([o], 1., None); bake([r], .6, None); export('belfry', [o, r])
# ---- 壽司店, 0 to 5 stars
TH = [dict(wall='#a98a6a', tim='#77593e', roof='#7d6a55', noren='#8a9aa0', trim='#8f6a42', floor='#a98357', top='#b98a58', base='#a79c8b'), dict(wall='#d9b98a', tim='#8a5f3a', roof='#4f6f7a', noren='#2f5d8c', trim='#f3ead6', floor='#c39a68', top='#d9b07a', base='#a79d90'),
      dict(wall='#ecd9b4', tim='#a5382c', roof='#3f5560', noren='#b8402f', trim='#f3ead6', floor='#c39a68', top='#c98f52', base='#a79d90'), dict(wall='#7a5238', tim='#33241a', roof='#2c3a44', noren='#1f3f58', trim='#d9b25a', floor='#8a5f3c', top='#d9a96a', base='#8f8a86'),
      dict(wall='#3a2c30', tim='#8f1f2a', roof='#221d2a', noren='#8f1f2a', trim='#e0ab3a', floor='#5a3a30', top='#2a2024', base='#6f6c74'), dict(wall='#f3ead6', tim='#c8962e', roof='#1f6f5f', noren='#6a1f4a', trim='#ffd04a', floor='#b0744a', top='#7a1f2a', base='#dfe0dc')]
SW, SD, SZ = 9.6, 7.6, 3.5 # the same box as in world.gd
def seat_x(i, n): return (i-(n-1)/2)*.86
def wall_(b, L, xf, c, z0, z1, gaps, mat='wood'): # planks outside, dark felt inside, holes left free
    logs(b, L, z0, z1, xf, c, .24, gap=gaps, mat=mat); X = sorted({-L/2+.1, L/2-.1, *[q for g in gaps for q in g[:2]]}); Z = sorted({z0, z1, *[q for g in gaps for q in g[2:]]})
    for x0, x1 in zip(X, X[1:]):
        for a, e in zip(Z, Z[1:]):
            if not any(g[0]-.01 < (x0+x1)/2 < g[1]+.01 and g[2]-.01 < (a+e)/2 < g[3]+.01 for g in gaps): b.box((x1-x0, .03, e-a), ((x0+x1)/2, -.07, (a+e)/2), color=mul(hexc(c), .55), mat='cloth', bevel=0, xf=xf)
def sushi(l):
    reset(); b = B('Sushi'); T = TH[l]; w, d, z1 = SW, SD, SZ; F = frames(w, d); base(b, w, d, .22, T['base']); gold = l >= 3; gm = 'gold' if gold else 'vcol'
    for i in range(30): b.box((w/30-.014, d-.1, .05), (-w/2+w/30*(i+.5), 0, .27), color=mul(hexc(T['floor']), rnd.uniform(.86, 1.08)), bevel=.007, seg=1)
    wall_(b, w, F[1], T['wall'], .28, z1, []); [wall_(b, d, F[i], T['wall'], .28, z1, [(-.1 if i == 3 else -1.9, 2.1 if i == 3 else .3, 1.35, 2.45)] if not (l >= 4 and i == 3) else []) for i in (2, 3)]; wall_(b, w, F[0], T['wall'], .28, z1, [(-1.35, 1.35, .28, 2.80), (-4.0, -2.2, 1.15, 2.35), (2.2, 4.0, 1.15, 2.35)])
    for x in (-3.1, 3.1): window(b, F[0], x, 1.75, 1.72, 1.12, c=T['trim'])
    window(b, F[2], -.8, 1.9, 2.1, 1.02, c=T['trim'])
    if l < 4: window(b, F[3], 1.0, 1.9, 2.1, 1.02, c=T['trim'])
    for x in (-w/2, w/2):
        for y in (-d/2, d/2): b.box((.28, .28, z1+.05), (x, y, z1/2+.12), color=T['tim'], bevel=.03, seg=1)
    for x in (-1.45, 1.45): b.box((.22, .30, z1), (x, d/2+.03, z1/2+.12), color=T['tim'], bevel=.03, seg=1)
    b.box((w+.5, .34, .32), (0, d/2+.02, z1+.12), color=T['tim'], bevel=.03, seg=1); b.box((3.1, .30, .20), (0, d/2+.03, 2.90), color=T['tim'], bevel=.02, seg=1); b.box((w+.4, .24, .28), (0, -d/2, z1+.1), color=T['tim'], bevel=.03, seg=1)
    for x in (-3.2, 0, 3.2): b.box((.22, d+.2, .26), (x, 0, z1+.10), color=T['tim'], bevel=.02, seg=1)
    gable(b, w, d, z1+.20, 2.1+.12*l, .75, T['roof'], rows=9, cols=13, wall=T['wall'], trim=T['trim'])
    # noren over the entrance
    b.tube([(-1.42, d/2+.20, 2.76), (1.42, d/2+.20, 2.76)], .035, T['tim'], 'wood', seg=8)
    for i in range(4): x = -.99+.66*i; b.grid(lambda u, v, x=x, i=i: Vector((x+(.5-u)*.62, d/2+.20+.035*math.sin(v*4+i)*v, 2.76-.72*v)), 4, 8, T['noren'], 'cloth'); b.grid(lambda u, v, x=x, i=i: Vector((x+(u-.5)*.62, d/2+.19+.035*math.sin(v*4+i)*v, 2.76-.72*v)), 4, 8, T['noren'], 'cloth')
    [b.text(t, .50, (x, d/2+.245, 2.42), (90, 0, 180), '#fff6dc', .008, 'cloth', .002) for t, x in (('壽', .33), ('司', -.33))]
    # sign with the stars of the shop
    sy = d/2+.62; b.box((3.7, .14, 1.30), (0, sy, z1+.72), color='#2a2119' if l < 5 else '#6a1f4a', bevel=.04, seg=2); [b.box((3.9, .18, .09), (0, sy, z1+.72+s*.67), color=T['trim'], mat=gm, bevel=.02, seg=1) for s in (-1, 1)]; [b.box((.09, .18, 1.42), (s*1.92, sy, z1+.72), color=T['trim'], mat=gm, bevel=.02, seg=1) for s in (-1, 1)]
    b.text('壽司', 1.18, (0, sy+.09, z1+(.94 if l else .72)), (90, 0, 180), '#ffd98a', .02, 'gold' if l else 'vcol', .001); [star(b, (i-(l-1)/2)*.42, sy+.09, z1+.26, .17) for i in range(l)]; [b.box((.10, .62, .10), (s*1.5, sy-.34, z1+.72), color=T['tim'], bevel=.01, seg=1) for s in (-1, 1)]
    # paper lanterns under the eaves, more with every star
    for x in ([-1.95, 1.95, -4.4, 4.4, -3.1, 3.1][:2+min(4, l+(l > 0))]): y = d/2+.55; b.tube([(x, y, z1+.1), (x, y, z1-.22)], .012, '#33383e', 'metal', seg=5); b.lathe([(0, 0), (.13, 0), (.21, .08), (.235, .24), (.21, .40), (.13, .48), (0, .48)], (x, y, z1-.72), color='#ff9a4a' if l != 5 else '#ffd04a', mat='glow', seg=18, cf=lambda c: hexc('#ffb86a' if l != 5 else '#ffd86a') if int(c.z*30) % 2 else hexc('#e0702f' if l != 5 else '#e0a020')); [b.lathe([(.05, 0), (.15, 0), (.15, .05), (.05, .05)], (x, y, z1-.74+q), color='#22262a', mat='metal', seg=16) for q in (0, .47)]
    # the counter with a cold case, rice tub, board and till. Guests sit in front of it, the cook stands behind
    cy = -.75; W = 7.2; b.box((W, .62, .86), (0, cy, .72), color=T['tim'] if l else T['wall'], bevel=.02, seg=1); n = 9; [b.box((W/n-.06, .05, .66), (-W/2+W/n*(i+.5), cy+.33, .72), color=mul(hexc(T['top']), .82), bevel=.015, seg=1) for i in range(n)]; b.box((W+.24, .96, .09), (0, cy+.05, 1.20), color=T['top'], mat='wood' if l < 4 else 'metal', bevel=.03, seg=2)
    if gold: [b.box((W+.28, .03, .05), (0, cy+.05+s*.485, 1.20), color=T['trim'], mat='gold', bevel=.01, seg=1) for s in (-1, 1)]
    b.box((3.0, .34, .10), (-.9, cy-.10, 1.30), color='#dfe8ea', mat='metal', bevel=.01, seg=1); [b.box((.24, .20, .07), (-2.2+.34*i, cy-.10, 1.385), (0, 0, rnd.uniform(-8, 8)), color=('#ff7a5a', '#f4b0a0', '#c8324a', '#ffd9a0', '#e8efe8')[i % 5], mat='wet', bevel=.03, seg=2) for i in range(8)]; b.box((3.05, .40, .26), (-.9, cy-.10, 1.44), color='#cfeffa', mat='glass', bevel=.02, seg=1)
    b.cyl(.26, .24, (1.05, cy-.12, 1.245), color='#c39a68', seg=22); b.ball(.22, (1.05, cy-.12, 1.47), (1, 1, .35), '#fbf7ec', 'cloth', sub=3); b.box((.60, .36, .05), (1.85, cy-.10, 1.27), color='#e0bf8a', bevel=.01, seg=1); b.box((.34, .012, .07), (1.85, cy-.06, 1.335), (0, 0, 24), color='#e9eef0', mat='metal', bevel=0); b.box((.14, .03, .05), (2.04, cy+.03, 1.335), (0, 0, 24), color='#33241a', bevel=.008, seg=1)
    b.box((.50, .40, .30), (2.95, cy-.05, 1.39), color='#8f2f2a' if l < 5 else '#e8b25a', mat='metal', bevel=.03, seg=2); b.box((.46, .05, .24), (2.95, cy-.20, 1.64), (-14, 0, 0), color='#22302a', mat='metal', bevel=.01, seg=1); [b.box((.055, .055, .03), (2.80+.08*i, cy+.02+.08*j, 1.555), color='#f3ead6', mat='vcol', bevel=.008, seg=1) for i in range(5) for j in range(2)]
    ns = 3+l
    for i in range(ns): x = seat_x(i, ns); b.lathe([(0, 0), (.20, 0), (.20, .03), (.05, .06), (.045, .44), (.16, .48), (0, .48)], (x, .45, .29), color=T['tim'] if l else T['trim'], mat='metal' if l > 2 else 'wood', seg=18); b.lathe([(0, 0), (.185, 0), (.205, .03), (.19, .075), (0, .085)], (x, .45, .77), color=T['noren'], mat='cloth', seg=22)
    # back wall: shelves with bottles and bowls, the menu on wooden strips
    for z in (1.50, 2.15): b.box((5.6, .30, .06), (-1.2, -d/2+.32, z), color=T['tim'], bevel=.012, seg=1); [b.lathe(*(([(0, 0), (.055, 0), (.06, .02), (.06, .20), (.025, .27), (.025, .33), (0, .33)],) if (i+int(z*3)) % 3 else ([(0, 0), (.05, 0), (.11, .09), (.10, .09), (0, .03)],)), (-3.8+.37*i, -d/2+.32, z+.03), color=('#3f7f5a', '#c9a24a', '#7fc6d6', '#b8402f', '#ece3cf')[i % 5], mat='metal', seg=12) for i in range(15)]
    for i, t in enumerate(('金', '藍', '橘', '綠', '鐘')[:3+l//2]): x = 2.15+.44*i; b.box((.34, .04, .95), (x, -d/2+.22, 2.15), color='#efe0ba', bevel=.01, seg=1); [front(b, c, .24, x, -d/2+.245, 2.42-.30*k, '#33241a' if k else '#a5382c', .008, 'cloth') for k, c in enumerate(t+'壽司')]
    b.box((1.9, .5, .84), (-3.0, -d/2+.45, .70), color=T['wall'], bevel=.02, seg=1); b.cyl(.30, .34, (-3.3, -d/2+.45, 1.12), color='#4a4f55', mat='metal', seg=22); b.box((.9, .55, .05), (-2.55, -d/2+.45, 1.14), color='#9aa4a8', mat='metal', bevel=.01, seg=1)
    if l >= 1: [hang(b, x, .1, z1, .42) for x in ((-2.2, 2.2) if l < 3 else (-3.0, -1.0, 1.0, 3.0))]
    if l >= 2: b.box((2.4, 2.5, .02), (0, 2.45, .305), color=T['noren'], mat='cloth', bevel=0); [b.box((.09, 2.5, .024), (s*1.08, 2.45, .306), color=T['trim'], mat='cloth', bevel=0) for s in (-1, 1)]
    for s in ((-1, 1) if l >= 2 else (1,)): # plants in the corners
        x, y = s*(w/2-.62), d/2-.65; b.lathe([(0, 0), (.24, 0), (.32, .38), (.34, .44), (.28, .44), (0, .38)], (x, y, .29), color='#3f5f78' if l < 4 else T['trim'], mat='vcol' if l < 4 else 'gold', seg=18); [b.tube([(x+.06*math.cos(q*1.3), y+.06*math.sin(q*1.3), .66), (x+.11*math.cos(q*1.3), y+.11*math.sin(q*1.3), 1.3), (x+.2*math.cos(q*1.3), y+.2*math.sin(q*1.3), 1.9+.1*(q % 3))], [.035, .030, .014], '#6f9a4a', 'wood', seg=7) for q in range(5)]; [b.ball(.14, (x+.18*math.cos(q*.9), y+.18*math.sin(q*.9), 1.35+.09*q), (1.5, .5, .35), ('#4f9a46', '#6fb85a')[q % 2], 'leaf', sub=1, rot=(0, 30, q*50)) for q in range(9)]
    if l >= 3: # a second, smaller roof and lamps of stone
        b.box((5.2, 3.6, 1.0), (0, 0, z1+2.35), color=T['wall'], mat='cloth', bevel=.02, seg=1); [b.box((.8, .05, .5), (x, s*1.82, z1+2.42), color='#ffd88a', mat='glow', bevel=0) for x in (-1.7, -.57, .57, 1.7) for s in (-1, 1)]; gable(b, 5.2, 3.6, z1+2.85, 1.1+.1*l, .55, T['roof'], rows=5, cols=8, wall=T['wall'], trim=T['trim'])
        for s in (-1, 1): X = s*2.5; Y = d/2+1.35; b.lathe([(0, 0), (.30, 0), (.26, .10), (.11, .16), (.10, .72), (.24, .82), (.24, .86), (0, .86)], (X, Y, -.05), color='#9aa09c', mat='rock', seg=10); b.lathe([(0, 0), (.17, 0), (.19, .24), (0, .24)], (X, Y, .83), color='#ffcf7a', mat='glow', seg=8); b.lathe([(.40, 0), (.36, .07), (.12, .24), (.05, .34), (0, .35)], (X, Y, 1.07), color='#9aa09c', mat='rock', seg=10)
    if l >= 4: # a wall of water on the left
        xf = F[3]; x0, x1, za, zb = -2.9, 2.6, .95, 2.75; X = -w/2+.16; b.grid(lambda u, v: Vector((X, x0+(x1-x0)*(1-u), za+(zb-za)*v)), 20, 8, '#1a7f9a', 'neon', cfuv=lambda u, v: tuple(Vector(hexc('#062c44')).lerp(Vector(hexc('#2fb7c9')), v**1.3))); [b.box((.16, x1-x0+.2, .12), (X+.05, (x0+x1)/2, z), color=T['trim'], mat='gold', bevel=.02, seg=1) for z in (za-.04, zb+.04)]; [b.box((.16, .12, zb-za+.1), (X+.05, y, (za+zb)/2), color=T['trim'], mat='gold', bevel=.02, seg=1) for y in (x0-.04, x1+.04)]
        for i in range(7): y = x0+.4+.75*i; z = za+.5+.45*((i*3) % 4)*.8; b.ball(.16, (X+.06, y, z), (.25, 1, .5), ('#ff8a3a', '#ffe08a', '#ff5a5a')[i % 3], 'neon', sub=2); poly(b, [(0, 0), (.14, .09), (.14, -.09)], .03, M((X+.06, y+.13, z), (0, 0, 90)), ('#ff8a3a', '#ffe08a', '#ff5a5a')[i % 3], 'neon')
        [b.tube([(X+.06, x0+.3+.6*i, za), (X+.08, x0+.35+.6*i, za+.3), (X+.06, x0+.28+.6*i, za+.55+.2*(i % 3))], [.03, .025, .006], '#3fae7a', 'neon', seg=5) for i in range(9)]
    if l >= 5: # two golden fish on the ridge
        for s in (-1, 1): q = M((s*2.1, 0, z1+4.62), (0, 0, 0 if s < 0 else 180)); b.tube([q@Vector(p) for p in ((.34, 0, -.05), (.10, 0, .0), (-.22, 0, .26), (-.36, 0, .72), (-.20, 0, 1.12), (.08, 0, 1.30))], [.22, .30, .25, .17, .10, .05], '#ffcf3a', 'gold', seg=14); poly(b, [(0, 0), (.42, .36), (.14, .42), (-.10, .62), (-.16, .18)], .07, q@M((.05, 0, 1.24)), '#ffcf3a', 'gold'); [b.ball(.06, q@Vector((.32, k*.17, .10)), color='#7a1f1a', mat='glow', sub=2) for k in (-1, 1)]; [poly(b, [(0, 0), (-.30, .10), (-.22, .30), (0, .22)], .05, q@M((-.36+.10*k, 0, .25+.36*k)), '#e0a020', 'gold') for k in range(3)]
        [b.lathe([(0, 0), (.09, .02), (.11, .10), (.05, .18), (0, .20)], (x, 0, z1+4.45), color='#ffcf3a', mat='gold', seg=12) for x in (-.9, 0, .9)]; b.box((9.0, .05, .09), (0, d/2+.10, z1-.28), color='#ffcf3a', mat='gold', bevel=.01, seg=1)
    [b.box((3.0, .36, .13), (0, d/2+.30+.34*k, .14-.10*k), color=T['base'], mat='rock', bevel=.03, seg=1) for k in range(2)]; finish(f'sushi{l}', b, floor=0, dist=1., ang=35)
for n in sys.argv[sys.argv.index('--')+1:]: sushi(int(n[5:])) if n[:5] == 'sushi' and n[5:].isdigit() else globals()[n]()

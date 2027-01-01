"""Update 1.4.0: the hall of 獵魚公會, 重生臺, 水族館, houses 6 and 7, 人眼球, the fourth chest and boats 11-13. Front = +Y. Borrows the helpers of m_house.py and m_boats.py."""
import sys, os; H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, H)
exec(compile(open(f'{H}/m_house.py').read().rsplit('\nfor n in sys.argv', 1)[0], 'm_house.py', 'exec')); house_deck, house_door, house_lamp = deck, door, lamp
import m_boats as mb
def front(b, t, size, x, y, z, c, depth=.03, mat='vcol'): b.text(t, size, (x, y, z), (90, 0, 180), c, depth, mat)
def hang(b, x, y, z, l): b.tube([(x, y, z), (x, y, z-l)], .012, '#33383e', 'metal', seg=5); b.lathe([(0, 0), (.11, 0), (.14, .07), (.14, .27), (.10, .33), (0, .33)], (x, y, z-l-.33), color='#ffcf7a', mat='glow', seg=10); b.lathe([(.08, .32), (.20, .33), (.06, .46), (0, .47)], (x, y, z-l-.33), color='#33383e', mat='metal', seg=10); b.lathe([(0, -.04), (.13, -.03), (.13, .01), (0, .01)], (x, y, z-l-.33), color='#33383e', mat='metal', seg=10)
def guild():
    reset(); b = B('Guild'); w, d, z1 = 10.0, 7.4, 3.7; F = frames(w, d); base(b, w, d, .22, '#a79d90'); tim = '#6f4c33'; wall = '#a87f56'
    for i in range(38): b.box((w/38-.014, d-.1, .05), (-w/2+w/38*(i+.5), 0, .27), color=mul(hexc('#b0835a'), rnd.uniform(.86, 1.08)), bevel=.007, seg=1)
    logs(b, w, .28, z1, F[1], wall, .24); [logs(b, d, .28, z1, F[i], wall, .24, gap=[(-1.0, 1.0, 1.35, 2.55)]) for i in (2, 3)]
    b.box((w-.2, .03, z1-.35), (0, 0, z1/2+.12), color='#3a2618', mat='cloth', bevel=0, xf=F[1])  # dark felt inside the planks, no light through the joints
    for i in (2, 3): [b.box((x1-x0, .03, zb-za), ((x0+x1)/2, 0, (za+zb)/2), color='#3a2618', mat='cloth', bevel=0, xf=F[i]) for x0, x1, za, zb in ((-d/2+.1, -1.0, .3, z1-.05), (1.0, d/2-.1, .3, z1-.05), (-1.0, 1.0, .3, 1.36), (-1.0, 1.0, 2.54, z1-.05))]
    for i in (2, 3): window(b, F[i], 0, 1.95, 1.9, 1.15, c='#e8d6b0')
    for x in (-w/2, w/2):
        for y in (-d/2, 0, d/2): b.box((.28, .28, z1+.05), (x, y, z1/2+.12), color=tim, bevel=.03, seg=1)
    for x in (-w/2+.02, -1.95, 1.95, w/2-.02): b.lathe([(0, 0), (.30, 0), (.30, .16), (.23, .22), (.19, .34), (.175, z1-.55), (.22, z1-.42), (.30, z1-.30), (.30, z1-.2), (0, z1-.2)], (x, d/2+.02, .24), color=tim, mat='wood', seg=16)
    b.box((w+.5, .34, .36), (0, d/2+.02, z1+.12), color=tim, bevel=.03, seg=1); b.box((w+.4, .24, .28), (0, -d/2, z1+.1), color=tim, bevel=.03, seg=1)
    for x in (-3.3, 0, 3.3): b.box((.24, d+.2, .28), (x, 0, z1+.10), color=tim, bevel=.02, seg=1); b.box((.2, .2, 2.1), (x, 0, z1+1.2), color=tim, bevel=.02, seg=1)
    gable(b, w, d, z1+.22, 2.5, .75, '#35606f', rows=10, cols=15, wall='#8f6a47', trim='#d9b25a')
    # sign, 魚環 and two crossed harpoons on the ridge side of the porch
    b.box((4.7, .16, 1.12), (0, d/2+.34, z1+.55), color='#2a2119', bevel=.04, seg=2); [b.box((4.9, .2, .09), (0, d/2+.34, z1+.55+s*.58), color='#d9b25a', mat='gold', bevel=.02, seg=1) for s in (-1, 1)]; [b.box((.09, .2, 1.22), (s*2.42, d/2+.34, z1+.55), color='#d9b25a', mat='gold', bevel=.02, seg=1) for s in (-1, 1)]
    front(b, '獵魚公會', 1.95, 0, d/2+.44, z1+.53, '#ffd98a', .035, 'gold'); ring_mark(b, M((0, d/2+.42, z1+2.0)), .52)
    for s in (-1, 1): b.tube([(s*1.15, d/2+.30, z1+1.22), (-s*1.0, d/2+.34, z1+2.75)], .038, '#a9713f', 'wood', seg=8); b.lathe([(0, 0), (.10, .05), (0, .42)], (-s*1.0, d/2+.34, z1+2.75), (0, -s*54.5, 0), color='#e9eef0', mat='metal', seg=4)
    for s in (-1, 1): # banners
        X = s*3.45; b.box((1.25, .035, 2.05), (X, d/2+.24, 2.55), color='#9c2f2c', mat='cloth', bevel=.01, seg=1); poly(b, [(-.62, 0), (.62, 0), (0, -.42)], .035, M((X, d/2+.24, 1.53)), '#9c2f2c', 'cloth'); b.box((1.42, .07, .07), (X, d/2+.24, 3.6), color='#d9b25a', mat='gold', bevel=.015, seg=1); ring_mark(b, M((X, d/2+.28, 2.62)), .30, 'neon', '#ffe9a6')
    # notice board on the back wall, facing the entrance
    y0 = -d/2+.22; b.box((3.5, .08, 1.75), (.35, y0, 1.95), color='#c39a66', mat='cloth', bevel=.01, seg=1); [b.box((3.7, .15, .12), (.35, y0, 1.95+s*.9), color=tim, bevel=.02, seg=1) for s in (-1, 1)]; [b.box((.12, .15, 1.9), (.35+s*1.8, y0, 1.95), color=tim, bevel=.02, seg=1) for s in (-1, 1)]
    for i in range(15): x = -1.15+.6*(i % 5)+rnd.uniform(-.05, .05); z = 2.48-.52*(i//5)+rnd.uniform(-.04, .04); r = rnd.uniform(-7, 7); b.box((.40, .015, .46), (x+.15, y0+.055, z), (0, r, 0), color=('#f4ead0', '#efe0ba', '#fbf5e4')[i % 3], mat='cloth', bevel=0); b.box((.25, .012, .03), (x+.15, y0+.066, z+.10), (0, r, 0), color='#5a4a3a', mat='cloth', bevel=0); b.box((.28, .012, .025), (x+.15, y0+.066, z+.02), (0, r, 0), color='#8a7a66', mat='cloth', bevel=0); b.ball(.035, (x+.15+.10, y0+.07, z-.13), (1, .3, 1), '#c8432f', sub=1); b.ball(.022, (x+.15, y0+.08, z+.20), color='#e0b25a', mat='metal', sub=1)
    b.box((1.7, .10, .52), (.35, y0+.02, 3.16), color='#2a2119', bevel=.02, seg=1); front(b, '任務', .95, .35, y0+.08, 3.15, '#ffd98a', .02, 'gold')
    # counter with ledger, bell, scales of rings
    cx, cy = -2.95, -1.55; b.box((3.1, .62, .98), (cx, cy, .78), color='#8a5f3c', bevel=.02, seg=1); [b.box((.86, .05, .68), (cx-1.0+1.0*i, cy+.32, .76), color='#a87447', bevel=.02, seg=1) for i in range(3)]; b.box((3.36, .86, .10), (cx, cy, 1.32), color='#c39058', bevel=.025, seg=2)
    b.box((.62, .44, .07), (cx+.1, cy+.05, 1.41), (0, 0, 8), color='#7a2f2a', mat='cloth', bevel=.012, seg=1); b.box((.56, .40, .05), (cx+.1, cy+.05, 1.455), (0, 0, 8), color='#f7f0de', mat='cloth', bevel=.008, seg=1); b.lathe([(0, 0), (.10, 0), (.10, .015), (.075, .03), (.05, .08), (0, .10)], (cx+.85, cy+.12, 1.37), color='#e0b25a', mat='metal', seg=16)
    for i, c in enumerate(('#f4f8ff', '#ffe63a', '#8a62ff', '#ff4a3a', '#e8a92a')): tex_ring(b, .11, .022, 1.40+.045*i, c, 'neon', 22, 7) if False else b.tube([(cx-1.05+math.cos(a)*.13, cy+.02+math.sin(a)*.13, 1.40+.046*i) for a in np.linspace(0, 2*P, 23)[:-1]], .022, c, 'neon', seg=7, closed=True)
    b.lathe([(0, 0), (.09, 0), (.07, .03), (.03, .06), (.03, .22), (0, .22)], (cx+1.35, cy-.1, 1.37), color='#33383e', mat='metal', seg=12); b.lathe([(0, 0), (.09, .02), (.11, .14), (.06, .24), (0, .24)], (cx+1.35, cy-.1, 1.58), color='#ffcf7a', mat='glow', seg=12)
    # shelf with trophies behind the counter
    for z in (1.55, 2.35): b.box((2.3, .32, .06), (cx, -d/2+.30, z), color=tim, bevel=.012, seg=1)
    for i in range(6): x = cx-.95+.38*i; z = (1.58, 2.38)[i % 2]; b.lathe([(0, 0), (.09, 0), (.09, .03), (.03, .06), (.03, .12), (.10, .20), (.12, .34), (.10, .34), (0, .22)], (x, -d/2+.32, z), color=('#e8b25a', '#cfd6da', '#c97a4a')[i % 3], mat='metal', seg=14)
    # ranks along the right wall
    for i, t in enumerate(('F', 'E', 'D', 'C', 'B', 'A', 'S', 'SS', 'SSS')):
        yy = d/2-.85-.30*0-(i % 3)*.0; X = M((w/2-.16, 2.45-.62*(i % 5) if i < 5 else 2.45-.62*(i-5)-.0, (3.12 if i < 5 else .98)), (0, 0, 90)); b.box((.52, .05, .36), (0, 0, 0), color=('#8f9aa0', '#7f9a6a', '#4f8f9b', '#3f6fb0', '#7a4fb0', '#c8432f', '#e0a52a', '#e0a52a', '#1d1a2a')[i], mat='vcol', bevel=.03, seg=2, xf=X); bm_t = '#fff6dc'; b.text(t, .46 if len(t) < 2 else (.38 if len(t) < 3 else .30), (w/2-.20, X.translation.y, X.translation.z), (90, 0, 270), bm_t, .012, 'gold')
    b.box((2.3, 5.4, .02), (0, .75, .305), color='#8f2f33', mat='cloth', bevel=0); [b.box((.10, 5.4, .024), (s*1.02, .75, .306), color='#d9b25a', mat='cloth', bevel=0) for s in (-1, 1)]
    [hang(b, x, y, z1, l) for x, y, l in ((-3.3, .9, .35), (3.3, .9, .35), (0, 2.2, .30), (-1.6, -1.2, .25))]; [house_lamp(b, F[0], x, 2.55) for x in ()]
    for x, y in ((-w/2-.5, d/2-.4), (-w/2-.55, d/2-1.0)): barrel(b, (x, y, 0))
    [b.box((3.2, .36, .13), (0, d/2+.30+.34*k, .14-.10*k), color='#c3bbae', mat='rock', bevel=.03, seg=1) for k in range(2)]; finish('guild', b, floor=0, dist=1., ang=35)
def reborn():  # 重生臺
    reset(); b = B('Reborn'); st = '#cfd0d6'
    for i, (r, z, h) in enumerate(((1.42, 0, .16), (1.18, .16, .15), (.92, .31, .13))): b.lathe([(0, z), (r, z), (r+.02, z+.03), (r, z+h-.03), (r-.03, z+h), (0, z+h)], color=mul(hexc(st), 1-.05*i), mat='rock', seg=40)
    for i in range(16): a = 2*P*i/16; b.box((.12, .05, .02), (math.cos(a)*1.05, math.sin(a)*1.05, .318), (0, 0, math.degrees(a)+90), color='#9fd8ff', mat='glow', bevel=0); i % 2 or b.box((.16, .04, .09), (math.cos(a)*1.425, math.sin(a)*1.425, .08), (0, 0, math.degrees(a)+90), color='#9fd8ff', mat='glow', bevel=0)
    b.tube([(math.cos(a)*.62, math.sin(a)*.62, .446) for a in np.linspace(0, 2*P, 37)[:-1]], .022, '#ffe9a6', 'glow', seg=6, closed=True); [b.tube([(math.cos(a)*.62, math.sin(a)*.62, .446), (math.cos(a+2.094)*.62, math.sin(a+2.094)*.62, .446)], .014, '#9fd8ff', 'glow', seg=5) for a in np.linspace(0, 2*P, 7)[:-1]]
    for i in range(4):  # four horns that lean in, each with a crystal
        a = P/4+P/2*i; e = Vector((math.cos(a), math.sin(a), 0)); b.tube([e*1.26+Vector((0, 0, .1)), e*1.34+Vector((0, 0, .8)), e*1.12+Vector((0, 0, 1.55)), e*.86+Vector((0, 0, 2.0))], [.13, .11, .07, .02], st, 'rock', seg=9); b.lathe([(0, 0), (.09, .12), (.05, .34), (0, .42)], tuple(e*.80+Vector((0, 0, 2.05))), color='#bfe6ff', mat='glow', seg=6)
    b.tube([(math.cos(a)*1.30, math.sin(a)*1.30, .95) for a in np.linspace(0, 2*P, 49)[:-1]], .026, '#e8b25a', 'metal', seg=7, closed=True); finish('reborn', b, floor=0, dist=.5, ang=40)
TANK = (-4.0, 1.35, .35, 2.75, .80, 3.45)  # x0, x1, y0, y1, z0, z1 of the water (world.gd swims the fish inside)
def aqua():
    reset(); b = B('Aqua'); w, d, z1 = 9.4, 6.0, 4.1; x0, x1, y0, y1, za, zb = TANK; wall = '#dfe9ec'; bl = '#1f6f8f'; base(b, w, d, .22, '#9fb0b4'); F = frames(w, d)
    b.box((w, .16, z1-.2), (0, -d/2+.08, z1/2+.12), color=wall, mat='cloth', bevel=.02, seg=1); [b.box((.16, d, z1-.2), (s*(w/2-.08), 0, z1/2+.12), color=wall, mat='cloth', bevel=.02, seg=1) for s in (-1, 1)]
    # the tank: glowing water behind, sand, coral, thick frame, glass in front
    b.grid(lambda u, v: Vector((x1+(x0-x1)*u, y0-.05, za+(zb-za)*v)), 10, 26, '#1a7f9a', 'neon', cfuv=lambda u, v: tuple(Vector(hexc('#062c44')).lerp(Vector(hexc('#2fb7c9')), v**1.3)))
    b.box((x1-x0, y1-y0, .14), ((x0+x1)/2, (y0+y1)/2, za-.05), color='#d9c493', mat='cloth', bevel=0); b.box((x1-x0+.3, y1-y0+.35, za-.25), ((x0+x1)/2, (y0+y1)/2, .22+(za-.25)/2), color=bl, mat='vcol', bevel=.03, seg=1)
    for i in range(9): b.rock(rnd.uniform(.14, .34), (rnd.uniform(x0+.3, x1-.3), rnd.uniform(y0+.2, y1-.5), za+.04), seed=i+30, sub=2, color='#7f8f98')
    for i in range(16):
        x = rnd.uniform(x0+.2, x1-.2); y = rnd.uniform(y0+.1, y1-.5); h = rnd.uniform(.35, 1.0); c = ('#ff7a8a', '#ffb347', '#7f6bff', '#45c08a')[i % 4]
        if i % 4 == 3: [b.tube([(x+k*.05, y, za), (x+k*.05+.05*math.sin(k), y+.02, za+h*.6), (x+k*.05-.04, y, za+h*1.25)], [.022, .028, .004], '#2f9a6a', 'leaf', seg=5) for k in range(3)]
        else: [b.tube([(x, y, za), (x+math.cos(q)*.10, y+math.sin(q)*.08, za+h*.45), (x+math.cos(q)*.22, y+math.sin(q)*.12, za+h*.8)], [.05, .036, .022], c, 'vcol', seg=7) for q in (0, 1.7, 3.3, 4.9)]
    b.box((x1-x0, .05, zb-za), ((x0+x1)/2, y1, (za+zb)/2), color='#cfeffa', mat='glass', bevel=0); b.box((.05, y1-y0, zb-za), (x0, (y0+y1)/2, (za+zb)/2), color='#cfeffa', mat='glass', bevel=0)
    for z in (za-.06, zb+.10): b.box((x1-x0+.34, .22, .20), ((x0+x1)/2, y1+.02, z), color='#e8c887', mat='gold', bevel=.03, seg=1)
    for x in (x0-.06, x1+.08): b.box((.20, .24, zb-za+.35), (x, y1+.02, (za+zb)/2), color='#e8c887', mat='gold', bevel=.03, seg=1)
    b.box((x1-x0, .16, .08), ((x0+x1)/2, y1-.25, zb+.0), color='#dffcff', mat='glow', bevel=0); b.box((.24, y1-y0+.2, z1-.3), (x1+.20, (y0+y1)/2-.05, z1/2+.12), color=wall, mat='cloth', bevel=.02, seg=1)
    # entrance on the right
    xd = (x1+.3+w/2)/2; xf = M((xd, d/2-.5, 0)); b.box((w/2-x1-.32, .14, z1-2.55), (xd, d/2-.5, 2.62+(z1-2.55)/2-.15), color=wall, mat='cloth', bevel=.01, seg=1); [b.box((.62, .14, 2.5), (xd+s*1.06, d/2-.5, 1.4), color=wall, mat='cloth', bevel=.01, seg=1) for s in (-1, 1)]; house_door(b, xf, 0, 1.25, 2.1, bl, .22); b.tube([(xd+math.cos(a)*.92, d/2-.42, 2.42+math.sin(a)*.62) for a in np.linspace(0, P, 17)], .07, '#e8c887', 'gold', seg=8); b.lathe([(0, 0), (.55, 0), (.5, .04), (0, .06)], (xd, d/2-.45, 2.46), (-90, 0, 0), color='#7fe3f0', mat='glow', seg=24, sc=(1, 1, 1))
    # roof: slab, a frieze of waves, the name, and a great fish on top
    b.box((w+.7, d+.7, .26), (0, 0, z1+.16), color=bl, mat='vcol', bevel=.06, seg=2); b.box((w+.35, d+.35, .16), (0, 0, z1+.36), color='#e8f3f4', mat='cloth', bevel=.04, seg=1)
    for i in range(24): x = -w/2-.1+(w+.2)*(i+.5)/24; b.tube([(x+math.cos(a)*.18, d/2+.36, z1+.13+math.sin(a)*.12) for a in np.linspace(0, P*1.5, 9)], .026, '#bff4ff', 'neon', seg=5)
    b.box((4.6, .18, 1.25), (0, d/2+.02, z1+1.08), color='#123d50', mat='vcol', bevel=.06, seg=2); front(b, '水族館', 2.25, 0, d/2+.13, z1+1.05, '#dffcff', .04, 'neon'); [b.box((4.8, .22, .09), (0, d/2+.02, z1+1.08+s*.66), color='#e8c887', mat='gold', bevel=.02, seg=1) for s in (-1, 1)]
    body = [(0, 0), (.34, .16), (.66, .5), (.84, 1.0), (.80, 1.6), (.58, 2.3), (.30, 2.95), (.13, 3.3), (0, 3.36)]; b.lathe(body, (1.75, -.5, z1+2.95), (0, -90, 0), color='#3f9fb8', mat='metal', seg=26, sc=(1, .62, 1), cf=lambda c: hexc('#f2f6ea') if c.x < -.18 else hexc('#2f8fae'))
    poly(b, [(0, 0), (.95, .95), (.62, .05), (.95, -.75)], .12, M((-1.45, -.5, z1+2.95), (0, 180, 0)), '#ff9a4a', 'vcol'); poly(b, [(-.7, 0), (.75, 0), (.55, .62), (.1, .74)], .10, M((.2, -.5, z1+3.68)), '#ff9a4a', 'vcol'); [b.ball(.13, (1.18, -.5+s*.40, z1+3.12), (1, .5, 1), '#ffffff', sub=2) for s in (-1, 1)]; [b.ball(.075, (1.21, -.5+s*.465, z1+3.13), (1, .5, 1), '#10202a', sub=2) for s in (-1, 1)]; [b.cyl(.09, 1.95, (x, -.5, z1+.4), color='#e8c887', mat='gold', seg=10) for x in (-.6, .7)]
    for i, (r, z) in enumerate(((.16, 3.2), (.11, 3.65), (.08, 4.0))): b.tube([(2.25+.16*i+math.cos(a)*r, -.5, z1+z+math.sin(a)*r) for a in np.linspace(0, 2*P, 19)[:-1]], .02, '#dffcff', 'neon', seg=5, closed=True)
    [b.box((2.0, .36, .13), (xd, d/2+.28+.34*k, .14-.10*k), color='#c3ccce', mat='rock', bevel=.03, seg=1) for k in range(2)]; finish('aqua', b, floor=0, dist=.9, ang=35)
def h6():  # 星空玻璃館: a glass dome full of plants on a white house
    reset(); b = B('House6'); w, d = 5.4, 4.2; F, G, W, D = two(b, w, d, '#eef3f0', '#2f6f73', '#2a6a72'); b.box((W+.7, D+.7, .22), (0, 0, 5.12), color='#2a6a72', mat='cloth', bevel=.05, seg=2); b.box((W+.5, D+.5, .12), (0, 0, 5.28), color='#e8c887', mat='gold', bevel=.03, seg=1)
    [window(b, G[0], x, 3.95, .86, 1.05, c='#e8c887') for x in (-1.8, -.6, .6, 1.8)]; [window(b, G[i], 0, 3.95, .86, 1.05, c='#e8c887') for i in (1, 2, 3)]
    R = 2.05; A = np.linspace(0, P/2, 11); b.lathe([(R+.12, 0), (R+.14, .30), (R, .34)], (0, 0, 5.32), color='#e9f0ee', mat='rock', seg=40); b.lathe([(R*math.cos(t), R*math.sin(t)) for t in A[:-1]]+[(0, R)], (0, 0, 5.64), color='#d4f6ff', mat='glass', seg=40)
    for k in range(8): a = P*k/8; b.tube([(math.cos(a)*math.cos(t)*R*1.01, math.sin(a)*math.cos(t)*R*1.01, 5.64+math.sin(t)*R*1.01) for t in np.linspace(0, P, 25)], .034, '#e8b25a', 'gold', seg=6)
    for t in (.42, .85): b.tube([(math.cos(a)*math.cos(t)*R*1.01, math.sin(a)*math.cos(t)*R*1.01, 5.64+math.sin(t)*R*1.01) for a in np.linspace(0, 2*P, 41)[:-1]], .026, '#e8b25a', 'gold', seg=6, closed=True)
    for i in range(15): a = i*2.4; r = .35+.085*i; h = rnd.uniform(.5, 1.25)*(1-.22*r); x, y = math.cos(a)*r, math.sin(a)*r; b.tube([(x, y, 5.5), (x+.04, y, 5.5+h*.7)], [.05, .035], '#7a5232', 'wood', seg=6); [b.ball(.26, (x+math.cos(q)*.14, y+math.sin(q)*.14, 5.5+h*.8+.08*(j % 2)), (1, 1, .8), ('#4f9a46', '#6fbf5a', '#f08a9c', '#3f8a5a')[(i+j) % 4], 'leaf', sub=2) for j, q in enumerate((0, 2.1, 4.2))]
    b.ball(.24, (0, 0, 7.15), color='#bff4ff', mat='glow', sub=3); b.tube([(0, 0, 7.7), (0, 0, 8.6)], [.04, .01], '#e8b25a', 'gold', seg=6); ring_mark(b, M((0, 0, 8.25)), .34)
    [tower(b, s*(w/2+.35), -.9, .82, 6.3, '#dfe6e2', '#2a6a72', 1.7) for s in (-1, 1)]
    for q in (-2.3, -.95, .95, 2.3): b.cyl(.11, 2.35, (q, d/2+1.35, .15), color='#e9f0ee', r2=.09, mat='vcol', seg=12); b.lathe([(.13, 0), (.17, .05), (.13, .10)], (q, d/2+1.35, 2.38), color='#e8b25a', mat='gold', seg=12)
    house_deck(b, 5.2, d/2+.05, d/2+1.6, .16, '#a8b4b0'); b.box((5.3, 1.7, .14), (0, d/2+.86, 2.58), color='#e8c887', bevel=.03, seg=1); [b.box((.05, .05, .5), (-2.55+.255*k, d/2+1.62, 2.90), color='#e9f0ee', bevel=.008, seg=1) for k in range(21)]; b.box((5.3, .08, .07), (0, d/2+1.62, 3.16), color='#e8b25a', mat='gold', bevel=.012, seg=1)
    [house_lamp(b, F[0], s*.82, 1.95) for s in (-1, 1)]; [b.box((1.8, .34, .12), (0, d/2+1.75+.3*k, .10-.09*k), color='#c3bbae', mat='rock', bevel=.03, seg=1) for k in range(2)]; finish('house6', b, floor=0, dist=1., ang=35)
def h7():  # 深海王宮
    reset(); b = B('House7'); w, d = 5.6, 4.4; F, G, W, D = two(b, w, d, '#2c3f63', '#d9a93a', '#1a2440', z2=5.4); b.box((W+.8, D+.8, .26), (0, 0, 5.55), color='#16203a', mat='cloth', bevel=.06, seg=2); b.box((W+.6, D+.6, .12), (0, 0, 5.74), color='#e8b25a', mat='gold', bevel=.03, seg=1)
    [window(b, G[0], x, 4.1, .80, 1.25, c='#e8b25a') for x in (-1.95, 1.95)]; [window(b, G[i], 0, 4.1, .9, 1.25, c='#e8b25a') for i in (1, 2, 3)]; ring_mark(b, G[0]@M((0, .2, 4.1)), .62)
    for i in range(18):  # battlements
        for s in (-1, 1): b.box((.24, .20, .36), (-W/2-.15+(W+.3)*i/17, s*(D/2+.28), 5.96), color='#24345a', mat='rock', bevel=.02, seg=1) if i % 2 == 0 else None
    # the hall roof: a tall stepped spire with bands of light
    for i, (r, z, h) in enumerate(((1.75, 5.7, .9), (1.42, 6.6, .85), (1.08, 7.45, .8), (.74, 8.25, .75))): b.lathe([(r+.10, z), (r+.12, z+.12), (r, z+.18), (r*.90, z+h-.05), (r*.93, z+h), (0, z+h)], color='#24345a', mat='rock', seg=8); b.lathe([(r*.985+.02, z+.34), (r*.98+.035, z+.38), (r*.97+.02, z+.42)], color='#6fe6ff', mat='glow', seg=8); [b.box((.05, .30, .40), (math.cos(P/8+P/4*k)*r*.90, math.sin(P/8+P/4*k)*r*.90, z+.60), (0, 0, 22.5+45*k), color='#ffd88a', mat='glow', bevel=0) for k in range(8)]
    b.lathe([(.80, 0), (.78, .12), (.46, .70), (.20, 1.35), (.05, 2.1), (0, 2.15)], (0, 0, 9.0), color='#e8b25a', mat='gold', seg=8); ring_mark(b, M((0, 0, 11.9)), .55); b.tube([(0, 0, 11.0), (0, 0, 11.35)], .035, '#e8b25a', 'gold', seg=6)
    for s in (-1, 1): tower(b, s*(w/2+.75), -.2, 1.05, 7.6, '#33466e', '#e8b25a', 2.6); tower(b, s*(w/2+.35), -d/2+.1, .72, 6.4, '#33466e', '#e8b25a', 1.9)
    for q in (-2.4, -1.0, 1.0, 2.4): b.cyl(.13, 2.4, (q, d/2+1.45, .15), color='#e8b25a', r2=.11, mat='gold', seg=14); b.lathe([(.15, 0), (.21, .06), (.15, .12)], (q, d/2+1.45, 2.42), color='#24345a', mat='vcol', seg=14)
    house_deck(b, 5.4, d/2+.05, d/2+1.75, .16, '#53607f'); b.box((5.6, 1.9, .18), (0, d/2+.92, 2.66), color='#24345a', bevel=.03, seg=1); b.box((5.7, .12, .10), (0, d/2+1.86, 2.68), color='#e8b25a', mat='gold', bevel=.02, seg=1); [b.lathe([(0, 0), (.07, 0), (.05, .10), (.08, .22), (.04, .40), (0, .44)], (-2.6+.40*k, d/2+1.72, 2.76), color='#e8b25a', mat='gold', seg=8) for k in range(14)]
    for s in (-1, 1): b.lathe([(0, 0), (.30, 0), (.30, .5), (.24, .56), (0, .56)], (s*1.75, d/2+2.25, 0), color='#33466e', mat='rock', seg=12); b.ball(.24, (s*1.75, d/2+2.25, .82), color='#8ff0ff', mat='glow', sub=3); b.tube([(s*1.75+math.cos(a)*.30, d/2+2.25, .82+math.sin(a)*.30) for a in np.linspace(0, 2*P, 25)[:-1]], .025, '#e8b25a', 'gold', seg=6, closed=True)
    [house_lamp(b, F[0], s*.82, 1.95) for s in (-1, 1)]; [b.box((2.0, .34, .12), (0, d/2+1.90+.3*k, .10-.09*k), color='#8f9ab8', mat='rock', bevel=.03, seg=1) for k in range(2)]; finish('house7', b, floor=0, dist=1., ang=35)
def eye():  # 人眼球: a wet ball with raised red veins all over (more of them since 1.5.0) that looks along +Y
    reset(); b = B('Eye'); R = .5
    def cf(c):
        u = c.normalized(); an = math.acos(max(-1, min(1, u.z))); az = math.atan2(u.y, u.x)
        if an < .175: return hexc('#050608')
        if an < .442: k = .5+.5*math.sin(az*16+math.sin(az*7)*2); return tuple(Vector(hexc('#a8c6c8')).lerp(Vector(hexc('#2c5560')), k*.75+.25*(an-.2)/.24))
        if an < .49: return hexc('#3a2426')
        q = .5+.5*math.sin(az*5+2*math.sin(an*4)); return tuple(Vector(hexc('#e9dccb')).lerp(Vector(hexc('#c9685f')), min(.9, .42*math.exp(-(an-.49)*6)+.20*q*min(1, (an-.49)*2)+.60*max(0, (an-1.0)/1.4))))
    A = [0, .09, .17, .18, .24, .31, .38, .435, .447, .485, .50, .56, .64, .74, .86, 1.0, 1.15, 1.3, 1.5, 1.7, 1.95, 2.25, 2.6, 2.9, P]; b.lathe([(R*math.sin(a) if 0 < a < P else 0, R*math.cos(a)) for a in A[::-1]], rot=(-90, 0, 0), color='#ffffff', mat='wet', seg=64, cf=cf); b.lathe([(.225, .455), (.17, .515), (.09, .545), (0, .553)], rot=(-90, 0, 0), color='#ffffff', mat='glass', seg=26)
    at = lambda an, az, h=.0: (math.sin(an)*math.cos(az)*(R+h), math.cos(an)*(R+h), math.sin(an)*math.sin(az)*(R+h))
    def vein(a0, an0, an1, r0, r1, turn, n=11, depth=0): # from the back towards the iris, thinner all the way, with side branches
        f = rnd.uniform(5, 9); ph = rnd.uniform(0, 6); w = rnd.uniform(.03, .075); pts = []; rs = []
        for i in range(n): k = i/(n-1); an = an0+(an1-an0)*k; az = a0+turn*k*k+w*math.sin(an*f+ph)/max(.45, math.sin(an)); r = r0+(r1-r0)*k; pts.append(at(an, az, r*.10)); rs.append(r)
        b.tube(pts, rs, ('#8e1014', '#a8181a', '#7a0c12')[int(ph) % 3], 'wet', seg=5)
        if depth < 2:
            for q in range(2 if depth == 0 else 1): k = rnd.uniform(.25, .7); an = an0+(an1-an0)*k; s = rnd.choice((-1, 1)); vein(a0+turn*k*k+w*math.sin(an*f+ph)/max(.45, math.sin(an)), an, max(an1+rnd.uniform(-.02, .25), .53), (r0+(r1-r0)*k)*.72, r1*.8, s*rnd.uniform(.22, .5), 7, depth+1)
    for i in range(23): vein(2*P*i/23+rnd.uniform(-.08, .08), 2.55, rnd.uniform(.52, .66), rnd.uniform(.0105, .0155), .0034, rnd.uniform(-.25, .25))
    b.tube([(0, -.46, 0), (.02, -.60, -.01), (.05, -.74, -.04), (.04, -.86, -.10)], [.085, .065, .048, .022], '#a8564c', 'wet', seg=9); [b.tube([(math.cos(a)*.05, -.47, math.sin(a)*.05), (math.cos(a)*.10+.02, -.60, math.sin(a)*.09), (math.cos(a+.5)*.13+.04, -.72-.05*i, math.sin(a+.5)*.12-.05)], [.016, .012, .005], '#8c1a1c', 'wet', seg=6) for i, a in enumerate((.4, 1.9, 3.3, 4.9))]; finish('junk_eye', b, floor=None, dist=.3, ang=60)
def chest4():
    s = open(f'{H}/m_house.py').read(); i = s.index('def chests():'); j = s.index('def lure():'); c = s[i:j]; k = c.index('for n, wood'); e = c.index(':\n', k); ns = dict(globals()); exec(compile(c[:k]+"for n, wood, met, tr in ((4, '#8d9398', '#4a4f55', '#fff3c0'),)"+c[e:], 'chest', 'exec'), ns); ns['chests']()
def boat11():  # 破霧靜音艦: matt grey, faceted, fog lamps, no mast
    reset(); b = B('Boat'); k = '#59636b'; k2 = '#3a4249'; w = '#cfd8dc'; gl = '#dff6ff'; L = 15.4; P_ = mb.hull(b, L, 4.5, 1.2, 1.5, 7, lambda q: {-1: w, -2: k2, 0: '#23282c', 1: '#23282c', 2: k2, 3: k, 4: k, 5: k, 6: w}[q], mat='vcol', inner='#59636b', th=.10, vee=.0, fine=3.2)
    mb.deck(b, P_, L, -.30, '#444c52', 38, .88, 'vcol')
    for wd, l, h, y, z, c in ((3.4, 5.2, 1.5, .8, -.28, k), (2.8, 3.8, 1.2, 1.0, 1.22, k2), (2.0, 2.2, .95, 1.3, 2.42, k)):
        bm = bmesh.new(); t = .74; v = [bm.verts.new((sx*wd/2*q, y+sy*l/2*q, z+zz)) for zz, q in ((0, 1), (h, t)) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        for f in ((0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)): bm.faces.new([v[i] for i in f])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bmesh.ops.bevel(bm, geom=bm.edges[:], offset=.05, segments=2, affect='EDGES'); b.put(bm, 'vcol', c, None, lambda f, l_: (0, 0)); q = (1+t)/2; m_ = z+h*.55
        b.box((wd*q*.86, .05, h*.30), (0, y+l/2*(1-(1-t)*.55)+.012, m_), (-math.degrees(math.atan2(l/2*(1-t), h)), 0, 0), color=gl, mat='neon', bevel=.01, seg=1); [b.box((.05, l*q*.70, h*.24), (s*(wd/2*(1-(1-t)*.55)+.012), y, m_), (0, s*-math.degrees(math.atan2(wd/2*(1-t), h)), 0), color=gl, mat='neon', bevel=.01, seg=1) for s in (-1, 1)]
    for s in (-1, 1):  # big fog lamps on arms, folded sonar wings
        b.tube([(s*1.2, 3.4, 1.1), (s*1.75, 3.9, 1.7)], .07, w, 'metal', seg=8); b.lathe([(0, 0), (.24, .02), (.34, .24), (.34, .34), (.30, .34), (0, .22)], (s*1.75, 3.9, 1.72), (-90, 0, 0), color=k2, mat='metal', seg=20); b.lathe([(.30, 0), (.2, .07), (0, .10)], (s*1.75, 4.22, 1.72), (-90, 0, 0), color='#fffbe6', mat='glow', seg=20); b.box((.10, 1.9, .9), (s*1.95, -2.9, .62), (0, s*24, 0), color=k2, mat='vcol', bevel=.03, seg=1); [b.box((.03, 1.6, .05), (s*(2.02+.0), -2.9, .40+.2*q), (0, s*24, 0), color='#8ff0ff', mat='glow', bevel=0) for q in range(3)]
    b.ball(.42, (0, 1.2, 3.55), (1, 1, .8), w, 'vcol', sub=3); b.tube([(0, 1.2, 3.8), (0, 1.2, 4.7)], [.03, .008], w, 'metal', seg=6); b.ball(.05, (0, 1.2, 4.72), color='#ff6a4a', mat='glow', sub=2); mb.aframe(b, -6.6, 3.0, 2.3, -.26, w, .3, .1); mb.strip(b, P_, '#8ff0ff', .80); mb.drum(b, -5.3, .32, 1.6, .32, '#3a4249', w); mb.crates(b, [(1.2, -4.0, 3), (-1.2, -4.1, -4)], -.28, ('#8a949b', '#59636b')); mb.rail(b, P_, w, .42, .60, .97, 8); finish('boat11', b, dist=1.3, ang=45)
def boat12():  # 鎏金獵鯨艦: dark red and gold, a great harpoon gun on the bow
    reset(); b = B('Boat'); r = '#6e1420'; r2 = '#8f1f2a'; g = '#e0ab3a'; k = '#241a20'; L = 15.6; P_ = mb.hull(b, L, 4.6, 1.25, 1.9, 7, lambda q: {-1: g, -2: r, 0: k, 1: k, 2: r, 3: r2, 4: r2, 5: g, 6: r}[q], mat='vcol', inner='#4a2a2e', th=.10, vee=.05, fine=2.5)
    mb.deck(b, P_, L, -.30, '#8a5a3a', 38, .88); GL = '#ffd98a'; mb.house(b, 3.2, 4.4, 1.4, 0, .4, -.28, r2, k, 6, 5, glass=GL, trim=g); mb.house(b, 2.8, 3.2, 1.2, 0, .7, 1.22, r2, k, 6, 4, glass=GL, trim=g); mb.house(b, 3.1, 1.8, 1.02, 0, 1.2, 2.50, r2, g, 7, 2, .58, .5, glass=GL, trim=g); mb.door(b, .8, -1.82, -.28, g)
    b.cyl(.42, 1.6, (0, -.6, 2.5), color=k, mat='vcol', r2=.36, seg=24); [b.lathe([(.43, 0), (.46, .05), (.43, .1)], (0, -.6, z), color=g, mat='gold', seg=24) for z in (2.9, 3.4, 3.9)]; mb.mast(b, 0, 1.4, 3.6, 2.4, g, 2.2); [mb.lamp(b, (x, 1.4, 5.15), .09, '#ffe2a0') for x in (-1.0, 1.0)]
    # harpoon gun
    b.lathe([(0, 0), (.62, 0), (.58, .10), (.34, .22), (.28, .7), (0, .7)], (0, 5.0, .82), color=k, mat='metal', seg=24); b.box((.62, 1.0, .5), (0, 4.9, 1.72), color=g, mat='gold', bevel=.08, seg=3); b.tube([(0, 5.2, 1.78), (0, 6.6, 2.02)], [.17, .13], k, 'metal', seg=16); [b.lathe([(.15, 0), (.21, .05), (.15, .10)], (0, 5.5+.45*i, 1.83+.077*i), (-80, 0, 0), color=g, mat='gold', seg=16) for i in range(3)]; b.tube([(0, 6.5, 2.0), (0, 7.5, 2.17)], .035, '#e9eef0', 'metal', seg=8); b.lathe([(0, 0), (.17, .10), (0, .60)], (0, 7.45, 2.16), (-80, 0, 0), color='#ff8a5a', mat='metal', seg=4); b.lathe([(.18, -.1), (.42, -.1), (.42, .1), (.18, .1)], (.55, 4.6, 1.5), (0, 90, 0), color='#d9c79a', mat='cloth', seg=20)
    for s in (-1, 1): mb.crane(b, s*1.35, -5.3, -.28, 1.7, math.radians(-90-s*18), 1.9, g); b.box((.26, 2.2, .5), (s*1.85, .2, 1.55), color='#e8dcc0', mat='vcol', bevel=.13, seg=3)
    ring_mark(b, M((0, -7.72, .55), (0, 0, 180)), .42); mb.strip(b, P_, '#ffcf6a', .72, .04, .93, .020); mb.rail(b, P_, g, .44, .46, .90, 10); mb.crates(b, [(.0, -4.4, 2), (.0, -5.6, -6)], -.28, ('#8f1f2a', '#e0ab3a')); [mb.lamp(b, (x, 2.75, 1.34), .08, '#ffe2a0') for x in (-1.2, -.4, .4, 1.2)]; finish('boat12', b, dist=1.3, ang=45)
def boat13():  # 歸墟方舟: black gold, sails of light, a 魚環 turning over the stern
    reset(); b = B('Boat'); k = '#0e0d12'; k2 = '#1c1a24'; g = '#e8b84a'; L = 15.8; P_ = mb.hull(b, L, 4.9, 1.35, 2.1, 7, lambda q: {-1: g, -2: k, 0: k, 1: k, 2: k, 3: k2, 4: k2, 5: k, 6: g}[q], mat='vcol', inner='#2a2734', th=.11, vee=.05, fine=2.3)
    mb.deck(b, P_, L, -.32, '#3a3440', 38, .88, 'vcol'); GL = '#ffe9a6'; mb.house(b, 3.3, 4.6, 1.42, 0, 1.0, -.30, k2, k, 6, 5, glass=GL, trim=g); mb.house(b, 2.9, 3.5, 1.24, 0, 1.3, 1.22, k2, k, 6, 4, glass=GL, trim=g); mb.house(b, 3.2, 1.9, 1.04, 0, 1.85, 2.54, k2, g, 7, 2, .58, .5, glass=GL, trim=g); mb.door(b, .8, -1.32, -.30, g)
    for s in (-1, 1):  # sails of light spread sideways like wings, so the view ahead and over the rail stays open
        A, T_, C_ = Vector((s*2.1, 2.6, .5)), Vector((s*4.3, 3.4, 5.4)), Vector((s*2.2, 5.6, .9)); b.tube([A, A.lerp(T_, .5)+Vector((s*.10, 0, 0)), T_], [.11, .08, .03], g, 'gold', seg=9)
        tip = [T_, C_+Vector((s*1.75, .7, 3.0)), C_+Vector((s*1.0, .8, 1.5)), C_]; [b.tube([A.lerp(T_, .04), q], [.045, .018], g, 'gold', seg=6) for q in tip[1:]]
        for q0, q1 in zip(tip, tip[1:]):
            for fl in (0, 1):
                f = lambda u, v, q0=q0, q1=q1, fl=fl: (lambda uu: A.lerp(q0.lerp(q1, uu), .05+.95*v)-(A-q0.lerp(q1, uu)).normalized()*(.16*math.sin(uu*P)*v)+Vector((0, .22*math.sin(uu*P)*v+.01*fl, 0)))(u if fl else 1-u); b.grid(f, 8, 8, '#8a6a2a', 'neon', cfuv=lambda u, v: tuple(Vector(hexc('#1a1420')).lerp(Vector(hexc('#ffcf5a')), .12+.62*v*abs(math.sin(u*P*2)))))
    b.tube([(0, 1.9, 3.66), (0, 1.9, 5.3)], [.06, .02], g, 'gold', seg=8); b.ball(.09, (0, 1.9, 5.36), color='#ff7a3a', mat='glow', sub=2)
    ring_mark(b, M((0, -6.4, 2.2)), 1.25); [b.tube([(s*1.5, -6.4, -.3), (s*1.62, -6.4, 1.0), (s*1.40, -6.4, 1.6)], [.12, .09, .05], g, 'gold', seg=9) for s in (-1, 1)]; b.lathe([(0, 0), (.4, 0), (.3, .3), (.12, .9), (0, 1.5)], (0, 6.9, 1.55), (-62, 0, 0), color=g, mat='gold', seg=8); [b.ball(.13, (s*.22, 7.05, 1.95), color='#ff4a3a', mat='glow', sub=2) for s in (-1, 1)]
    mb.strip(b, P_, '#ffcf5a', .80, .04, .93, .024); mb.strip(b, P_, '#ff7a3a', .58, .06, .88, .014); mb.rail(b, P_, g, .46, .46, .96, 10)
    for s in (-1, 1): [b.lathe([(0, 0), (.16, 0), (.18, .1), (.13, .2), (0, .24)], (s*1.95, y, .28), color=k, mat='metal', seg=12) for y in (-3.6, -1.8)]; mb.lamp(b, (s*1.35, 3.45, 1.36), .10, '#ffe9a6')
    finish('boat13', b, dist=1.3, ang=45)
if __name__ == '__main__':
    for n in sys.argv[sys.argv.index('--')+1:]: globals()[n]()

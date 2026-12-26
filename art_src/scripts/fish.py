import sys, os; sys.path.insert(0, os.path.dirname(__file__))
from imgio import *
import bpy, bmesh
R = os.path.join(os.path.dirname(__file__), '..', 'raw'); G = os.path.join(os.path.dirname(__file__), '..', '..', 'game', 'assets')
M = dict(
 mackerel=dict(disp=(2576, 1093), scale=.74, tw=2048,
  up=[(80,545),(130,500),(250,445),(400,395),(560,355),(850,312),(1100,305),(1300,318),(1490,340),(1700,392),(1900,455),(2080,508),(2200,535),(2250,552)],
  lo=[(80,590),(170,650),(300,710),(420,745),(560,775),(740,800),(900,815),(1100,815),(1300,800),(1510,768),(1700,712),(1900,645),(2050,598),(2150,585),(2250,572)]),
 bream=dict(disp=(2576, 1438), scale=.44, tw=2048,
  up=[(172,870),(200,800),(300,650),(440,530),(560,455),(700,395),(850,362),(1000,365),(1150,380),(1300,410),(1450,460),(1550,520),(1700,625),(1800,665),(1900,682),(1980,684),(2085,690)],
  lo=[(178,930),(230,990),(350,1035),(500,1080),(650,1115),(820,1138),(1000,1130),(1200,1115),(1350,1098),(1500,1040),(1700,940),(1850,890),(1950,885),(2085,868)]),
 flounder=dict(disp=(2576, 1438), scale=.17, tw=2048,
  up=[(110,745),(135,690),(200,635),(290,580),(400,500),(560,405),(750,325),(900,278),(1100,258),(1300,275),(1500,350),(1650,430),(1800,530),(1940,612),(2060,612),(2170,595)],
  lo=[(110,790),(200,880),(350,970),(500,1030),(650,1110),(850,1165),(1050,1190),(1250,1165),(1450,1110),(1650,1010),(1800,900),(1930,828),(2060,832),(2170,860)]),
 shrimp=dict(scale=.62, tw=2048), crab=dict(scale=.62, tw=1536, arch=.42),
 # ---- second layer (設計稿/20261213-3.jpeg). extra: boxes outside the body outline that are inflated too, glow: circles (x, y, r) that emit light
 jack=dict(disp=(2576, 1093), scale=.68, tw=1536,
  up=[(95,600),(115,565),(180,515),(250,480),(350,430),(480,385),(640,345),(800,322),(1000,316),(1200,318),(1400,345),(1600,395),(1800,455),(1960,505),(2080,525),(2160,540)],
  lo=[(95,625),(160,690),(250,740),(370,785),(520,820),(700,848),(900,860),(1100,858),(1300,838),(1500,765),(1700,690),(1900,625),(2050,605),(2160,595)]),
 angler=dict(disp=(2213, 1652), scale=.86, tw=1536, extra=[(200,330,600,500)], ek=1.0, glow=[(256,447,52)],
  up=[(270,1000),(400,640),(440,560),(560,450),(700,370),(850,325),(1000,325),(1150,350),(1300,420),(1450,530),(1600,660),(1700,735),(1800,745)],
  lo=[(270,1030),(340,1130),(450,1230),(600,1300),(750,1350),(950,1385),(1150,1360),(1350,1260),(1480,1110),(1560,1010),(1700,920),(1800,905)]),
 glass=dict(disp=(2576, 1438), scale=.80, tw=1536, crop=(0, 389, 2576, 1080), glow=[(852,840,14),(875,846,12),(897,848,12),(919,851,13),(941,851,14)]),
 slope=dict(disp=(2576, 1438), scale=.40, tw=1536,
  up=[(105,860),(130,810),(210,680),(310,570),(430,465),(560,390),(700,330),(850,300),(1000,292),(1200,305),(1400,365),(1560,430),(1700,520),(1800,610),(1960,650),(2060,645),(2140,655)],
  lo=[(110,915),(170,985),(300,1045),(440,1095),(600,1145),(800,1180),(1000,1190),(1200,1185),(1420,1155),(1600,1080),(1720,1000),(1800,925),(1950,885),(2060,890),(2140,885)]),
 grouper=dict(disp=(2576, 1438), scale=.66, tw=1536,
  up=[(45,790),(110,690),(150,655),(260,580),(400,510),(560,435),(740,375),(900,330),(1100,325),(1300,350),(1500,400),(1650,470),(1800,545),(1950,590),(2080,580),(2200,590)],
  lo=[(45,840),(130,900),(260,965),(420,1010),(600,1050),(800,1080),(1000,1105),(1200,1112),(1350,1095),(1480,1055),(1620,1000),(1780,915),(1900,880),(2050,880),(2200,870)]),
 eel=dict(disp=(2576, 1093), scale=.92, tw=1536,
  up=[(115,530),(180,490),(300,440),(420,418),(600,415),(750,430),(900,450),(1050,458),(1200,452),(1400,420),(1600,403),(1800,405),(2000,440),(2200,500),(2350,550),(2400,580)],
  lo=[(115,620),(200,645),(400,662),(560,668),(700,690),(850,722),(1000,732),(1150,725),(1280,705),(1400,675),(1600,625),(1800,592),(2000,590),(2200,595),(2400,595)]),
 lantern=dict(disp=(2576, 1093), scale=.50, tw=1536, extra=[(130,320,480,612)], ek=1.0, glow=[(203,533,68)],
  hole=[(60,425,290,680)], keepc=[(203,533,67)], keepb=[(177,461,230,475),(177,591,228,606),(184,425,222,463)],
  up=[(290,550),(330,540),(430,495),(500,468),(560,462),(700,452),(900,462),(1200,480),(1500,485),(1800,500),(2000,520),(2200,548),(2400,556),(2530,598)],
  lo=[(290,612),(400,625),(520,640),(700,655),(900,664),(1080,660),(1300,635),(1600,615),(1900,592),(2100,585),(2230,572),(2400,574),(2530,606)]),
 cuttle=dict(disp=(2576, 1438), scale=.70, tw=1536, glow=[(1095,480,128),(1299,547,47),(1222,648,50)]),
 mimic=dict(disp=(2213, 1652), scale=.78, tw=1536, glow=[(1495,605,40)]),
 diver=dict(disp=(2576, 1438), scale=.74, tw=1536, extra=[(500,90,1345,300),(690,925,1210,1420)], ek=.9, glow=[(328,567,26),(396,565,26)],
  up=[(105,530),(150,430),(230,330),(380,262),(500,270),(600,320),(680,380),(850,320),(1000,320),(1200,350),(1400,420),(1650,560),(1800,570),(1900,560),(2030,610)],
  lo=[(110,560),(210,765),(300,800),(420,815),(560,900),(700,960),(900,935),(1100,930),(1250,900),(1450,870),(1650,770),(1800,745),(1920,740),(2030,680)]))
def poisson(mask, it=2600):
    u = np.zeros(mask.shape); w = 1.94; yy, xx = np.mgrid[0:mask.shape[0], 0:mask.shape[1]]; m = mask.copy(); m[0] = m[-1] = False; m[:, 0] = m[:, -1] = False
    cb = [m & ((yy+xx) % 2 == i) for i in (0, 1)]
    for _ in range(it//4):
        for c in cb:
            n = np.zeros_like(u); n[1:-1, 1:-1] = u[:-2, 1:-1]+u[2:, 1:-1]+u[1:-1, :-2]+u[1:-1, 2:]
            u = np.where(c, u+w*((n+4)/4-u), u)
    return np.sqrt(np.maximum(u, 0)/2)
def build(name):
    P = M[name]; a = load(f'{R}/fish_{name}.jpg')[..., :3]; H, W = a.shape[:2]; q = W/P['disp'][0] if 'disp' in P else 1; yy, xx = np.mgrid[0:H, 0:W]; xx = xx/q; yy = yy/q
    inb = lambda b: (xx >= b[0]) & (yy >= b[1]) & (xx < b[2]) & (yy < b[3])
    bg = np.median(np.concatenate([a[:20].reshape(-1, 3), a[-20:].reshape(-1, 3), a[:, :20].reshape(-1, 3), a[:, -20:].reshape(-1, 3)]), 0)
    key = (np.minimum(a[..., 0], a[..., 2])-a[..., 1])/(min(bg[0], bg[2])-bg[1]) if bg[0] > .6 else (a[..., 1]-np.maximum(a[..., 0], a[..., 2]))/(bg[1]-max(bg[0], bg[2]))
    dist = np.linalg.norm(a-bg, axis=-1)
    al = np.clip((dist-.10)/.22, 0, 1)*np.clip((.86-key)/.5, 0, 1)
    al = blur(al, .8); al = np.clip((al-.25)/.5, 0, 1)
    if 'crop' in P: al *= inb(P['crop'])
    if 'hole' in P: # painted halo around a lamp: keep only the lamp itself
        cut = np.any([inb(b) for b in P['hole']], 0); ok = np.any([(xx-c[0])**2+(yy-c[1])**2 < c[2]**2 for c in P['keepc']]+[inb(b) & (key < .45) for b in P['keepb']], 0); al = np.where(cut, np.where(ok, np.maximum(al, ok*1.), 0), al)
    gl = np.zeros((H, W), np.float32)
    for c in P.get('glow', []): gl = np.maximum(gl, np.clip((c[2]-np.sqrt((xx-c[0])**2+(yy-c[1])**2))/6+.5, 0, 1))
    # drop specks far from the animal: keep pixels connected (coarsely) to the large mass
    big = blur((al > .5).astype(np.float32), 14) > .02; al *= big
    ys, xs = np.where(al > .5); pad = 10; y0, y1, x0, x1 = max(ys.min()-pad, 0), min(ys.max()+pad, H), max(xs.min()-pad, 0), min(xs.max()+pad, W)
    # despill, then bleed interior colour outwards
    c = a.copy()
    if bg[0] > .6: sp = np.maximum(np.minimum(c[..., 0], c[..., 2])-np.maximum(c[..., 1], .0), 0)*(key > .12); c[..., 0] -= sp*.9; c[..., 2] -= sp*.9
    else: c[..., 1] = np.minimum(c[..., 1], np.maximum(c[..., 0], c[..., 2])*1.02)
    c = c[y0:y1, x0:x1]; al = al[y0:y1, x0:x1]; h, w = al.shape; tw = P['tw']; th = int(round(tw*h/w/4))*4
    solid = (al > .97).astype(np.float32)
    col = c*solid[..., None]; ws = solid.copy(); fill = c*solid[..., None]; fw = solid.copy()
    for r in (2, 6, 20, 70):
        b = blur(np.concatenate([col, ws[..., None]], -1), r); k = b[..., 3:]; e = np.where(k > 1e-3, b[..., :3]/np.maximum(k, 1e-3), 0); m = (fw < .5) & (k[..., 0] > 1e-3); fill[m] = e[m]; fw[m] = 1
    fill[fw < .5] = c[solid > 0].mean(0)
    tex = resize(np.concatenate([fill, al[..., None]], -1), tw, th); save(f'{G}/textures/fish_{name}.png', tex)
    lum = tex[..., :3].mean(-1); hp = blur(lum, .8)-blur(lum, 6); hh = hp*1.6+(blur(lum, 5)-blur(lum, 30))*.5
    nm = normal_from_height(hh*7, 1., False); nm[..., 2] = resize(gl[y0:y1, x0:x1], tw, th) if 'glow' in P else nm[..., 2]; save(f'{G}/textures/fish_{name}_n.png', resize(nm, tw//2, th//2))
    # thickness field on coarse grid
    gw = 230; gh = int(gw*h/w); A = resize(al, gw, gh); mask = A > .5
    if 'up' in P:
        sx = W/P['disp'][0]; f = lambda pts: np.array([((x*sx-x0)*gw/w, (y*sx-y0)*gh/h) for x, y in pts])
        U, L = f(P['up']), f(P['lo']); X = np.arange(gw)+.5; Y = (np.arange(gh)+.5)[:, None]
        body = (Y > np.interp(X, U[:, 0], U[:, 1])) & (Y < np.interp(X, L[:, 0], L[:, 1])) & (X > U[0, 0]) & (X < U[-1, 0]) & (blur(A, 1) > .35)
        T = poisson(body)*P['scale']
        if 'extra' in P:
            ex = np.any([(X*w/gw+x0 >= b[0]*sx) & (X*w/gw+x0 < b[2]*sx) & (Y*h/gh+y0 >= b[1]*sx) & (Y*h/gh+y0 < b[3]*sx) for b in P['extra']], 0) & mask; T = np.maximum(T, poisson(ex)*P.get('ek', 1)); body = body | ex
        T = blur(T.astype(np.float32), 1.2)
    else: T = blur((poisson(mask)*P['scale']).astype(np.float32), .7); body = T > 2
    T = np.maximum(T, .16)
    keep = blur(A, 1.) > .02
    # build two sheets
    bm = bmesh.new(); idx = {}
    asp = h/w
    def vert(i, j, s):
        k = (i, j, s)
        if k not in idx:
            x = i/gw-.5; z = (.5-j/gh)*asp; t = T[min(j, gh-1), min(i, gw-1)]/gw
            r2 = x*x+(z+.02)**2; y = -s*t; y += P.get('arch', 0)*max(r2-.03, 0)*.9 if 'arch' in P else 0
            idx[k] = bm.verts.new((x, y, z))
        return idx[k]
    for j in range(gh):
        for i in range(gw):
            if keep[j, i]:
                bm.faces.new([vert(i, j, 1), vert(i, j+1, 1), vert(i+1, j+1, 1), vert(i+1, j, 1)])
                bm.faces.new([vert(i, j, -1), vert(i+1, j, -1), vert(i+1, j+1, -1), vert(i, j+1, -1)])
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free(); ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob)
    bpy.context.view_layer.objects.active = ob; ob.select_set(True)
    md = ob.modifiers.new('d', 'DECIMATE'); md.ratio = 9000/len(me.polygons)/2; bpy.ops.object.modifier_apply(modifier='d')
    me = ob.data; uv = me.uv_layers.new(name='UVMap'); ca = me.color_attributes.new('Color', 'FLOAT_COLOR', 'POINT')
    co = np.empty(len(me.vertices)*3, np.float32); me.vertices.foreach_get('co', co); co = co.reshape(-1, 3)
    li = np.empty(len(me.loops), np.int32); me.loops.foreach_get('vertex_index', li)
    U = co[:, 0]+.5; V = co[:, 2]/asp+.5; uvs = np.stack([U, V], -1)[li]; uv.data.foreach_set('uv', uvs.ravel())
    gi = np.clip((U*gw).astype(int), 0, gw-1); gj = np.clip(((1-V)*gh).astype(int), 0, gh-1); bd = blur(body.astype(np.float32), 1.5)[gj, gi]
    no = np.empty(len(me.vertices)*3, np.float32); me.vertices.foreach_get('normal', no); no = no.reshape(-1, 3)
    cc = np.stack([bd, (no[:, 1] < 0).astype(np.float32), np.clip(T[gj, gi]/T.max(), 0, 1), np.ones(len(co))], -1); ca.data.foreach_set('color', cc.ravel())
    for p in me.polygons: p.use_smooth = True
    print(name, 'tris', sum(len(p.vertices)-2 for p in me.polygons), 'asp', round(asp, 3), 'tex', tw, th, 'Tmax', T.max())
    bpy.ops.object.select_all(action='DESELECT'); ob.select_set(True)
    bpy.ops.export_scene.gltf(filepath=f'{G}/models/fish_{name}.glb', use_selection=True, export_materials='NONE', export_vertex_color='ACTIVE', export_all_vertex_colors=True, export_yup=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
for n in sys.argv[sys.argv.index('--')+1:]: build(n)

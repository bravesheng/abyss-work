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
 shrimp=dict(scale=.62, tw=2048), crab=dict(scale=.62, tw=1536, arch=.42))
def poisson(mask, it=2600):
    u = np.zeros(mask.shape); w = 1.94; yy, xx = np.mgrid[0:mask.shape[0], 0:mask.shape[1]]; m = mask.copy(); m[0] = m[-1] = False; m[:, 0] = m[:, -1] = False
    cb = [m & ((yy+xx) % 2 == i) for i in (0, 1)]
    for _ in range(it//4):
        for c in cb:
            n = np.zeros_like(u); n[1:-1, 1:-1] = u[:-2, 1:-1]+u[2:, 1:-1]+u[1:-1, :-2]+u[1:-1, 2:]
            u = np.where(c, u+w*((n+4)/4-u), u)
    return np.sqrt(np.maximum(u, 0)/2)
def build(name):
    P = M[name]; a = load(f'{R}/fish_{name}.jpg')[..., :3]; H, W = a.shape[:2]
    bg = np.median(np.concatenate([a[:20].reshape(-1, 3), a[-20:].reshape(-1, 3), a[:, :20].reshape(-1, 3), a[:, -20:].reshape(-1, 3)]), 0)
    key = (np.minimum(a[..., 0], a[..., 2])-a[..., 1])/(min(bg[0], bg[2])-bg[1]) if bg[0] > .6 else (a[..., 1]-np.maximum(a[..., 0], a[..., 2]))/(bg[1]-max(bg[0], bg[2]))
    dist = np.linalg.norm(a-bg, axis=-1)
    al = np.clip((dist-.10)/.22, 0, 1)*np.clip((.86-key)/.5, 0, 1)
    al = blur(al, .8); al = np.clip((al-.25)/.5, 0, 1)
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
    nm = normal_from_height(hh*7, 1., False); save(f'{G}/textures/fish_{name}_n.png', resize(nm, tw//2, th//2))
    # thickness field on coarse grid
    gw = 230; gh = int(gw*h/w); A = resize(al, gw, gh); mask = A > .5
    if 'up' in P:
        sx = W/P['disp'][0]; f = lambda pts: np.array([((x*sx-x0)*gw/w, (y*sx-y0)*gh/h) for x, y in pts])
        U, L = f(P['up']), f(P['lo']); X = np.arange(gw)+.5; Y = (np.arange(gh)+.5)[:, None]
        body = (Y > np.interp(X, U[:, 0], U[:, 1])) & (Y < np.interp(X, L[:, 0], L[:, 1])) & (X > U[0, 0]) & (X < U[-1, 0]) & (blur(A, 1) > .35)
        T = poisson(body)*P['scale']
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

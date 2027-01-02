"""Small modelling kit: beveled planks, lathes, tubes, rocks -> one mesh with UV, colour(RGB)+AO(A)."""
import bpy, bmesh, numpy as np, math, os, random
from mathutils import Vector, Matrix, noise
G = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'game', 'assets', 'models')
rnd = random.Random(3)
def hexc(h):
    if not isinstance(h, str): return tuple(h)
    h = h.lstrip('#'); c = [int(h[i:i+2], 16)/255 for i in (0, 2, 4)]
    return tuple(x/12.92 if x <= .04045 else ((x+.055)/1.055)**2.4 for x in c)
def mul(c, k): return tuple(x*k for x in c)
def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene; s.render.engine = 'CYCLES'; s.cycles.samples = 48; s.cycles.device = 'CPU'
    s.world = bpy.data.worlds.new('w'); s.world.light_settings.distance = .9
def M(loc=(0, 0, 0), rot=(0, 0, 0), sc=(1, 1, 1)):
    from mathutils import Euler
    return Matrix.Translation(loc) @ Euler([math.radians(a) for a in rot]).to_matrix().to_4x4() @ Matrix.Diagonal((*sc, 1))
class B:
    MATS = ('vcol', 'wood', 'rock', 'leaf', 'cloth', 'metal', 'glow')
    def __init__(s, name):
        s.name = name; s.bm = bmesh.new(); s.uv = s.bm.loops.layers.uv.new('UVMap'); s.co = s.bm.loops.layers.float_color.new('Color'); s.used = []
    def _mi(s, m):
        if m not in s.used: s.used.append(m)
        return s.used.index(m)
    def put(s, bm, mat, color, xf=None, uvf=None, smooth=True, cf=None):
        """merge temp bmesh. uvf(face,loop)->uv in local space, cf(co)->colour"""
        mi = s._mi(mat); vm = {}; c0 = hexc(color) if isinstance(color, str) else color
        for v in bm.verts: vm[v] = s.bm.verts.new((xf @ v.co) if xf else v.co)
        flip = xf is not None and xf.to_3x3().determinant() < 0
        src = bm.loops.layers.uv.active
        for f in bm.faces:
            ls = list(f.loops); order = ls[::-1] if flip else ls
            try: nf = s.bm.faces.new([vm[l.vert] for l in order])
            except ValueError: continue
            nf.material_index = mi; nf.smooth = smooth if isinstance(smooth, bool) else f.smooth
            for l, nl in zip(order, nf.loops):
                nl[s.uv].uv = uvf(f, l) if uvf else (l[src].uv if src else (l.vert.co.x, l.vert.co.y))
                c = cf(l.vert.co) if cf else c0; nl[s.co] = (*c[:3], 1)
        bm.free()
    def box(s, size, loc=(0, 0, 0), rot=(0, 0, 0), color='#ffffff', mat='wood', bevel=.012, seg=2, cuts=0, xf=None, jitter=0, cf=None):
        bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1)
        ax = int(np.argmax(size)); sz = Vector(size)
        for v in bm.verts: v.co = Vector((v.co.x*sz.x, v.co.y*sz.y, v.co.z*sz.z))
        if cuts:
            es = [e for e in bm.edges if abs((e.verts[0].co-e.verts[1].co)[ax]) > sz[ax]*.9]; bmesh.ops.subdivide_edges(bm, edges=es, cuts=cuts, use_grid_fill=True)
        if bevel: 
            ed = [e for e in bm.edges if e.calc_face_angle(0) > .5]; bmesh.ops.bevel(bm, geom=ed, offset=min(bevel, min(size)*.45), segments=seg, profile=.6, affect='EDGES')
        if jitter:
            for v in bm.verts: v.co += Vector([rnd.uniform(-jitter, jitter) for _ in range(3)])*(1 if bevel > .02 else .6)
        k = rnd.randrange(8); u0 = rnd.random(); oth = [i for i in (0, 1, 2) if i != ax]; w = max(size[oth[0]], size[oth[1]])
        def uvf(f, l):
            n = f.normal; c = l.vert.co; a = max(oth, key=lambda i: size[i]) if abs(n[ax]) < .7 and abs(n[max(oth, key=lambda i: size[i])]) < .8 else min(oth, key=lambda i: size[i])
            v = (c[a]/max(w, .02)+.5); return (u0+c[ax]/1.7, (k+.12+.76*v)/8)
        t = rnd.uniform(.86, 1.1); c = hexc(color); s.put(bm, mat, mul(c, t) if mat == 'wood' else c, (xf or Matrix())@M(loc, rot), uvf, cf=cf)
    def cyl(s, r, h, loc=(0, 0, 0), rot=(0, 0, 0), color='#ffffff', mat='wood', r2=None, seg=14, bevel=.01, rings=1, xf=None, cf=None):
        r2 = r if r2 is None else r2; b = min(bevel, r*.4, h*.3, max(r2, .004)*.4)
        pr = [(0, 0), (r-b, 0), (r, b)]+[(r+(r2-r)*i/rings, h*i/rings) for i in range(1, rings)]+[(r2, h-b), (r2-b, h), (0, h)]
        s.lathe(pr, loc, rot, color, mat, seg, xf, cf)
    def lathe(s, pr, loc=(0, 0, 0), rot=(0, 0, 0), color='#ffffff', mat='vcol', seg=20, xf=None, cf=None, sc=(1, 1, 1)):
        bm = bmesh.new(); uv = bm.loops.layers.uv.new('u'); rows = []; k = rnd.randrange(8)
        for r, z in pr: rows.append([bm.verts.new((0, 0, z))] if r < 1e-5 else [bm.verts.new((r*math.cos(2*math.pi*i/seg), r*math.sin(2*math.pi*i/seg), z)) for i in range(seg)])
        L = [0]
        for a, b in zip(pr, pr[1:]): L.append(L[-1]+math.hypot(a[0]-b[0], a[1]-b[1]))
        for j in range(len(pr)-1):
            A, Bq = rows[j], rows[j+1]
            for i in range(seg):
                i1 = (i+1) % seg; q = [(A, i, j), (A, i1, j), (Bq, i1, j+1), (Bq, i, j+1)]; vs = []; us = []
                for n, (R, ii, jj) in enumerate(q):
                    v = R[0] if len(R) == 1 else R[ii]
                    if v in vs: continue
                    vs.append(v); uu = i+(1 if n in (1, 2) else 0); us.append((L[jj]/1.7, (k+.1+.8*abs((uu/seg*2) % 2-1))/8 if mat == 'wood' else uu/seg))
                if len(vs) < 3: continue
                f = bm.faces.new(vs)
                for l, u in zip(f.loops, us): l[uv].uv = u
        s.put(bm, mat, color, (xf or Matrix())@M(loc, rot, sc), cf=cf)
    def tube(s, pts, r, color='#ffffff', mat='vcol', seg=8, xf=None, cf=None, closed=False, cap=True):
        P = [Vector(p) for p in pts]; n = len(P); rs = r if hasattr(r, '__len__') else [r]*n
        bm = bmesh.new(); uv = bm.loops.layers.uv.new('u'); rows = []; up = Vector((0, 0, 1)); L = 0; Ls = []
        for i, p in enumerate(P):
            t = ((P[(i+1) % n]-P[i-1]) if closed else (P[min(i+1, n-1)]-P[max(i-1, 0)])).normalized()
            if abs(t.dot(up)) > .95: up = Vector((1, 0, 0)) if abs(t.x) < .9 else Vector((0, 1, 0))
            a = t.cross(up).normalized(); b = a.cross(t); up = b
            rows.append([bm.verts.new(p+(a*math.cos(2*math.pi*k/seg)+b*math.sin(2*math.pi*k/seg))*rs[i]) for k in range(seg)]); Ls.append(L); L += (P[(i+1) % n]-p).length
        k0 = rnd.randrange(8)
        for i in range(n if closed else n-1):
            i1 = (i+1) % n; e = Ls[i1] if i1 else L
            for k in range(seg):
                k1 = (k+1) % seg; f = bm.faces.new([rows[i1][k], rows[i1][k1], rows[i][k1], rows[i][k]])
                g = lambda q: (k0+.1+.8*abs((q/seg*2) % 2-1))/8 if mat == 'wood' else q/seg
                for l, u in zip(f.loops, ((e, g(k)), (e, g(k+1)), (Ls[i], g(k+1)), (Ls[i], g(k)))): l[uv].uv = (u[0]/1.7, u[1])
        if cap and not closed: bm.faces.new(rows[0]); bm.faces.new(rows[-1][::-1])
        s.put(bm, mat, color, xf, cf=cf)
    def ball(s, r, loc=(0, 0, 0), sc=(1, 1, 1), color='#ffffff', mat='vcol', sub=3, rot=(0, 0, 0), xf=None, cf=None, fn=None):
        bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r)
        if fn:
            for v in bm.verts: v.co = fn(v.co.copy())
        s.put(bm, mat, color, (xf or Matrix())@M(loc, rot, sc), lambda f, l: (l.vert.co.x*.8+.5, l.vert.co.z*.8+.5), cf=cf)
    def rock(s, r, loc=(0, 0, 0), sc=(1, 1, .75), rot=(0, 0, 0), color='#b9aa94', sub=3, seed=0, facets=9, rough=.16):
        rr = random.Random(seed); pl = []
        for _ in range(facets):
            n = Vector([rr.gauss(0, 1) for _ in range(3)]).normalized(); pl.append((n, rr.uniform(.62, .88)))
        o = Vector((seed*3.1, seed*1.7, 0))
        def fn(p):
            u = p.normalized(); q = u*(1+noise.noise(u*1.6+o)*rough*2)
            for n, d in pl:
                k = q.dot(n)
                if k > d: q -= n*(k-d)*.93
            return (q+u*noise.noise(u*5+o)*rough*.28)*r
        s.ball(1, loc, sc, color, 'rock', sub, rot, fn=fn)
    def grid(s, fn, nu, nv, color='#ffffff', mat='cloth', xf=None, cfuv=None, two=False, uvs=(1, 1)):
        bm = bmesh.new(); uv = bm.loops.layers.uv.new('u'); V = [[bm.verts.new(fn(i/nu, j/nv)) for i in range(nu+1)] for j in range(nv+1)]
        mi = s._mi(mat); c0 = hexc(color); xf = xf or Matrix(); W = [[s.bm.verts.new(xf@v.co) for v in r] for r in V]
        for j in range(nv):
            for i in range(nu):
                q = [(i, j), (i+1, j), (i+1, j+1), (i, j+1)]; f = s.bm.faces.new([W[b][a] for a, b in q]); f.material_index = mi; f.smooth = True
                for l, (a, b) in zip(f.loops, q): l[s.uv].uv = (a/nu*uvs[0], b/nv*uvs[1]); l[s.co] = (*(cfuv((i+.5)/nu, (j+.5)/nv) if cfuv else c0), 1)
        bm.free()
    def text(s, t, size, loc, rot, color, depth=.012, mat='vcol', bold=.018):
        fp = os.path.join(bpy.utils.resource_path('LOCAL'), 'datafiles', 'fonts', 'Noto Sans CJK Regular.woff2')
        cu = bpy.data.curves.new('t', 'FONT'); cu.body = t; cu.size = size; cu.extrude = depth; cu.offset = size*bold; cu.font = bpy.data.fonts.load(fp); cu.align_x = 'CENTER'; cu.align_y = 'CENTER'; cu.resolution_u = 3
        ob = bpy.data.objects.new('t', cu); bpy.context.scene.collection.objects.link(ob); dg = bpy.context.evaluated_depsgraph_get(); me = bpy.data.meshes.new_from_object(ob.evaluated_get(dg)); bm = bmesh.new(); bm.from_mesh(me); s.put(bm, mat, color, M(loc, rot), lambda f, l: (0, 0), smooth=False); bpy.data.objects.remove(ob)
    def done(s, origin=(0, 0, 0), parent=None, ratio=None, weld=True):
        if weld: bmesh.ops.remove_doubles(s.bm, verts=s.bm.verts, dist=1e-5)
        me = bpy.data.meshes.new(s.name); s.bm.to_mesh(me); s.bm.free(); ob = bpy.data.objects.new(s.name, me); bpy.context.scene.collection.objects.link(ob)
        for m in s.used: me.materials.append(bpy.data.materials.get(m) or bpy.data.materials.new(m))
        me.color_attributes.active_color = me.color_attributes['Color']; me.color_attributes.render_color_index = 0
        me.transform(Matrix.Translation(-Vector(origin))); ob.location = Vector(origin)-(Vector(parent['org']) if parent else Vector()); ob['org'] = list(origin)
        if parent: ob.parent = parent
        if ratio:
            bpy.context.view_layer.objects.active = ob; m = ob.modifiers.new('d', 'DECIMATE'); m.ratio = ratio; bpy.ops.object.modifier_apply(modifier='d')
        return ob
def smooth_angle(obs, deg=38):
    for o in obs:
        bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active = o; bpy.ops.object.shade_smooth_by_angle(angle=math.radians(deg))
        for m in list(o.modifiers): bpy.ops.object.modifier_apply(modifier=m.name)
def bake(obs, dist=.9, floor=None, gain=1.0, lo=.3):
    sc = bpy.context.scene; sc.world.light_settings.distance = dist; fl = None
    if floor is not None:
        me = bpy.data.meshes.new('f'); me.from_pydata([(-50, -50, floor), (50, -50, floor), (50, 50, floor), (-50, 50, floor)], [], [(0, 1, 2, 3)]); fl = bpy.data.objects.new('f', me); sc.collection.objects.link(fl)
    sc.render.bake.target = 'VERTEX_COLORS'
    for o in obs:
        me = o.data; col = me.color_attributes['Color']; ao = me.color_attributes.new('AO', 'FLOAT_COLOR', 'CORNER'); me.color_attributes.active_color = ao
        bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active = o; bpy.ops.object.bake(type='AO')
        n = len(me.loops); a = np.empty(n*4, np.float32); ao.data.foreach_get('color', a); c = np.empty(n*4, np.float32); col.data.foreach_get('color', c); a = a.reshape(-1, 4); c = c.reshape(-1, 4); c[:, 3] = np.clip(np.clip(a[:, 0], 0, 1)**gain, lo, 1)
        col.data.foreach_set('color', c.ravel()); me.color_attributes.remove(me.color_attributes['AO']); me.color_attributes.active_color = me.color_attributes['Color']; me.color_attributes.render_color_index = 0
    if fl: bpy.data.objects.remove(fl)
def export(name, obs):
    bpy.ops.object.select_all(action='DESELECT')
    for o in obs: o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=f'{G}/{name}.glb', use_selection=True, export_materials='EXPORT', export_vertex_color='ACTIVE', export_all_vertex_colors=True, export_yup=True, export_animations=False, export_extras=False)
    print('MODEL', name, 'tris', sum(len(p.vertices)-2 for o in obs for p in o.data.polygons), 'objs', len(obs))
def finish(name, b, floor=0, dist=.9, ang=38, gain=1.):
    o = b.done(); smooth_angle([o], ang); bake([o], dist, floor, gain); export(name, [o])

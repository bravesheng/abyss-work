import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from imgio import *
import bpy, json
G = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'game', 'assets')
S = 240.; N = 961; ax = np.linspace(-S/2, S/2, N); X, Z = np.meshgrid(ax, ax)
def fbm(seed, L, oct=5, gain=.5):
    r = np.random.default_rng(seed); o = np.zeros((N, N)); a = 1
    for k in range(oct):
        n = int(S/L*2**k)+3; g = r.normal(size=(n+1, n+1)); u = (ax+S/2)/S*(n-1); i = np.minimum(u.astype(int), n-2); f = u-i; f = f*f*f*(f*(f*6-15)+10)
        A = g[i][:, i]*(1-f)[:, None]*(1-f)[None]+g[i+1][:, i]*f[:, None]*(1-f)[None]+g[i][:, i+1]*(1-f)[:, None]*f[None]+g[i+1][:, i+1]*f[:, None]*f[None]; o += A*a; a *= gain
    return o
ss = lambda a, b, x: (lambda t: t*t*(3-2*t))(np.clip((x-a)/(b-a), 0, 1))
th = np.arctan2(Z, X); r = np.hypot(X, Z*1.08)
R = 45+4.5*np.sin(2*th+.5)+3.2*np.sin(3*th+2.1)+1.8*np.sin(5*th+.4)+fbm(1, 26, 3)*1.6
R -= 7*np.exp(-((th-1.5)/.42)**2)           # southern cove for the dock
d = R-r
land = 1.75*(1-np.exp(-np.maximum(d, 0)/8.5))+ss(9, 26, d)*(1.1+.55*fbm(2, 22, 3))
sea = -(np.maximum(-d, 0)*.085+np.maximum(-d-9, 0)**1.45*.028)
h = np.where(d > 0, land, sea)+fbm(3, 9, 4)*.10*ss(-60, -4, d)*(1-.6*ss(-4, 6, d)*(1-ss(6, 14, d)))
# hill with terraced cliffs
hx, hz = 19., -17.; q = np.hypot((X-hx)*.95, (Z-hz)*1.05)+fbm(4, 14, 4)*2.0; hill = 11.5*np.exp(-(q/12.5)**2.6)+3.0*np.exp(-(np.hypot(X+17, Z+13)/12)**2)
st = 2.6; b = hill/st; fr = b-np.floor(b); hill = (np.floor(b)+ss(.32, .92, fr))*st*.78+hill*.22; h += hill*ss(-3, 6, d)
# rocky reef east
reef = np.exp(-(np.hypot((X-52)/16, (Z-2)/11))**2); h += reef*(1.6+1.9*np.maximum(fbm(5, 8, 4), -.3))*ss(-26, -3, d)*(1-ss(-3, 1, d))
def flat(x, z, y, r0, r1):
    global h; w = 1-ss(r0, r1, np.hypot(X-x, Z-z)); h = h*(1-w)+y*w
P = dict(stall=(-10., 25.5, 1.75, 4.2, 8.5), camp=(9.5, 22.5, 1.85, 3, 7), spawn=(0., 16., 2.0, 3, 9), light=(19., -17., 9.6, 3.6, 7.5), house=(-14.5, 10.5, 2.75, 4.9, 8.6), guild=(-16.5, -8.5, 4.7, 6.4, 9.6), aqua=(21.5, 8.5, 2.95, 5.7, 8.8), sushi=(24.5, 23.0, 2.45, 6.9, 10.2))
for k in P: flat(*P[k])
# trail from spawn to the lighthouse
wp = np.array([(0, 22), (1, 12), (4, 2), (3, -8), (-1, -17), (4, -26), (13, -26), (17, -20)], float); path = np.full((N, N), 99.); hp = None
from math import ceil
C = []
for i in range(len(wp)-1):
    p0, p1, p2, p3 = wp[max(i-1, 0)], wp[i], wp[i+1], wp[min(i+2, len(wp)-1)]
    for t in np.linspace(0, 1, 26, endpoint=False): C.append(.5*((2*p1)+(p2-p0)*t+(2*p0-5*p1+4*p2-p3)*t*t+(3*p1-p0-3*p2+p3)*t**3))
C = np.array(C+[wp[-1]]); samp = lambda x, z: h[int(round((z+S/2)/S*(N-1))), int(round((x+S/2)/S*(N-1)))]
ph = np.array([samp(*c) for c in C]); k = np.hanning(61); k /= k.sum(); ph = np.convolve(np.pad(ph, 30, 'edge'), k, 'valid'); best = np.zeros((N, N))
for c, y in zip(C, ph): e = np.hypot(X-c[0], Z-c[1]); m = e < path; path = np.where(m, e, path); best = np.where(m, y, best)
w = 1-ss(1.2, 4.6, path); h = h*(1-w)+best*w
for ps in ([(3.4, -3.5), (-1.5, -4.2), (-6, -6.2), (-11, -7.6)], [(1.0, 12.0), (7, 13.2), (12.5, 12.4), (17, 10.4)], [(6.0, 19.0), (11.0, 18.6), (15.5, 20.6), (19.0, 22.0)]):  # side trails to 獵魚公會, 水族館 and 壽司店
    q = np.array(ps, float); t = np.linspace(0, len(q)-1, 70); xs, zs = np.interp(t, range(len(q)), q[:, 0]), np.interp(t, range(len(q)), q[:, 1]); k3 = np.hanning(15); k3 /= k3.sum(); xs = np.convolve(np.pad(xs, 7, 'edge'), k3, 'valid'); zs = np.convolve(np.pad(zs, 7, 'edge'), k3, 'valid'); ys = np.array([samp(a, c) for a, c in zip(xs, zs)]); k4 = np.hanning(31); k4 /= k4.sum(); ys = np.convolve(np.pad(ys, 15, 'edge'), k4, 'valid'); e2 = np.full((N, N), 99.); h2 = np.zeros((N, N))
    for a, c, y in zip(xs, zs, ys): e = np.hypot(X-a, Z-c); m = e < e2; e2 = np.where(m, e, e2); h2 = np.where(m, y, h2)
    w = 1-ss(1.0, 3.8, e2); h = h*(1-w)+h2*w; path = np.minimum(path, e2)
# 渡劫臺 on the very top, reached by steps that wind up from the lighthouse terrace (same points in scripts/world.gd)
wp2 = np.array([(17, -20), (15.2, -21.9), (12.4, -22.7), (9.9, -21.9), (9.6, -19.6)], float); top = 13.2; p2 = np.full((N, N), 99.); b2 = np.zeros((N, N)); C2 = []
for i in range(len(wp2)-1):
    q0, q1, q2, q3 = wp2[max(i-1, 0)], wp2[i], wp2[i+1], wp2[min(i+2, len(wp2)-1)]
    for t in np.linspace(0, 1, 30, endpoint=False): C2.append(.5*((2*q1)+(q2-q0)*t+(2*q0-5*q1+4*q2-q3)*t*t+(3*q1-q0-3*q2+q3)*t**3))
C2 = np.array(C2+[wp2[-1]]); sl2 = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(C2, axis=0).T))]); sl2 /= sl2[-1]
for c, u in zip(C2, sl2): e = np.hypot(X-c[0], Z-c[1]); m = e < p2; p2 = np.where(m, e, p2); b2 = np.where(m, 9.6+(top-9.6)*u, b2)
flat(*P['light']); w = 1-ss(.95, 2.6, p2); h = h*(1-w)+b2*w; flat(9.6, -16.6, top, 3.2, 4.9); path = np.minimum(path, p2)
h = blur(h.astype(np.float32), .8)
# height below 0 must never pop above; keep shore smooth
gy, gx = np.gradient(h, S/(N-1)); sl = np.hypot(gx, gy); n = np.stack([-gx, np.ones_like(h), -gy], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True)
ao = np.clip(1-np.maximum(blur(h, 10)-h, 0)*.38-np.maximum(blur(h, 3)-h, 0)*.9, .35, 1)
trail = 1-ss(.7, 2.1, path+fbm(6, 3, 3)*.35); cl = 1-ss(3.0, 5.2, np.hypot(X-9.5, Z-22.5)); trail = np.maximum(trail, np.maximum(cl, 1-ss(3.6, 5.6, np.hypot(X+10, Z-25.5))))
save(f'{G}/textures/terrain_ctl.png', np.stack([n[..., 0]*.5+.5, n[..., 2]*.5+.5, ao, trail], -1)[:960, :960])
h.astype('<f4')[::2, ::2].tofile(f'{G}/terrain_h.bin')
print('h range', h.min(), h.max(), 'dock shore', [round(float(samp(0, z)), 2) for z in range(24, 60, 3)], 'lighthouse', samp(19, -17))
# mesh: dense grid -> decimate
s = 3; H = h[::s, ::s]; nn = H.shape[0]; a = ax[::s]; xx, zz = np.meshgrid(a, a); v = np.stack([xx.ravel(), -zz.ravel(), H.ravel()], -1); i = np.arange(nn*nn).reshape(nn, nn); f = np.stack([i[:-1, :-1], i[1:, :-1], i[1:, 1:], i[:-1, 1:]], -1).reshape(-1, 4)
bpy.ops.wm.read_factory_settings(use_empty=True); me = bpy.data.meshes.new('Terrain'); me.from_pydata(v.tolist(), [], f.tolist()); o = bpy.data.objects.new('Terrain', me); bpy.context.scene.collection.objects.link(o); bpy.context.view_layer.objects.active = o; o.select_set(True)
vg = o.vertex_groups.new(name='w'); inner = np.where(H.ravel() > -3)[0]
m = o.modifiers.new('d', 'DECIMATE'); m.ratio = 30000/(len(f)*2); bpy.ops.object.modifier_apply(modifier='d')
for p in o.data.polygons: p.use_smooth = True
bpy.ops.export_scene.gltf(filepath=f'{G}/models/terrain.glb', use_selection=True, export_materials='NONE', export_yup=True); print('tris', sum(len(p.vertices)-2 for p in o.data.polygons))

import sys, os; sys.path.insert(0, os.path.dirname(__file__))
from imgio import *
R = os.path.join(os.path.dirname(__file__), '..', 'raw'); O = os.path.join(os.path.dirname(__file__), '..', '..', 'game', 'assets', 'textures')
def period_err(a, py, px): return float(np.abs(a[:-py or None, :a.shape[1]-px]-a[py:, px:]).mean())
def make_tile(a, n=1024, b=96):
    """cross-fade borders so any leftover seam disappears."""
    c = a[:n, :n].copy(); w = np.linspace(0, 1, b, dtype=np.float32)
    ex = a[:n, n:n+b] if a.shape[1] >= n+b else None
    if ex is not None: c[:, :b] = ex*(1-w)[None, :, None]+c[:, :b]*w[None, :, None]
    d = a[n:n+b, :n].copy() if a.shape[0] >= n+b else None
    if d is not None:
        if ex is not None: d[:, :b] = a[n:n+b, n:n+b]*(1-w)[None, :, None]+d[:, :b]*w[None, :, None]
        c[:b] = d*(1-w)[:, None, None]+c[:b]*w[:, None, None]
    return c
def flatten(c, sig, amt):
    m = c.mean((0, 1), keepdims=True); low = blur(c, sig, True); return np.clip(c*(1-amt)+(c*m/np.maximum(low, .02))*amt, 0, 1)
for name, sig, amt, ns, rough in (('sand', 60, .85, 5, .93), ('grass', 40, .8, 5, .88), ('rock', 120, .5, 9, .85)):
    a = load(f'{R}/tex_{name}.jpg')[..., :3]
    print(name, 'half-period err', period_err(a, 1024, 1024), 'vs shifted', period_err(a, 700, 900))
    c = flatten(make_tile(a), sig, amt)
    if name == 'grass':
        g = c.mean(-1, keepdims=True); hot = np.clip((c[..., :1]-.45)*3, 0, 1); c = c*(1-.55*hot)+np.array([.36, .52, .16])*(.6+g)*.55*hot
    lum = c.mean(-1); h = blur(lum, .8, True)*.6+blur(lum, 3, True)*.8+blur(lum, 10, True)*.6
    h = (h-h.min())/(h.max()-h.min()); n = normal_from_height(h*ns*4, 1.)
    ao = np.clip(1+(blur(lum, 1, True)-blur(lum, 14, True))*2.2, .35, 1)
    save(f'{O}/{name}_a.png', np.concatenate([c, h[..., None]], -1))
    save(f'{O}/{name}_n.png', np.stack([n[..., 0], n[..., 1], ao], -1))
a = load(f'{R}/tex_wood.jpg')[..., :3]; b = 128; w = np.linspace(0, 1, b)[None, :, None]
c = a.copy(); c[:, :b] = a[:, ::-1][:, :b]*(1-w)*.5+a[:, :b]*(1-(1-w)*.5)   # soften u-seam
c = resize(c, 1024, 1024); lum = c.mean(-1); h = blur(lum, .8, True)+blur(lum, 4, True)*.8
save(f'{O}/wood_a.png', c); save(f'{O}/wood_n.png', normal_from_height(h*14, 1.))
print('ground ok')

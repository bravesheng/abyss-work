"""numpy image helpers running inside Blender's Python (no PIL needed)."""
import bpy, numpy as np, os
def load(path):
    im = bpy.data.images.load(path); im.colorspace_settings.name = 'Non-Color'
    w, h = im.size; a = np.empty(w*h*4, np.float32); im.pixels.foreach_get(a)
    bpy.data.images.remove(im)
    return a.reshape(h, w, 4)[::-1].copy()   # top-down
def save(path, a, quality=None):
    a = np.clip(a, 0, 1).astype(np.float32); h, w = a.shape[:2]
    if a.ndim == 2: a = np.repeat(a[..., None], 3, 2)
    if a.shape[2] == 3: a = np.concatenate([a, np.ones((h, w, 1), np.float32)], 2)
    im = bpy.data.images.new('t', w, h, alpha=True); im.colorspace_settings.name = 'Non-Color'
    im.alpha_mode = 'CHANNEL_PACKED'
    im.pixels.foreach_set(a[::-1].ravel()); im.filepath_raw = path; im.file_format = 'PNG'; im.save()
    bpy.data.images.remove(im)
def resize(a, w, h):
    """area-ish resample: repeated box halving then bilinear."""
    while a.shape[0] >= 2*h and a.shape[1] >= 2*w:
        H, W = a.shape[0]//2*2, a.shape[1]//2*2; a = a[:H, :W]
        a = (a[0::2, 0::2]+a[1::2, 0::2]+a[0::2, 1::2]+a[1::2, 1::2])/4
    H, W = a.shape[:2]
    y = (np.arange(h)+.5)*H/h-.5; x = (np.arange(w)+.5)*W/w-.5
    y0 = np.clip(np.floor(y).astype(int), 0, H-1); x0 = np.clip(np.floor(x).astype(int), 0, W-1)
    y1 = np.minimum(y0+1, H-1); x1 = np.minimum(x0+1, W-1)
    fy = np.clip(y-y0, 0, 1)[:, None]; fx = np.clip(x-x0, 0, 1)[None, :]
    if a.ndim == 3: fy = fy[..., None]; fx = fx[..., None]
    return (a[y0][:, x0]*(1-fy)*(1-fx)+a[y1][:, x0]*fy*(1-fx)+a[y0][:, x1]*(1-fy)*fx+a[y1][:, x1]*fy*fx).astype(np.float32)
def blur(a, r, wrap=False):
    """gaussian blur, sigma=r"""
    if r <= 0: return a
    n = int(r*3)+1; k = np.exp(-.5*(np.arange(-n, n+1)/r)**2); k /= k.sum()
    for ax in (0, 1):
        pad = [(0, 0)]*a.ndim; pad[ax] = (n, n)
        p = np.pad(a, pad, mode='wrap' if wrap else 'edge')
        L = p.shape[ax]; m = 1
        F = np.fft.rfft(p, axis=ax); K = np.zeros(L); K[:2*n+1] = k; K = np.roll(K, -n)
        sh = [1]*a.ndim; sh[ax] = -1
        o = np.fft.irfft(F*np.fft.rfft(K).reshape(sh), n=L, axis=ax)
        sl = [slice(None)]*a.ndim; sl[ax] = slice(n, L-n); a = o[tuple(sl)].astype(np.float32)
    return a
def edt(mask, maxr=4096):
    """approx euclidean distance inside mask (jump flood)."""
    h, w = mask.shape; yy, xx = np.mgrid[0:h, 0:w].astype(np.int32)
    by = np.where(mask, -99999, yy); bx = np.where(mask, -99999, xx)
    def d2(by, bx): return (by-yy).astype(np.float64)**2+(bx-xx).astype(np.float64)**2
    best = np.where(mask, 1e18, 0.0); s = 1 << int(np.ceil(np.log2(max(h, w))))-1
    while s >= 1:
        for dy in (-s, 0, s):
            for dx in (-s, 0, s):
                if dy == 0 and dx == 0: continue
                Y = np.clip(yy+dy, 0, h-1); X = np.clip(xx+dx, 0, w-1)
                cy = by[Y, X]; cx = bx[Y, X]; d = np.where(cy < -9999, 1e18, d2(cy, cx)); m = d < best
                best = np.where(m, d, best); by = np.where(m, cy, by); bx = np.where(m, cx, bx)
        s //= 2
    return np.sqrt(best).astype(np.float32)
def srgb2lin(c): return np.where(c <= .04045, c/12.92, ((c+.055)/1.055)**2.4)
def lin2srgb(c): c = np.clip(c, 0, 1); return np.where(c <= .0031308, c*12.92, 1.055*c**(1/2.4)-.055)
def normal_from_height(h, strength, wrap=True):
    m = 'wrap' if wrap else 'edge'; p = np.pad(h, 1, mode=m)
    gx = (p[1:-1, 2:]-p[1:-1, :-2])*.5; gy = (p[2:, 1:-1]-p[:-2, 1:-1])*.5
    n = np.stack([-gx*strength, gy*strength, np.ones_like(gx)], -1)   # OpenGL (+Y up)
    n /= np.linalg.norm(n, axis=-1, keepdims=True); return n*.5+.5

import sys, os; sys.path.insert(0, os.path.dirname(__file__))
from imgio import *
O = os.path.join(os.path.dirname(__file__), '..', '..', 'game', 'assets', 'textures')
rng = np.random.default_rng(7)
def spectrum(N, L, wind, A, spread=2, lmin=0.02, seed=1):
    r = np.random.default_rng(seed); k = np.fft.fftfreq(N, L/N)*2*np.pi; kx, ky = np.meshgrid(k, k); kk = np.hypot(kx, ky); kk[0, 0] = 1
    Lw = wind**2/9.81; ph = A*np.exp(-1/(kk*Lw)**2)/kk**4*np.exp(-(kk*lmin)**2); cos = (kx*.9+ky*.44)/kk
    ph *= .25+.75*np.abs(cos)**spread; ph[0, 0] = 0
    f = (r.normal(size=(N, N))+1j*r.normal(size=(N, N)))*np.sqrt(ph/2); return np.fft.ifft2(f).real*N*N, kk
N = 1024
h1, _ = spectrum(N, 12., 3.2, 1, 2, .03, 3); g = np.hypot(h1-np.roll(h1,1,1), h1-np.roll(h1,1,0)).std(); n = normal_from_height(h1/g*.30, 1.); save(f'{O}/sea_n.png', n)
h2, _ = spectrum(512, 6., 1.6, 1, 1, .03, 11); h2 /= h2.std(); 
# caustics: refract a dense photon grid through a smooth tileable surface, accumulate, average 3 wavelengths
def caustic(N, seed, depth):
    M = N*3; h, _ = spectrum(N, 5., 1.9, 1, 1, .16, seed); lap = np.roll(h,1,0)+np.roll(h,-1,0)+np.roll(h,1,1)+np.roll(h,-1,1)-4*h; h /= lap.std(); F = np.fft.fft2(h); H = np.zeros((M, M), complex); c = N//2
    F = np.fft.fftshift(F); s = (M-N)//2; H[s:s+N, s:s+N] = F; hh = np.fft.ifft2(np.fft.ifftshift(H)).real*(M/N)**2
    gx = (np.roll(hh, -1, 1)-np.roll(hh, 1, 1))*1.5; gy = (np.roll(hh, -1, 0)-np.roll(hh, 1, 0))*1.5
    yy, xx = np.mgrid[0:M, 0:M]/3.; out = []
    for d in (.96, 1., 1.05):
        x = (xx-gx*depth*d) % N; y = (yy-gy*depth*d) % N; x0 = x.astype(int); y0 = y.astype(int); fx = x-x0; fy = y-y0; acc = np.zeros((N, N))
        for dy, dx, w in ((0, 0, (1-fy)*(1-fx)), (0, 1, (1-fy)*fx), (1, 0, fy*(1-fx)), (1, 1, fy*fx)): acc += np.bincount((((y0+dy) % N)*N+(x0+dx) % N).ravel(), w.ravel(), N*N).reshape(N, N)
        out.append(acc/9)
    return np.stack(out, -1)
c = np.maximum(caustic(512, 5, .62), 0)**1.1; c = c/(c+3.); c = np.clip((c-c.min())/(np.percentile(c, 99.8)-c.min()), 0, 1); save(f'{O}/caustic.png', c)
# foam: domain-warped tileable worley -> lacy bubbles
def worley(N, cells, seed, k=2):
    r = np.random.default_rng(seed); pts = (np.stack(np.meshgrid(np.arange(cells), np.arange(cells)), -1).reshape(-1, 2)+r.random((cells*cells, 2)))/cells*N
    yy, xx = np.mgrid[0:N, 0:N]; d = np.full((k, N, N), 1e9)
    for ox in (-N, 0, N):
        for oy in (-N, 0, N):
            P = pts+[ox, oy]; P = P[(P[:, 0] > -N/cells*2) & (P[:, 0] < N+N/cells*2) & (P[:, 1] > -N/cells*2) & (P[:, 1] < N+N/cells*2)]
            for x, y in P:
                R = int(N/cells*2.2); x0, x1, y0, y1 = max(0, int(x)-R), min(N, int(x)+R), max(0, int(y)-R), min(N, int(y)+R)
                if x1 <= x0 or y1 <= y0: continue
                q = np.hypot(xx[y0:y1, x0:x1]-x, yy[y0:y1, x0:x1]-y); s = d[:, y0:y1, x0:x1]
                a, b = s[0].copy(), s[1].copy(); s[0] = np.minimum(a, q); s[1] = np.where(q < a, a, np.minimum(b, q))
    return d
def warp(a, w1, w2, amt):
    N = a.shape[0]; yy, xx = np.mgrid[0:N, 0:N]; return a[(yy+w1*amt).astype(int) % N, (xx+w2*amt).astype(int) % N]
w1, _ = spectrum(512, 6., 3., 1, 0, .2, 21); w2, _ = spectrum(512, 6., 3., 1, 0, .2, 22); w1 /= w1.std(); w2 /= w2.std()
f = 0
for cells, wt in ((9, 1.), (19, .7), (37, .45)):
    d = worley(512, cells, cells); e = (d[1]-d[0])/(512/cells); f = np.maximum(f, wt*np.clip(1-e*2.6, 0, 1)**1.6)
f = warp(f, w1, w2, 15); f = blur(f.astype(np.float32), .7, True); lo = (w1-w1.min())/(w1.max()-w1.min())
save(f'{O}/foam.png', np.stack([np.clip(f, 0, 1), lo, np.clip((h2+2.5)/5, 0, 1)], -1))
# generic tileable fbm (R low, G mid, B high) for shader variation
def fbm(seed, l): h, _ = spectrum(512, 20., l, 1, 0, .02, seed); h = (h-h.mean())/h.std(); return np.clip(h/5+.5, 0, 1)
save(f'{O}/noise.png', np.stack([fbm(31, 6.), fbm(32, 3.4), fbm(33, 1.8)], -1))
print('sea ok')

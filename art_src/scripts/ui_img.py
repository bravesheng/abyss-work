import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from imgio import *
import numpy as np
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'raw'); O = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'game', 'assets', 'ui')
p = load(f'{R}/ui_paper.jpg')[..., :3]; H0, W0 = p.shape[:2]; cx, cy = int(W0*.011), int(H0*.016); q = resize(p[cy:H0-cy, cx:W0-cx], 2048, 1144)
yy, xx = np.mgrid[0:1144, 0:2048]; r = 30.; dx = np.maximum(np.maximum(r-xx, xx-(2047-r)), 0); dy = np.maximum(np.maximum(r-yy, yy-(1143-r)), 0); save(f'{O}/paper.png', np.dstack([q, np.clip(r-np.hypot(dx, dy)+.5, 0, 1)]))
l = load(f'{R}/logo.jpg')[..., :3].max(-1); m = l > .25; ys = np.where(m.any(1))[0]; xs = np.where(m.any(0))[0]; pad = 40
c = l[max(ys[0]-pad, 0):ys[-1]+pad, max(xs[0]-pad, 0):xs[-1]+pad]; W = 1600; H = int(round(W*c.shape[0]/c.shape[1]/4))*4; a = resize(c[..., None], W, H)[..., 0]
a = np.clip((a-.06)/.86, 0, 1); save(f'{O}/logo.png', np.dstack([np.ones_like(a)]*3+[a])); print('logo', W, H, 'paper mean', p.mean((0, 1)))

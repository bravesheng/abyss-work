"""Ink cloud face for 複眼烏賊: black ink on white -> soft alpha texture."""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bpy, numpy as np
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); im = bpy.data.images.load(os.path.join(R, 'raw', 'ink_face.jpg')); w, h = im.size; a = np.empty(w*h*4, np.float32); im.pixels.foreach_get(a); a = a.reshape(h, w, 4)
lum = a[..., :3].mean(-1); k = w//512; lum = lum[:512*k, :512*k].reshape(512, k, 512, k).mean((1, 3)); al = np.clip((0.93-lum)/.80, 0, 1); yy, xx = np.mgrid[0:512, 0:512]; r = np.hypot(xx-255.5, yy-255.5)/256; al *= np.clip((1.0-r)/.14, 0, 1)
o = np.zeros((512, 512, 4), np.float32); o[..., :3] = 1.0; o[..., 3] = al; out = bpy.data.images.new('o', 512, 512, alpha=True); out.pixels.foreach_set(o.ravel()); out.filepath_raw = os.path.join(R, '..', 'game', 'assets', 'textures', 'ink_face.png'); out.file_format = 'PNG'; out.save(); print('INK', al.mean(), lum.min(), lum.max())

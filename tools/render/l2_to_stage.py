"""Convierte renders 8 direcciones de L2 al formato 'stage' que lee tools/d2/pack.py del repo D2.

stage/<kind>/<tok>/meta.json
stage/<kind>/<tok>/<modo>/NN_NN.png  (direccion_fotograma, ya recortados)
stage/<kind>/<tok>/<modo>/trims.json ({'NN_NN.png': [x0, y0]})

Direcciones del motor: 0 = Sur (mirando a camara), sentido horario S, SO, O, NO, N, NE, E, SE.
Con nuestro visor: yaw 0 = Norte, 90 = Oeste, 180 = Sur, 270 = Este  =>  yaw(i) = (180 - 45*i) mod 360.
"""
import argparse, json, math, os
from PIL import Image

ap = argparse.ArgumentParser()
ap.add_argument('--renders', required=True)
ap.add_argument('--scene', required=True)           # scene.json (para rate/step)
ap.add_argument('--out', required=True)             # carpeta stage
ap.add_argument('--kind', default='monsters')
ap.add_argument('--tok', required=True)
ap.add_argument('--name', required=True)
ap.add_argument('--map', nargs='+', required=True)  # modo=Animacion  (nu=Wait rn=run a1=atk01 dt=death)
ap.add_argument('--size', type=int, default=256)
ap.add_argument('--elev', type=float, default=35)
ap.add_argument('--half', type=float, required=True)
ap.add_argument('--cy', type=float, required=True)
ap.add_argument('--height_px', type=float, default=0, help='alto del sprite a mostrar en el mundo (px) - fija scale')
ap.add_argument('--events', default='a1=0.5')
a = ap.parse_args()

scene = json.load(open(a.scene))
S = a.size
ax = S / 2
ay = S / 2 + a.cy * math.cos(math.radians(a.elev)) * S / (2 * a.half)   # pies en pantalla
events = dict(kv.split('=') for kv in a.events.split(','))

base = os.path.join(a.out, a.kind, a.tok)
meta = dict(name=a.name, scale=1, anims={})
tallest = 0
for pair in a.map:
    mode, anim = pair.split('=')
    info = scene['frames'][anim]
    n = info['n']
    fps = max(1, round(info['rate'] / info['step']))
    md = os.path.join(base, mode)
    os.makedirs(md, exist_ok=True)
    trims = {}
    for di in range(8):
        yaw = (180 - 45 * di) % 360
        for fi in range(n):
            im = Image.open(os.path.join(a.renders, '%s_y%d_f%02d.png' % (anim, yaw, fi))).convert('RGBA')
            bb = im.getbbox()
            if bb is None:
                continue
            tallest = max(tallest, bb[3] - bb[1])
            key = '%02d_%02d.png' % (di, fi)
            im.crop(bb).save(os.path.join(md, key))
            trims[key] = [bb[0], bb[1]]
    json.dump(trims, open(os.path.join(md, 'trims.json'), 'w'))
    ev = int(float(events.get(mode, 0)) * n) if mode in events else 0
    meta['anims'][mode] = dict(fps=fps, event=ev, dirs=8, n=n, ax=ax, ay=ay)
    print(mode, anim, 'n', n, 'fps', fps)

if a.height_px:
    # el motor dibuja con k = (DRAW_SCALE*2)/scale = 1.48/scale  -> alto en mundo = alto_px * 1.48/scale
    meta['scale'] = round(1.48 * tallest / a.height_px, 3)
json.dump(meta, open(os.path.join(base, 'meta.json'), 'w'))
print('anclaje pies', ax, round(ay, 1), '| alto max sprite', tallest, '| scale', meta['scale'])

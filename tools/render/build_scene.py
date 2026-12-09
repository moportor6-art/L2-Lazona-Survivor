"""Convierte partes PSK + animaciones PSA + texturas TGA a un scene.json para el visor three.js."""
import sys, os, json, base64, argparse
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.dirname(__file__))
from psk import read_psk, read_psa, world_mats, skin

ap = argparse.ArgumentParser()
ap.add_argument('--parts', nargs='+', required=True)        # rutas .psk
ap.add_argument('--psa', required=True)
ap.add_argument('--anims', nargs='+', required=True)        # nombres de secuencia
ap.add_argument('--texdirs', nargs='+', required=True)
ap.add_argument('--out', required=True)                      # carpeta de salida
ap.add_argument('--conj_children', type=int, default=1)
ap.add_argument('--conj_root', type=int, default=0)
ap.add_argument('--max_frames', type=int, default=24)
a = ap.parse_args()
os.makedirs(os.path.join(a.out, 'tex'), exist_ok=True)

psa = read_psa(a.psa)
nb_anim = len(psa['bones'])


def find_tex(mat):
    for d in a.texdirs:
        for suf in ('', '_sp', '_ori', '_sp_ori', '_d'):
            p = os.path.join(d, mat + suf + '.tga')
            if os.path.exists(p):
                return p
    return None


scene = dict(materials=[], frames={}, groups=[])
uv_all, idx_groups, wedge_total = [], [], 0
parts = []
for path in a.parts:
    m = read_psk(path)
    # mapa de huesos del mesh a huesos de la animacion
    amap = {n: i for i, n in enumerate(psa['bones'])}
    # huesos ausentes en la animacion (dedos, etc.): usar el ancestro mas cercano presente
    anc = []
    for i, n in enumerate(m['bones']):
        j = i
        while m['bones'][j] not in amap and m['parents'][j] >= 0 and m['parents'][j] != j:
            j = m['parents'][j]
        anc.append(j)
    bmap = np.array([amap[m['bones'][j]] for j in anc])
    m['bmap'] = bmap
    refW = world_mats(m['parents'], m['ref_quat'], m['ref_pos'], a.conj_children, a.conj_root)
    m['ref_W'] = refW[np.array(anc)]
    m['wedge_off'] = wedge_total
    wedge_total += len(m['wedge_pi'])
    parts.append(m)
    uv_all.append(m['wedge_uv'])
    for mi, mname in enumerate(m['mats']):
        tp = find_tex(mname)
        name = os.path.basename(path)[:-4] + ':' + mname
        tex_rel = None
        if tp:
            tex_rel = 'tex/' + mname + '.png'
            im = Image.open(tp).convert('RGBA')
            if '_m00_' not in mname and not mname.endswith('_f'):   # el alfa de ropa/armadura es mapa especular, no transparencia
                im.putalpha(255)
            im.save(os.path.join(a.out, tex_rel))
        else:
            print('SIN TEXTURA para', mname)
        sel = np.where(m['face_mat'] == mi)[0]
        tri = m['faces'][sel] + m['wedge_off']
        scene['groups'].append(dict(name=name, tex=tex_rel, index=tri.reshape(-1).tolist()))

scene['uv'] = np.concatenate(uv_all).astype(np.float32).reshape(-1).tolist()
scene['wedges'] = wedge_total

# poses de animacion
keys = psa['keys']
for an in a.anims:
    rate, first, nfr = psa['anims'][an]
    step = max(1, int(np.ceil(nfr / a.max_frames)))
    sel = list(range(0, nfr, step))
    frames = []
    for f in sel:
        k = keys[(first + f) * nb_anim:(first + f + 1) * nb_anim]
        aW = world_mats(psa['bones'] and [-1] * 0 or [], k[:, 3:7], k[:, :3]) if False else None
        # padres de la animacion (de BONENAMES) - usamos los de la primera parte via nombre
        frames.append(k)
    # padres en orden de la animacion
    ref_names = parts[0]['bones']
    par_by_name = {n: (parts[0]['bones'][p] if p >= 0 and p != i else None)
                   for i, (n, p) in enumerate(zip(parts[0]['bones'], parts[0]['parents']))}
    anim_parents = []
    for n in psa['bones']:
        pn = par_by_name.get(n)
        anim_parents.append(psa['bones'].index(pn) if pn in psa['bones'] else -1)
    out_frames = []
    for k in frames:
        aW = world_mats(anim_parents, k[:, 3:7], k[:, :3], a.conj_children, a.conj_root)
        pos_all = np.zeros((wedge_total, 3), np.float32)
        for m in parts:
            sp = skin(m, m['bmap'], m['ref_W'], aW)
            pw = sp[m['wedge_pi']]
            pos_all[m['wedge_off']:m['wedge_off'] + len(pw)] = pw
        # UE (x,y,z) -> three (x,z,y)
        t = np.stack([pos_all[:, 0], pos_all[:, 2], pos_all[:, 1]], 1)
        out_frames.append(base64.b64encode(t.astype('<f4').tobytes()).decode())
    scene['frames'][an] = dict(rate=rate, n=len(out_frames), step=step, data=out_frames)
    print(an, 'frames', len(out_frames), 'de', nfr)

json.dump(scene, open(os.path.join(a.out, 'scene.json'), 'w'))
print('ok', wedge_total, 'wedges')

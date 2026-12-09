#!/usr/bin/env python3
"""Extrae de un mapa .unr de Lineage II (ya descifrado) la colocación de objetos 3D.
Uso: actors.py <mapa.unr descifrado> <salida.json>"""
import sys, json, struct, collections
sys.path.insert(0, __file__.rsplit('/',1)[0])
from upkg import Package, R

def vec(b): return list(struct.unpack('<3f', b[:12])) if b and len(b)>=12 else None
def rot(b): return list(struct.unpack('<3i', b[:12])) if b and len(b)>=12 else None

def main(path, out):
    pk = Package(open(path,'rb').read())
    res = []
    classes = collections.Counter()
    for i, e in enumerate(pk.exports):
        c = pk.classname(e); classes[c] += 1
        if c != 'StaticMeshActor' or e['size'] <= 0: continue
        pr = pk.props(R(pk.data, e['off'] + 15))  # tras el StateFrame del actor
        ref = pr.get('StaticMesh')
        if not isinstance(ref, int) or ref == 0: continue
        if ref < 0:
            imp = pk.imports[-ref-1]; mesh = imp['name']
            p = imp['pkg']; pkgname = None; grp = []
            while p < 0:                       # sube por grupos hasta el paquete
                o = pk.imports[-p-1]; pkgname = o['name']
                if o['pkg'] < 0: grp.append(o['name'])
                p = o['pkg']
        else:
            mesh = pk.exports[ref-1]['name']; pkgname = None
        d = {'name': e['name'], 'mesh': mesh, 'pkg': pkgname}
        for k in ('Location','Rotation','DrawScale3D'):
            v = pr.get(k)
            if isinstance(v, tuple): d[k] = vec(v[1]) if k != 'Rotation' else rot(v[1])
        if 'DrawScale' in pr: d['DrawScale'] = pr['DrawScale']
        res.append(d)
    json.dump(res, open(out,'w'), separators=(',',':'))
    print(len(res), 'actores;', dict(classes.most_common(8)))

if __name__ == '__main__': main(*sys.argv[1:3])

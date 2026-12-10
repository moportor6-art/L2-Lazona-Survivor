"""Enlaza NPCs y armas con sus modelos y texturas leyendo los .dat descifrados (tools/l2dat.py).
Uso: python3 build_dat_links.py <carpeta con npcgrp.dat.bin y weapongrp.dat.bin> <salida.json>
Salida: {npcs:{id:{mesh,tex[]}}, weapons:{icono:{mesh[],tex[]}}, armors:{icono:{mesh[],tex[]}}}. Las armaduras son aproximadas."""
import re, struct, json, sys, os
src, out = sys.argv[1], sys.argv[2]
rd = lambda n: open(os.path.join(src, n), 'rb').read()
d = rd('npcgrp.dat.bin')
pat = re.compile(rb'(.{4})(.{4})(L\x00i\x00n\x00e\x00a\x00g\x00e\x00)', re.S)
ms = []
for m in pat.finditer(d):
    nid = struct.unpack('<i', m.group(1))[0]; L = struct.unpack('<i', m.group(2))[0]
    if 1000 <= nid <= 99999 and 10 <= L <= 200 and L % 2 == 0: ms.append((m.start(), nid, L))
npcs = {}
for i, (p, nid, L) in enumerate(ms):
    end = ms[i+1][0] if i+1 < len(ms) else len(d)
    t = d[p+8:p+8+L].decode('utf-16le', 'ignore').rstrip('\0')
    seg = d[p+8+L:min(end, p+8+L+1200)].decode('utf-16le', 'ignore')
    npcs.setdefault(nid, {'mesh': t, 'tex': list(dict.fromkeys(re.findall(r'Lineage\w*Tex\w*\.\w+', seg)))})
def items(fn):
    d = rd(fn); res = {}
    for m in re.finditer(re.escape('icon.'.encode('utf-16le')), d):
        p = m.start(); L = struct.unpack('<i', d[p-4:p])[0]
        if not (6 <= L <= 200) or L % 2: continue
        icon = d[p:p+L].decode('utf-16le', 'ignore').rstrip('\0')
        back = d[max(0, p-1500):p].decode('utf-16le', 'ignore')
        f = re.findall(r'Lineage\w+\.\w+', back)
        res.setdefault(icon, {'mesh': [x for x in f if 'Tex' not in x.split('.')[0]][-2:], 'tex': [x for x in f if 'Tex' in x.split('.')[0]][-3:]})
    return res
json.dump({'npcs': npcs, 'weapons': items('weapongrp.dat.bin'), 'armors': items('armorgrp.dat.bin')}, open(out, 'w'))

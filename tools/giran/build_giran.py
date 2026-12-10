#!/usr/bin/env python3
"""Prepara Giran (mapa 22_22) para Godot: meshes glTF + texturas reducidas + layout compacto.
Uso: build_giran.py <giran_gltf> <actors_22_22.json> <salida assets/giran> <layout.json>
UE (x,y,z cm) -> Godot (x, z, -y)*0.01 ; yaw = -rot/65536*360 ; escala (sx, sz, sy)."""
import sys, os, json, shutil, hashlib, math
from PIL import Image
src, actors_f, out, layout_f = sys.argv[1:5]
CX, CY, R = 82000, 148000, float(os.environ.get("GIRAN_R", 9000))
MAXTEX = int(os.environ.get("GIRAN_TEX", 256))
acts = [a for a in json.load(open(actors_f)) if "Location" in a and "mesh" in a
        and math.hypot(a["Location"][0]-CX, a["Location"][1]-CY) < R]
os.makedirs(out + "/mesh", exist_ok=True); os.makedirs(out + "/tex", exist_ok=True)
texmap = {}
def tex(path):
    path = os.path.normpath(path)
    if path in texmap: return texmap[path]
    if not os.path.exists(path): texmap[path] = None; return None
    h = hashlib.md5(path.encode()).hexdigest()[:10]
    base = os.path.splitext(os.path.basename(path))[0]
    im = Image.open(path)
    alpha = im.mode in ("RGBA", "LA") and im.getchannel("A").getextrema()[0] < 250
    w, hh = im.size; k = min(1.0, MAXTEX / max(w, hh))
    if k < 1: im = im.resize((max(1, int(w*k)), max(1, int(hh*k))), Image.LANCZOS)
    if alpha:
        name = f"{base}_{h}.png"; im.convert("RGBA").save(f"{out}/tex/{name}", optimize=True)
    else:
        name = f"{base}_{h}.jpg"; im.convert("RGB").save(f"{out}/tex/{name}", quality=82)
    texmap[path] = name; return name
meshes = {}; lay = []; miss = set()
for a in acts:
    key = (a["pkg"].lower() + "__" + a["mesh"]).replace(" ", "_")
    if key not in meshes:
        f = f"{src}/{a['pkg'].lower()}/StaticMesh/{a['mesh']}.gltf"
        if not os.path.exists(f): meshes[key] = False; miss.add(key)
        else:
            d = json.load(open(f)); base = os.path.dirname(f)
            for im in d.get("images", []):
                t = tex(os.path.join(base, im["uri"]))
                im["uri"] = ("../tex/" + t) if t else ""
            for me in d.get("meshes", []):   # primitivas vacías rompen el importador de Godot
                me["primitives"] = [q for q in me["primitives"] if d["accessors"][q["attributes"]["POSITION"]]["count"] > 0]
            for m in d.get("materials", []):   # texturas con transparencia -> alpha recortado (hojas, rejas)
                bt = m.get("pbrMetallicRoughness", {}).get("baseColorTexture")
                if bt is not None:
                    u = d["images"][d["textures"][bt["index"]]["source"]]["uri"]
                    if u.endswith(".png"):
                        m["alphaMode"] = "MASK"; m["alphaCutoff"] = 0.5; m["doubleSided"] = True
            for b in d["buffers"]:
                bs = os.path.join(base, b["uri"]); nb = key + ".bin"
                shutil.copy(bs, f"{out}/mesh/{nb}"); b["uri"] = nb
            json.dump(d, open(f"{out}/mesh/{key}.gltf", "w"), separators=(",", ":"))
            meshes[key] = True
    if not meshes[key]: continue
    s = a.get("DrawScale3D") or [1, 1, 1]; ds = a.get("DrawScale") or 1
    r = a.get("Rotation") or [0, 0, 0]; L = a["Location"]
    lay.append([key, round(L[0]*.01, 2), round(L[2]*.01, 2), round(-L[1]*.01, 2),
                round(-r[1]/65536*360, 2), round(r[2]/65536*360, 2), round(r[0]/65536*360, 2),
                round(s[0]*ds, 3), round(s[2]*ds, 3), round(s[1]*ds, 3)])
json.dump({"centro": [CX*.01, -CY*.01], "items": lay}, open(layout_f, "w"), separators=(",", ":"))
tot = sum(os.path.getsize(os.path.join(dp, f)) for dp, _, fs in os.walk(out) for f in fs)
print(len(acts), "actores,", sum(1 for v in meshes.values() if v), "meshes,", len(texmap), "texturas,", f"{tot/1e6:.1f} MB", "faltan", len(miss))

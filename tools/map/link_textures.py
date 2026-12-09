#!/usr/bin/env python3
"""Enlaza las texturas PNG exportadas por UE Viewer con los materiales de los .gltf.
UE Viewer no escribe las texturas en el glTF; el nombre del material coincide con una
textura (Texture/<nombre>.png) o con un shader (.mat con Diffuse=<textura>).
Uso: link_textures.py <carpeta de exportación>"""
import sys, os, json, glob, collections

def main(root):
    png, mat = {}, {}
    for p in glob.glob(f"{root}/**/*.png", recursive=True): png.setdefault(os.path.basename(p)[:-4].lower(), p)
    for p in glob.glob(f"{root}/**/*.mat", recursive=True):
        for line in open(p, errors="ignore"):
            if line.startswith("Diffuse="): mat.setdefault(os.path.basename(p)[:-4].lower(), line.strip()[8:].lower())
    st = collections.Counter()
    for g in glob.glob(f"{root}/**/*.gltf", recursive=True):
        j = json.load(open(g)); imgs = []; texs = []; cache = {}
        for m in j.get("materials", []):
            n = m["name"].lower(); t = png.get(n) or png.get(mat.get(n, ""))
            if not t: st["sin textura"] += 1; continue
            if t not in cache:
                cache[t] = len(imgs); imgs.append({"uri": os.path.relpath(t, os.path.dirname(g)).replace(os.sep, "/")}); texs.append({"source": cache[t]})
            m["pbrMetallicRoughness"] = {"baseColorTexture": {"index": cache[t]}, "baseColorFactor": [1, 1, 1, 1], "metallicFactor": 0, "roughnessFactor": 1}
            st["con textura"] += 1
        if imgs: j["images"] = imgs; j["textures"] = texs; json.dump(j, open(g, "w"), separators=(",", ":"))
    print(dict(st))

if __name__ == "__main__": main(sys.argv[1])

#!/usr/bin/env python3
"""Añade los NPCs reales de Giran (spawnlist 22_22 de aCis) y el nivel del suelo a layout.json.
Uso: npcs.py <aCis_datapack/data/xml> <layout_in.json> <assets/giran/layout.json>"""
import re, glob, json, math, sys
xml, lin, lout = sys.argv[1:4]
N = {}
for f in glob.glob(xml + "/npcs/*.xml"):
    s = open(f, encoding="utf-8").read()
    for m in re.finditer(r'<npc id="(\d+)" name="([^"]*)"(?: title="([^"]*)")?[^>]*>\s*<set name="type" val="(\w+)"', s):
        N[int(m.group(1))] = (m.group(2), m.group(3) or "", m.group(4))
ROLES = {30080: "teleport", 30081: "shop", 30084: "shop_w", 30087: "shop_a", 30093: "shop_m", 30090: "shop_j",
         30512: "smith", 30511: "warehouse", 30109: "master", 31688: "olympiad", 31690: "monument",
         31805: "board", 31081: "buffer"}
s = open(xml + "/spawnlist/22_22.xml", encoding="utf-8").read()
out = []
for mk in re.finditer(r"<npcmaker ([^>]*)>(.*?)</npcmaker>", s, re.S):
    if "event=" in mk.group(1) and ROLES.get(0) is None and False: continue
    for m in re.finditer(r'<npc id="(\d+)" pos="(-?\d+);(-?\d+);(-?\d+);(-?\d+)"', mk.group(2)):
        i = int(m.group(1))
        if i in ROLES and i in N and not any(o["id"] == i for o in out):
            x, y, z, h = map(int, m.groups()[1:])
            nm, t, ty = N[i]
            out.append({"id": i, "name": nm, "title": t, "role": ROLES[i], "x": round(x * .01, 2), "z": round(-y * .01, 2), "y": -34.0, "h": h})
lay = json.load(open(lin, encoding="utf-8"))
import glob as _g, os as _o
lay["npcs"] = out; lay["ground"] = -34.0
lay["ground_tex"] = [_o.path.basename(x) for x in _g.glob(_o.path.dirname(lout) + "/tex/Giran_floor01_*") if not x.endswith(".import")][0]
json.dump(lay, open(lout, "w", encoding="utf-8"), separators=(",", ":"), ensure_ascii=False)
print(len(out), "NPCs")
